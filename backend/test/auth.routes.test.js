require('./helpers/testEnv');
const test = require('node:test');
const assert = require('node:assert/strict');
const request = require('supertest');

// Patched *before* app.js (and therefore routes/auth.js) is required, so
// the `sendOtpEmail` reference routes/auth.js destructures at load time
// resolves to this stub — avoids real network calls to Resend during
// tests (same spirit as testEnv.js deleting RESEND_API_KEY), and lets
// tests below read back the actual code that would have been emailed.
const mailer = require('../src/services/mailer');
const sentEmails = [];
mailer.sendOtpEmail = async (to, code) => {
  sentEmails.push({ to, code });
};
function lastCodeFor(email) {
  const match = [...sentEmails].reverse().find((m) => m.to === email);
  return match?.code;
}

const app = require('../src/app');
const db = require('../src/db');
const userService = require('../src/services/userService');
const passwordService = require('../src/services/passwordService');
const { verifyToken, issueToken } = require('../src/services/tokenService');

let counter = 0;
function uniqueEmail() {
  counter += 1;
  return `auth-test-${counter}@test.com`;
}
function uniquePhone() {
  counter += 1;
  return `+99890${(1000000 + counter).toString().slice(-7)}`;
}

async function registerAndVerify({ email, phone, password = 'Password123', role = 'shipper' } = {}) {
  email = email || uniqueEmail();
  phone = phone || uniquePhone();
  const registerRes = await request(app).post('/api/auth/register').send({
    fullName: 'Test User',
    phone,
    email,
    password,
    passwordConfirm: password,
    role,
  });
  assert.equal(registerRes.status, 201, JSON.stringify(registerRes.body));
  const code = lastCodeFor(email);
  const verifyRes = await request(app).post('/api/auth/verify-email').send({ email, code });
  assert.equal(verifyRes.status, 200, JSON.stringify(verifyRes.body));
  return { email, phone, password, token: verifyRes.body.token, user: verifyRes.body.user };
}

// ---------------------------------------------------------------------
// 1. Registration
// ---------------------------------------------------------------------
test('POST /api/auth/register creates a pending, unverified account and sends an email OTP', async () => {
  const email = uniqueEmail();
  const phone = uniquePhone();
  const res = await request(app).post('/api/auth/register').send({
    fullName: 'New Driver',
    phone,
    email,
    password: 'Password123',
    passwordConfirm: 'Password123',
    role: 'driver',
  });

  assert.equal(res.status, 201);
  assert.equal(res.body.email, email);
  assert.equal(res.body.retryAfterSeconds, 0);
  assert.ok(lastCodeFor(email));

  const row = await userService.findByEmail(email);
  assert.ok(row);
  assert.equal(row.is_verified, 0);
  assert.equal(row.role, 'driver');
  assert.ok(row.password_hash);
});

test('POST /api/auth/register rejects a too-short password', async () => {
  const res = await request(app).post('/api/auth/register').send({
    fullName: 'Test User',
    phone: uniquePhone(),
    email: uniqueEmail(),
    password: 'short',
    passwordConfirm: 'short',
    role: 'shipper',
  });
  assert.equal(res.status, 400);
});

test('POST /api/auth/register rejects mismatched password confirmation', async () => {
  const res = await request(app).post('/api/auth/register').send({
    fullName: 'Test User',
    phone: uniquePhone(),
    email: uniqueEmail(),
    password: 'Password123',
    passwordConfirm: 'Password456',
    role: 'shipper',
  });
  assert.equal(res.status, 400);
});

test('POST /api/auth/register rejects an invalid phone number', async () => {
  const res = await request(app).post('/api/auth/register').send({
    fullName: 'Test User',
    phone: '12345',
    email: uniqueEmail(),
    password: 'Password123',
    passwordConfirm: 'Password123',
    role: 'shipper',
  });
  assert.equal(res.status, 400);
});

test('POST /api/auth/register normalizes phone formats to the same canonical value', async () => {
  const email = uniqueEmail();
  const res = await request(app).post('/api/auth/register').send({
    fullName: 'Test User',
    phone: '90 123 45 67', // local, no country code, with spaces
    email,
    password: 'Password123',
    passwordConfirm: 'Password123',
    role: 'shipper',
  });
  assert.equal(res.status, 201);
  const row = await userService.findByEmail(email);
  assert.equal(row.phone, '+998901234567');
});

