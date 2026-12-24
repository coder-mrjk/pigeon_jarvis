// The helper and a fake KX Auth, for running the app against the emulators.
import { createServer } from 'node:http';
import { startFakeKx } from './fake-kx.mjs';
import { configure } from './setup.mjs';

const { issuer } = await startFakeKx(4455);
configure(issuer);
const helper = await import('../api/kx-login.js');
createServer(async (req, res) => {
  let body = '';
  for await (const chunk of req) body += chunk;
  const answer = req.method === 'OPTIONS'
    ? helper.OPTIONS()
    : await helper.POST(new Request('http://localhost/', { method: 'POST', body }));
  res.writeHead(answer.status, Object.fromEntries(answer.headers));
  res.end(await answer.text());
}).listen(4456, () => console.log(`KX ${issuer}, helper http://localhost:4456/api/kx-login`));
