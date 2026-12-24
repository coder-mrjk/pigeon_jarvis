import assert from 'node:assert/strict';
import { after, beforeEach, test } from 'node:test';
import { generateKeyPair } from 'jose';
import { CLIENTS, idToken, startFakeKx } from './fake-kx.mjs';
import { configure } from './setup.mjs';

const kx = await startFakeKx(4457);
configure(kx.issuer);
const { POST, OPTIONS } = await import('../api/kx-login.js');
const { getAuth } = await import('firebase-admin/auth');
const { getFirestore } = await import('firebase-admin/firestore');
const auth = getAuth();
const db = getFirestore();
const REST = `http://${process.env.FIREBASE_AUTH_EMULATOR_HOST}/identitytoolkit.googleapis.com/v1/accounts`;

const call = async (body) => {
  const res = await POST(new Request('http://x/', { method: 'POST', body: JSON.stringify(body) }));
  return { status: res.status, ...await res.json() };
};
const rest = async (path, body) =>
  (await fetch(`${REST}:${path}?key=x`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ returnSecureToken: true, ...body }) })).json();
const claims = (token) => JSON.parse(Buffer.from(token.split('.')[1], 'base64url'));
const kxToken = (name, extra) => idToken(name, { issuer: kx.issuer, ...extra });
/** Signs in with KX all the way, like the app. */
const enter = async (name, extra) => {
  const { token } = await call({ idToken: await kxToken(name, extra) });
  return (await rest('signInWithCustomToken', { token })).idToken;
};
const emailUser = async (email, emailVerified = true) => {
  const { uid } = await auth.createUser({ email, password: 'password-123', emailVerified });
  return { uid, token: (await rest('signInWithPassword', { email, password: 'password-123' })).idToken };
};

beforeEach(async () => {
  await fetch(`http://${process.env.FIREBASE_AUTH_EMULATOR_HOST}/emulator/v1/projects/demo-pigeon/accounts`, { method: 'DELETE', headers: { Authorization: 'Bearer owner' } });
  await fetch(`http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/demo-pigeon/databases/(default)/documents`, { method: 'DELETE' });
});
after(async () => { kx.close(); await db.terminate(); });

test('website and phone give the same person the same user', async () => {
  const web = claims(await enter('meena'));
  const phone = claims(await enter('meena', { audience: CLIENTS[1] }));
  assert.equal(web.user_id, 'kx_submeena');
  assert.equal(phone.user_id, web.user_id);
  assert.equal(web.kxUsername, 'meena');
});

test('bad KX tokens are refused', async () => {
  const other = await generateKeyPair('RS256');
  for (const token of [
    undefined, 'nonsense',
    await kxToken('meena', { audience: 'another-app' }),
    await kxToken('meena', { age: 600 }),
    await kxToken('meena', { key: other.privateKey }),
    await kxToken('meena', { issuer: 'https://evil.example' }),
  ]) assert.equal((await call({ idToken: token })).status, 401);
  const res = await POST(new Request('http://x/', { method: 'POST', body: 'not json' }));
  assert.equal(res.status, 401);
  assert.equal(OPTIONS().headers.get('access-control-allow-origin'), '*');
});

test('after connecting once, KX opens the existing account', async () => {
  const jai = await emailUser('jai@example.com');
  await enter('jai'); // Signed in with KX first, without making a profile.
  const reply = await call({ idToken: await kxToken('jai'), firebaseToken: jai.token });
  assert.deepEqual(reply, { status: 200, connected: 'jai' });
  assert.equal(claims(await enter('jai')).user_id, jai.uid);
  assert.equal((await auth.getUser(jai.uid)).customClaims.kxUsername, 'jai');
  await assert.rejects(auth.getUser('kx_subjai'), { code: 'auth/user-not-found' });
  // Connecting again changes nothing.
  assert.equal((await call({ idToken: await kxToken('jai'), firebaseToken: jai.token })).status, 200);
});

test('a matching email or username alone never joins accounts', async () => {
  const jai = await emailUser('jai@kxlabs.id');
  await db.doc('usernames/jai').set({ uid: jai.uid });
  assert.equal(claims(await enter('jai')).user_id, 'kx_subjai');
});

test('an unverified email cannot be connected', async () => {
  const victim = await emailUser('victim@example.com', false);
  const reply = await call({ idToken: await kxToken('attacker'), firebaseToken: victim.token });
  assert.equal(reply.status, 403);
  assert.equal((await db.doc('kxLinks/subattacker').get()).exists, false);
});

test('one KX ID belongs to one account, and one account to one KX ID', async () => {
  const [a, b] = [await emailUser('a@example.com'), await emailUser('b@example.com')];
  assert.equal((await call({ idToken: await kxToken('jai'), firebaseToken: a.token })).status, 200);
  assert.equal((await call({ idToken: await kxToken('jai'), firebaseToken: b.token })).status, 409);
  assert.equal((await call({ idToken: await kxToken('other'), firebaseToken: a.token })).status, 409);
  assert.equal((await call({ idToken: await kxToken('other'), firebaseToken: await enter('meena') })).status, 409);
  assert.equal((await call({ idToken: await kxToken('jai'), firebaseToken: 'forged' })).status, 401);
});

test('a KX ID with its own profile is not silently replaced', async () => {
  await enter('meena');
  await db.doc('users/kx_submeena').set({ username: 'meena' });
  const jai = await emailUser('jai@example.com');
  assert.equal((await call({ idToken: await kxToken('meena'), firebaseToken: jai.token })).status, 409);
  assert.equal(claims(await enter('meena')).user_id, 'kx_submeena');
});

test('deleting the connected account frees the KX ID', async () => {
  const jai = await emailUser('jai@example.com');
  await call({ idToken: await kxToken('jai'), firebaseToken: jai.token });
  await auth.deleteUser(jai.uid);
  assert.equal(claims(await enter('jai')).user_id, 'kx_subjai');
  const again = await emailUser('jai@example.com');
  assert.equal((await call({ idToken: await kxToken('jai'), firebaseToken: again.token })).status, 200);
});
