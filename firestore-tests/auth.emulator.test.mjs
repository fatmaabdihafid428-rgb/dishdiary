import assert from 'node:assert/strict';
import test from 'node:test';

const authApi =
  'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts';

test('Auth Emulator supports email/password registration and sign-in', async () => {
  const email = `dishdiary-${Date.now()}@example.test`;
  const password = 'Test-password-123!';
  const signUp = await fetch(`${authApi}:signUp?key=demo-api-key`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password, returnSecureToken: true }),
  });
  if (!signUp.ok) assert.fail(await signUp.text());
  const createdAccount = await signUp.json();
  assert.ok(createdAccount.localId);

  const signIn = await fetch(
    `${authApi}:signInWithPassword?key=demo-api-key`,
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password, returnSecureToken: true }),
    },
  );
  if (!signIn.ok) assert.fail(await signIn.text());
  const signedInAccount = await signIn.json();
  assert.equal(signedInAccount.localId, createdAccount.localId);
  assert.ok(signedInAccount.idToken);
});
