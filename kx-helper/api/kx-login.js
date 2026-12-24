// Turns a KX Auth sign-in into a PIGEON (Firebase) sign-in.
//
//   { idToken }                 signs in; replies { token }
//   { idToken, firebaseToken }  connects the KX ID to the PIGEON account that
//                               firebaseToken belongs to; replies { connected }
//
// Accounts are never joined because an email or username looks the same: anyone
// could pick a matching KX username. Joining needs a sign-in to both.
import { cert, getApps, initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';
import { createRemoteJWKSet, jwtVerify } from 'jose';

const ISSUER = process.env.KX_ISSUER ?? 'https://kx-auth-two.vercel.app';
const CLIENT_IDS = process.env.KX_CLIENT_ID.split(',').map((id) => id.trim());
const keys = createRemoteJWKSet(new URL(`${ISSUER}/api/auth/jwks`));
// Any site may call this: it needs a fresh KX sign-in and uses no cookies.
const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'Content-Type',
};

if (!getApps().length) {
  initializeApp({ credential: cert(JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT)) });
}
const auth = getAuth();
const db = getFirestore();

class Refused extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

const reply = (body, status = 200) => Response.json(body, { status, headers: cors });

export function OPTIONS() {
  return new Response(null, { status: 204, headers: cors });
}

export async function POST(request) {
  try {
    const { idToken, firebaseToken } = (await request.json().catch(() => null)) ?? {};
    const person = await verifyKx(idToken);
    return reply(
      firebaseToken === undefined
        ? await signIn(person)
        : await connect(person, firebaseToken),
    );
  } catch (error) {
    if (error instanceof Refused) return reply({ error: error.message }, error.status);
    console.error('KX helper failed:', error);
    return reply({ error: 'KX sign-in is not working right now. Try again.' }, 500);
  }
}

async function verifyKx(idToken) {
  try {
    const { payload } = await jwtVerify(String(idToken), keys, {
      issuer: ISSUER,
      audience: CLIENT_IDS,
      algorithms: ['RS256'],
      maxTokenAge: '5m',
      requiredClaims: ['sub'],
    });
    return payload;
  } catch {
    throw new Refused(401, 'Sign in with KX again.');
  }
}

const linkFor = (sub) => db.collection('kxLinks').doc(sub);
const ownId = (sub) => `kx_${sub}`;

async function findUser(uid) {
  try {
    return await auth.getUser(uid);
  } catch (error) {
    if (error.code === 'auth/user-not-found') return null;
    throw error;
  }
}

/** The PIGEON account this KX ID was connected to, if that still exists. */
async function connectedUser(sub) {
  const link = await linkFor(sub).get();
  return link.exists ? findUser(link.get('uid')) : null;
}

async function signIn(person) {
  const user = await connectedUser(person.sub);
  const token = await auth.createCustomToken(user?.uid ?? ownId(person.sub), {
    kxUsername: person.preferred_username,
  });
  return { token };
}

async function connect(person, firebaseToken) {
  let uid;
  try {
    ({ uid } = await auth.verifyIdToken(String(firebaseToken), true));
  } catch {
    throw new Refused(401, 'Sign in to PIGEON again.');
  }
  const username = person.preferred_username;
  if (uid === ownId(person.sub)) return { connected: username };
  if (uid.startsWith('kx_')) {
    throw new Refused(409, 'This account already uses another KX ID.');
  }

  const user = await auth.getUser(uid);
  // Otherwise someone could register with a stranger's email, connect their own
  // KX ID, and keep a way in after the real owner arrives with Google.
  if (!user.emailVerified) {
    throw new Refused(403, 'Verify your email first. Then connect KX in Settings.');
  }

  const current = await connectedUser(person.sub);
  if (current && current.uid !== uid) {
    throw new Refused(409, 'This KX ID is connected to another PIGEON account.');
  }

  await db.runTransaction(async (tx) => {
    const [profile, links] = await Promise.all([
      tx.get(db.collection('users').doc(ownId(person.sub))),
      tx.get(db.collection('kxLinks').where('uid', '==', uid)),
    ]);
    if (profile.exists) {
      throw new Refused(409, 'This KX ID already has its own PIGEON account. Delete that one first.');
    }
    if (links.docs.some((doc) => doc.id !== person.sub)) {
      throw new Refused(409, 'This account already uses another KX ID.');
    }
    tx.set(linkFor(person.sub), { uid });
  });
  await auth.setCustomUserClaims(uid, { ...user.customClaims, kxUsername: username });

  // Left over from signing in with KX before connecting it. It has no profile.
  if (await findUser(ownId(person.sub))) await auth.deleteUser(ownId(person.sub));
  return { connected: username };
}
