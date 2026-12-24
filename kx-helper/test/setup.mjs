// Settings for running the helper against the local Firebase emulators, with a
// made-up service account key.
import { generateKeyPairSync } from 'node:crypto';
import { CLIENTS } from './fake-kx.mjs';

export function configure(issuer) {
  const { privateKey } = generateKeyPairSync('rsa', {
    modulusLength: 2048,
    privateKeyEncoding: { type: 'pkcs8', format: 'pem' },
    publicKeyEncoding: { type: 'spki', format: 'pem' },
  });
  process.env.FIREBASE_AUTH_EMULATOR_HOST ??= '127.0.0.1:9099';
  process.env.FIRESTORE_EMULATOR_HOST ??= '127.0.0.1:8080';
  process.env.KX_ISSUER = issuer;
  process.env.KX_CLIENT_ID = CLIENTS.join(', ');
  process.env.FIREBASE_SERVICE_ACCOUNT = JSON.stringify({
    type: 'service_account',
    project_id: 'demo-pigeon',
    private_key: privateKey,
    client_email: 'test@demo-pigeon.iam.gserviceaccount.com',
  });
}