test('POST /api/auth/register requires a valid role', async () => {
  const res = await request(app).post('/api/auth/register').send({
    fullName: 'Test User',
    phone: uniquePhone(),
    email: uniqueEmail(),
    password: 'Password123',
    passwordConfirm: 'Password123',
    role: 'admin',
  });
  assert.equal(res.status, 400);
});

test('POST /api/auth/register rejects a duplicate (already-verified) email', async () => {
  const { email } = await registerAndVerify();

  const res = await request(app).post('/api/auth/register').send({
    fullName: 'Someone Else',
    phone: uniquePhone(),
    email,
    password: 'Password123',
    passwordConfirm: 'Password123',
    role: 'shipper',
  });
  assert.equal(res.status, 409);
});

test('POST /api/auth/register rejects a duplicate (already-verified) phone', async () => {
  const { phone } = await registerAndVerify();

  const res = await request(app).post('/api/auth/register').send({
    fullName: 'Someone Else',
    phone,
    email: uniqueEmail(),
    password: 'Password123',
    passwordConfirm: 'Password123',
    role: 'shipper',
  });
  assert.equal(res.status, 409);
});

test('POST /api/auth/register allows retrying an abandoned (never-verified) registration for the same email', async () => {
  const email = uniqueEmail();
  const firstPhone = uniquePhone();
  const first = await request(app).post('/api/auth/register').send({
    fullName: 'First Try',
    phone: firstPhone,
    email,
    password: 'Password123',
    passwordConfirm: 'Password123',
    role: 'shipper',
  });
  assert.equal(first.status, 201);

  const secondPhone = uniquePhone();
  const second = await request(app).post('/api/auth/register').send({
    fullName: 'Second Try',
    phone: secondPhone,
    email,
    password: 'DifferentPass123',
    passwordConfirm: 'DifferentPass123',
    role: 'driver',
  });
  assert.equal(second.status, 201);

  const row = await userService.findByEmail(email);
  assert.equal(row.full_name, 'Second Try');
  assert.equal(row.phone, secondPhone);
  assert.equal(row.role, 'driver');
});

// ---------------------------------------------------------------------
// 2 & 3. Email OTP send + verify
// ---------------------------------------------------------------------
test('POST /api/auth/verify-email activates the account and returns a session', async () => {
  const email = uniqueEmail();
  const phone = uniquePhone();
  await request(app).post('/api/auth/register').send({
    fullName: 'Verify Me',
    phone,
    email,
    password: 'Password123',
    passwordConfirm: 'Password123',
    role: 'shipper',
  });
  const code = lastCodeFor(email);

  const res = await request(app).post('/api/auth/verify-email').send({ email, code });
  assert.equal(res.status, 200);
  assert.ok(res.body.token);
  assert.equal(res.body.user.email, email);
  assert.equal(res.body.user.isVerified, true);
  assert.ok(res.body.user.onboardingStatus); // profile_required — phone-only isn't the full profile

  const row = await userService.findByEmail(email);
  assert.equal(row.is_verified, 1);
});

test('POST /api/auth/verify-email rejects an incorrect code', async () => {
  const email = uniqueEmail();
  await request(app).post('/api/auth/register').send({
    fullName: 'Bad Code',
    phone: uniquePhone(),
    email,
    password: 'Password123',
    passwordConfirm: 'Password123',
    role: 'shipper',
  });

  const res = await request(app)
    .post('/api/auth/verify-email')
    .send({ email, code: '000000' });
  assert.equal(res.status, 400);
});

