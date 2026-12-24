// A stand-in for KX Auth, for tests only. Checks client, return address and
// PKCE like the real one. Run alone with: node fake-kx.mjs
import { createHash, randomUUID } from 'node:crypto';
import { createServer } from 'node:http';
import { exportJWK, generateKeyPair, SignJWT } from 'jose';

export const CLIENTS = ['mMOZyfrERdYzuSSkYZufkQnuGZbOYSMe', 'BbzFNIqPKsYwtJgMwrtgylblbaQTjttT'];
const { privateKey, publicKey } = await generateKeyPair('RS256');

export async function idToken(username, { issuer, audience = CLIENTS[0], age = 0, key = privateKey } = {}) {
  const now = Math.floor(Date.now() / 1000) - age;
  return new SignJWT({ preferred_username: username, email: `${username}@kxlabs.id` })
    .setProtectedHeader({ alg: 'RS256', kid: 'test' })
    .setSubject(`sub${username.replace(/[^a-z0-9]/g, '')}`)
    .setIssuer(issuer).setAudience(audience)
    .setIssuedAt(now).setExpirationTime(now + 3600)
    .sign(key);
}

export async function startFakeKx(port) {
  const issuer = `http://localhost:${port}`;
  const codes = new Map();
  const server = createServer(async (req, res) => {
    const url = new URL(req.url, issuer);
    const json = (body, status = 200) => {
      res.writeHead(status, {
        'Content-Type': 'application/json',
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Headers': 'Authorization, Content-Type',
      });
      res.end(JSON.stringify(body));
    };
    if (req.method === 'OPTIONS') return json({});
    if (url.pathname === '/.well-known/openid-configuration') {
      return json({
        issuer,
        authorization_endpoint: `${issuer}/authorize`,
        token_endpoint: `${issuer}/token`,
        jwks_uri: `${issuer}/api/auth/jwks`,
      });
    }
    if (url.pathname === '/api/auth/jwks') {
      return json({ keys: [{ ...await exportJWK(publicKey), kid: 'test', alg: 'RS256' }] });
    }
    const q = url.searchParams;
    if (url.pathname === '/authorize') {
      if (!CLIENTS.includes(q.get('client_id')) || q.get('code_challenge_method') !== 'S256'
          || !q.get('redirect_uri').endsWith('/callback')) return json({ error: 'invalid_request' }, 400);
      const back = new URL(q.get('redirect_uri'));
      back.searchParams.set('state', q.get('state'));
      if (q.has('cancel')) {
        back.searchParams.set('error', 'access_denied');
      } else if (q.get('username')) {
        const code = randomUUID();
        codes.set(code, { username: q.get('username'), challenge: q.get('code_challenge') });
        back.searchParams.set('code', code);
      } else {
        const hidden = [...q].map(([k, v]) => `<input type="hidden" name="${k}" value="${v}">`).join('');
        res.writeHead(200, { 'Content-Type': 'text/html' });
        return res.end(`<h1>${q.get('prompt') === 'create' ? 'Create a KX ID' : 'Fake KX'}</h1>
          <form>${hidden}<input name="username"><button>Go</button><button name="cancel" value="1">Cancel</button></form>`);
      }
      res.writeHead(302, { Location: back.href });
      return res.end();
    }
    if (url.pathname === '/token') {
      let body = '';
      for await (const chunk of req) body += chunk;
      const form = new URLSearchParams(body);
      const saved = codes.get(form.get('code'));
      codes.delete(form.get('code'));
      const challenge = createHash('sha256').update(form.get('code_verifier') ?? '').digest('base64url');
      if (!saved || saved.challenge !== challenge) return json({ error: 'invalid_grant' }, 400);
      return json({
        access_token: 'unused', token_type: 'Bearer', expires_in: 3600, scope: 'openid profile email',
        id_token: await idToken(saved.username, { issuer, audience: form.get('client_id') }),
      });
    }
    return json({ error: 'not_found' }, 404);
  });
  await new Promise((resolve) => server.listen(port, resolve));
  return { issuer, close: () => server.close() };
}

if (import.meta.filename === process.argv[1]) {
  console.log('Fake KX Auth at', (await startFakeKx(4455)).issuer);
}
