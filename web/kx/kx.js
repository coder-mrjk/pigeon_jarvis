// Sign in with KX in the browser. The protocol (PKCE, state, token checks) is
// handled by oidc-client-ts, stored next to this file.
const library = new Promise((resolve, reject) => {
  const script = document.createElement('script');
  script.src = new URL('oidc-client-ts.min.js', import.meta.url).href;
  script.onload = () => resolve(window.oidc);
  script.onerror = () => reject(new Error('offline'));
  document.head.append(script);
});

async function manager(issuer, clientId) {
  const { UserManager } = await library;
  return new UserManager({
    authority: issuer,
    client_id: clientId,
    redirect_uri: `${location.origin}/callback`,
    scope: 'openid profile email',
    automaticSilentRenew: false,
  });
}

/** Leaves for KX Auth. Settles only if the person comes back without finishing. */
export async function signIn(issuer, clientId, create, connect) {
  const kx = await manager(issuer, clientId);
  await new Promise((resolve, reject) => {
    addEventListener('pageshow', (e) => e.persisted && resolve(), { once: true });
    kx.signinRedirect({ prompt: create ? 'create' : undefined, state: { connect } })
      .catch(reject);
  });
}

/** Finishes at /callback. Replies { idToken, connect } or { error }. */
export async function finish(issuer, clientId, url) {
  const kx = await manager(issuer, clientId);
  try {
    const user = await kx.signinRedirectCallback(url);
    return { idToken: user.id_token, connect: user.state?.connect === true };
  } catch (e) {
    console.error('KX sign-in failed:', e);
    return { error: e.error === 'access_denied' ? 'cancelled' : 'failed' };
  } finally {
    // PIGEON keeps its own session, so no KX tokens stay in the browser.
    await kx.removeUser();
    await kx.clearStaleState();
  }
}