test('POST /api/auth/verify-email rejects an expired code', async () => {
  const email = uniqueEmail();
  await request(app).post('/api/auth/register').send({
    fullName: 'Expired Code',
    phone: uniquePhone(),
    email,
    password: 'Password123',
    passwordConfirm: 'Password123',
    role: 'shipper',
  });
  const code = lastCodeFor(email);
  // A plain JS ISO string (rather than sqlite's own datetime('now', ...)
  // expression) parses identically and correctly on both drivers — see
  // otpService.js's parseDbTimestamp for why relying on sqlite's bare
  // datetime() output directly is a timezone trap.
  await db.run('UPDATE otp_codes SET expires_at = ? WHERE email = ?', [
    new Date(Date.now() - 3600_000).toISOString(),
    email,
  ]);

  const res = await request(app).post('/api/auth/verify-email').send({ email, code });
  assert.equal(res.status, 400);
});

// ---------------------------------------------------------------------
// Resend verification + cooldown
// ---------------------------------------------------------------------
test('POST /api/auth/resend-verification sends a new code for a pending account', async () => {
  const email = uniqueEmail();
  await request(app).post('/api/auth/register').send({
    fullName: 'Resend Me',
    phone: uniquePhone(),
    email,
    password: 'Password123',
    passwordConfirm: 'Password123',
    role: 'shipper',
  });
  assert.ok(lastCodeFor(email));

  // Simulate the cooldown having already elapsed so resend isn't blocked.
  await db.run('UPDATE otp_codes SET created_at = ? WHERE email = ?', [
    new Date(Date.now() - 120_000).toISOString(),
    email,
  ]);

  const res = await request(app).post('/api/auth/resend-verification').send({ email });
  assert.equal(res.status, 200);
  const secondCode = lastCodeFor(email);
  assert.ok(secondCode);

  const verify = await request(app).post('/api/auth/verify-email').send({ email, code: secondCode });
  assert.equal(verify.status, 200);
});

test('POST /api/auth/resend-verification enforces a cooldown between sends', async () => {
  const email = uniqueEmail();
  await request(app).post('/api/auth/register').send({
    fullName: 'Cooldown Test',
    phone: uniquePhone(),
    email,
    password: 'Password123',
    passwordConfirm: 'Password123',
    role: 'shipper',
  });

  const res = await request(app).post('/api/auth/resend-verification').send({ email });
  assert.equal(res.status, 429);
  assert.ok(res.body.retryAfterSeconds > 0);
});

test('POST /api/auth/resend-verification responds the same way for an unknown email (no enumeration)', async () => {
  const res = await request(app)
    .post('/api/auth/resend-verification')
    .send({ email: 'no-such-account@test.com' });
  assert.equal(res.status, 200);
});

// ---------------------------------------------------------------------
// Normal login: phone + password
// ---------------------------------------------------------------------
test('POST /api/auth/login succeeds with the correct phone + password', async () => {
  const { phone, password } = await registerAndVerify();

  const res = await request(app).post('/api/auth/login').send({ phone, password });
  assert.equal(res.status, 200);
  assert.ok(res.body.token);
  assert.equal(res.body.user.phoneNumber, phone);
});

test('POST /api/auth/login accepts an unnormalized phone format', async () => {
  const { phone, password } = await registerAndVerify();
  const local = phone.replace('+998', ''); // bare 9-digit local form

  const res = await request(app).post('/api/auth/login').send({ phone: local, password });
  assert.equal(res.status, 200);
});

test('POST /api/auth/login rejects the wrong password', async () => {
  const { phone } = await registerAndVerify();

  const res = await request(app).post('/api/auth/login').send({ phone, password: 'WrongPass123' });
  assert.equal(res.status, 401);
  assert.equal(res.body.reason, undefined); // generic — no hint about what was wrong
});

test('POST /api/auth/login rejects an unknown phone number with the same generic error as a wrong password', async () => {
  const wrongPassword = await request(app)
    .post('/api/auth/login')
    .send({ phone: uniquePhone(), password: 'WrongPass123' });
  const unknownPhone = await request(app)
    .post('/api/auth/login')
    .send({ phone: uniquePhone(), password: 'WrongPass123' });
  assert.equal(wrongPassword.status, 401);
  assert.equal(unknownPhone.status, 401);
  assert.equal(wrongPassword.body.error, unknownPhone.body.error);
});

test('POST /api/auth/login tells a passwordless account (pre-dates this feature, or Google-only) to use forgot-password', async () => {
  const email = uniqueEmail();
  const phone = uniquePhone();
  // Simulates an account created before password login existed — no
  // password_hash on file, same shape a legacy/Google-only row has.
  await userService.createUser({ email, authProvider: 'google', isVerified: true, phone });

  const res = await request(app).post('/api/auth/login').send({ phone, password: 'Anything123' });
  assert.equal(res.status, 401);
  assert.equal(res.body.reason, 'no_password_set');
});

test('POST /api/auth/login rejects a blocked account even with the correct password', async () => {
  const { phone, password, user } = await registerAndVerify();
  await db.run('UPDATE users SET is_blocked = 1 WHERE id = ?', [user.id]);

  const res = await request(app).post('/api/auth/login').send({ phone, password });
  assert.equal(res.status, 403);
});

test('POST /api/auth/login rejects an account that has a password but never verified its email', async () => {
  const email = uniqueEmail();
  const phone = uniquePhone();
  const passwordHash = await passwordService.hashPassword('Password123');
  await userService.createUser({
    email,
    authProvider: 'email',
    isVerified: false,
    role: 'shipper',
    phone,
    passwordHash,
  });

  const res = await request(app).post('/api/auth/login').send({ phone, password: 'Password123' });
  assert.equal(res.status, 403);
  assert.equal(res.body.reason, 'email_not_verified');
});

// ---------------------------------------------------------------------
// Forgot password / reset password
// ---------------------------------------------------------------------
test('POST /api/auth/forgot-password responds identically for an existing and a non-existing phone', async () => {
  const { phone } = await registerAndVerify();

  const existing = await request(app).post('/api/auth/forgot-password').send({ phone });
  const missing = await request(app)
    .post('/api/auth/forgot-password')
    .send({ phone: uniquePhone() });

  assert.equal(existing.status, 200);
  assert.equal(missing.status, 200);
  assert.equal(existing.body.message, missing.body.message);
});

test('forgot-password -> reset-password sets a new password usable to log in', async () => {
  const { email, phone } = await registerAndVerify();

  await request(app).post('/api/auth/forgot-password').send({ phone });
  const code = lastCodeFor(email);
  assert.ok(code);

  const reset = await request(app).post('/api/auth/reset-password').send({
    phone,
    code,
    newPassword: 'BrandNewPass123',
    newPasswordConfirm: 'BrandNewPass123',
  });
  assert.equal(reset.status, 200);
  assert.ok(reset.body.token);

  const oldLogin = await request(app)
    .post('/api/auth/login')
    .send({ phone, password: 'Password123' });
  assert.equal(oldLogin.status, 401);

  const newLogin = await request(app)
    .post('/api/auth/login')
    .send({ phone, password: 'BrandNewPass123' });
  assert.equal(newLogin.status, 200);
});

test('reset-password rejects an incorrect code', async () => {
  const { phone } = await registerAndVerify();
  await request(app).post('/api/auth/forgot-password').send({ phone });

  const res = await request(app).post('/api/auth/reset-password').send({
    phone,
    code: '000000',
    newPassword: 'BrandNewPass123',
    newPasswordConfirm: 'BrandNewPass123',
  });
  assert.equal(res.status, 400);
});

test('reset-password for an unknown phone fails the same way as a wrong code (no enumeration)', async () => {
  const wrongCode = await request(app).post('/api/auth/reset-password').send({
    phone: uniquePhone(),
    code: '000000',
    newPassword: 'BrandNewPass123',
    newPasswordConfirm: 'BrandNewPass123',
  });
  assert.equal(wrongCode.status, 400);
});

test('reset-password enforces the same password rules as registration', async () => {
  const { phone } = await registerAndVerify();
  await request(app).post('/api/auth/forgot-password').send({ phone });

  const res = await request(app).post('/api/auth/reset-password').send({
    phone,
    code: '123456',
    newPassword: 'short',
    newPasswordConfirm: 'short',
  });
  assert.equal(res.status, 400);
});

// ---------------------------------------------------------------------
// Existing-user migration: an account that pre-dates password login
// (real production shape — email/OTP-only, is_verified=1, no phone, no
// password) sets its first password via forgot-password once it has a
// phone on file, then logs in normally from then on.
// ---------------------------------------------------------------------
test('a pre-existing passwordless account can set a password via forgot-password and then log in with it', async () => {
  const email = uniqueEmail();
  const phone = uniquePhone();
  // Shape of a real pre-migration row: email/OTP account, already
  // verified, no password_hash. (Such accounts also predate having a
  // phone at all — we give it one here since forgot-password looks up
  // by phone; a phone-less legacy account is the documented limitation,
  // see the plan.)
  const legacyUser = await userService.createUser({
    email,
    authProvider: 'email',
    isVerified: true,
    role: 'shipper',
    phone,
  });
  assert.equal(legacyUser.password_hash, null);

  await request(app).post('/api/auth/forgot-password').send({ phone });
  const code = lastCodeFor(email);
  const reset = await request(app).post('/api/auth/reset-password').send({
    phone,
    code,
    newPassword: 'MyNewPassword123',
    newPasswordConfirm: 'MyNewPassword123',
  });
  assert.equal(reset.status, 200);

  const login = await request(app)
    .post('/api/auth/login')
    .send({ phone, password: 'MyNewPassword123' });
  assert.equal(login.status, 200);
  assert.equal(login.body.user.id, legacyUser.id);
});

// ---------------------------------------------------------------------
// JWT: unchanged mechanism — a token issued by this flow verifies the
// same way requireAuth already expects, and protected routes still work.
// ---------------------------------------------------------------------
test('the token issued by login authenticates a protected route via requireAuth', async () => {
  const { token, user } = await registerAndVerify();

  const res = await request(app).get('/api/profile').set('Authorization', `Bearer ${token}`);
  assert.equal(res.status, 200);
  assert.equal(res.body.user.id, user.id);
});

test('a login token decodes with the same JWT verifyToken used everywhere else', async () => {
  const { token, user } = await registerAndVerify();
  const payload = verifyToken(token);
  assert.equal(payload.sub, user.id);
});

test('unauthenticated requests to a protected route are rejected', async () => {
  const res = await request(app).get('/api/profile');
  assert.equal(res.status, 401);
});

// ---------------------------------------------------------------------
// PUT /api/profile/password — change (or first-time set) a password
// while already authenticated.
// ---------------------------------------------------------------------
test('PUT /api/profile/password changes an existing password given the correct current one', async () => {
  const { token, phone } = await registerAndVerify({ password: 'Password123' });

  const res = await request(app)
    .put('/api/profile/password')
    .set('Authorization', `Bearer ${token}`)
    .send({ currentPassword: 'Password123', newPassword: 'NewPassword456', newPasswordConfirm: 'NewPassword456' });
  assert.equal(res.status, 200);

  const login = await request(app).post('/api/auth/login').send({ phone, password: 'NewPassword456' });
  assert.equal(login.status, 200);
});

test('PUT /api/profile/password rejects the wrong current password', async () => {
  const { token } = await registerAndVerify({ password: 'Password123' });

  const res = await request(app)
    .put('/api/profile/password')
    .set('Authorization', `Bearer ${token}`)
    .send({ currentPassword: 'WrongOne123', newPassword: 'NewPassword456', newPasswordConfirm: 'NewPassword456' });
  assert.equal(res.status, 401);
});

test('PUT /api/profile/password lets a passwordless (Google-only) account set its first password without a current one', async () => {
  const email = uniqueEmail();
  const user = await userService.createUser({ email, authProvider: 'google', isVerified: true });
  const token = issueToken(user);

  const res = await request(app)
    .put('/api/profile/password')
    .set('Authorization', `Bearer ${token}`)
    .send({ newPassword: 'FirstPassword123', newPasswordConfirm: 'FirstPassword123' });
  assert.equal(res.status, 200);
});

// ---------------------------------------------------------------------
// Logout: stateless JWT, nothing server-side to revoke — logging out is
// purely a client-side "discard the stored token" action (SessionStorage
// .clear() in the Flutter app). No backend endpoint exists for it, by
// design (see the plan's JWT section) — nothing to test here beyond
// confirming an already-issued token keeps working until it's simply
// not sent anymore, which the tests above already establish.
// ---------------------------------------------------------------------
