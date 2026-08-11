require('./helpers/testEnv');
const test = require('node:test');
const assert = require('node:assert/strict');
const request = require('supertest');

const app = require('../src/app');
const db = require('../src/db');
const otpService = require('../src/services/otpService');
const userService = require('../src/services/userService');
const { issueToken } = require('../src/services/tokenService');

// A fully onboarding-complete user by default — POST/PUT /api/cargo and
// friends now reject an onboarding-incomplete account (see
// onboardingService.js), and almost every test in this file that touches
// those routes implicitly assumed a normal, fully-registered user existed.
async function makeAuthedUser(role) {
  const user = await userService.createUser({
    email: `${role}-route-${Math.random().toString(36).slice(2)}@test.com`,
    authProvider: 'email',
    isVerified: true,
  });
  await db.run(
    `UPDATE users SET role = ?, full_name = ?, phone = ?, address = ?, age = ?, lat = ?, lng = ?
     WHERE id = ?`,
    [role, `Test ${role}`, '+998900000000', 'Tashkent', 30, 41.3, 69.24, user.id]
  );
  if (role === 'driver') {
    await db.run(
      `INSERT INTO driver_vehicles (user_id, brand_model, color, plate_number, size_label, capacity_tons)
       VALUES (?, 'Truck', 'White', '01A123AA', 'Medium', 20)`,
      [user.id]
    );
  }
  const fresh = await userService.findById(user.id);
  return { user: fresh, token: issueToken(fresh) };
}

test('GET /health responds ok', async () => {
  const res = await request(app).get('/health');
  assert.equal(res.status, 200);
  assert.equal(res.body.status, 'ok');
});

test('POST /api/auth/otp/verify returns needsRegistration for a brand-new email, without creating a user', async () => {
  const email = 'newuser-route@test.com';
  const code = await otpService.createOtp(email);

  const res = await request(app)
    .post('/api/auth/otp/verify')
    .send({ email, code });

  assert.equal(res.status, 200);
  assert.equal(res.body.needsRegistration, true);
  assert.ok(res.body.registrationToken);
  assert.equal(res.body.user, undefined);
  const stillNoUser = await userService.findByEmail(email);
  assert.equal(stillNoUser, undefined);
});

test('POST /api/auth/register creates the account and logs in using the registrationToken', async () => {
  const email = 'newuser-register-route@test.com';
  const code = await otpService.createOtp(email);

  const verify = await request(app)
    .post('/api/auth/otp/verify')
    .send({ email, code });
  assert.equal(verify.body.needsRegistration, true);

  const res = await request(app).post('/api/auth/register').send({
    registrationToken: verify.body.registrationToken,
    fullName: 'New User',
    role: 'shipper',
  });

  assert.equal(res.status, 200);
  assert.equal(res.body.user.email, email);
  assert.equal(res.body.user.fullName, 'New User');
  assert.equal(res.body.user.role, 'shipper');
  assert.ok(res.body.token);
});

test('POST /api/auth/otp/verify logs an existing user in directly, without a registrationToken', async () => {
  const email = 'case-test-route@test.com';
  const firstCode = await otpService.createOtp(email);

  const verify = await request(app)
    .post('/api/auth/otp/verify')
    .send({ email: 'CASE-TEST-ROUTE@test.com', code: firstCode });
  assert.equal(verify.body.needsRegistration, true);
  const first = await request(app).post('/api/auth/register').send({
    registrationToken: verify.body.registrationToken,
    fullName: 'Case Test',
    role: 'shipper',
  });
  assert.equal(first.status, 200);
  assert.equal(first.body.user.email, email);

  const secondCode = await otpService.createOtp(email);
  const second = await request(app)
    .post('/api/auth/otp/verify')
    .send({ email: 'Case-Test-Route@Test.com', code: secondCode });
  assert.equal(second.status, 200);
  assert.equal(second.body.needsRegistration, false);
  assert.equal(second.body.user.id, first.body.user.id);
});

test('POST /api/auth/register rejects a missing or expired registrationToken', async () => {
  const res = await request(app)
    .post('/api/auth/register')
    .send({ registrationToken: 'not-a-real-token', fullName: 'Someone', role: 'shipper' });

  assert.equal(res.status, 400);
});

test('POST /api/auth/register requires a role', async () => {
  const email = 'norole-route@test.com';
  const code = await otpService.createOtp(email);
  const verify = await request(app).post('/api/auth/otp/verify').send({ email, code });

  const res = await request(app).post('/api/auth/register').send({
    registrationToken: verify.body.registrationToken,
    fullName: 'No Role',
  });

  assert.equal(res.status, 400);
  const stillNoUser = await userService.findByEmail(email);
  assert.equal(stillNoUser, undefined);
});

test('POST /api/auth/otp/verify rejects an incorrect code', async () => {
  const email = 'baduser-route@test.com';
  await otpService.createOtp(email);

  const res = await request(app)
    .post('/api/auth/otp/verify')
    .send({ email, code: '000000' });

  assert.equal(res.status, 400);
});

test('cargo routes require authentication', async () => {
  const res = await request(app).get('/api/cargo/nearby');
  assert.equal(res.status, 401);
});

test('requireAuth rejects a blocked user even with an otherwise-valid token', async () => {
  const { user, token } = await makeAuthedUser('shipper');
  await db.run('UPDATE users SET is_blocked = 1 WHERE id = ?', [user.id]);

  const res = await request(app)
    .get('/api/profile')
    .set('Authorization', `Bearer ${token}`);
  assert.equal(res.status, 403);
});

test('GET /api/cargo/public-estimate does not require authentication', async () => {
  // helpers/testEnv.js deletes MAPBOX_ACCESS_TOKEN, so a route with valid
  // params still can't produce a real price here — assert it gets past
  // the auth/validation gates and fails at the Mapbox call instead of a
  // 401, which is what actually distinguishes this route from /estimate.
  const res = await request(app).get('/api/cargo/public-estimate').query({
    cargoType: 'general',
    pickupLat: '41.3',
    pickupLng: '69.24',
    dropoffLat: '41.33',
    dropoffLng: '69.28',
  });
  assert.equal(res.status, 502);
  assert.equal(res.body.error, 'Could not estimate a price right now.');
});

test('GET /api/cargo/public-estimate rejects missing coordinates with 400', async () => {
  const res = await request(app)
    .get('/api/cargo/public-estimate')
    .query({ cargoType: 'general' });
  assert.equal(res.status, 400);
  assert.equal(
    res.body.error,
    'cargoType, pickup and dropoff coordinates are required.'
  );
});

test('GET /api/cargo/nearby is forbidden for a shipper account', async () => {
  const { token } = await makeAuthedUser('shipper');
  const res = await request(app)
    .get('/api/cargo/nearby')
    .set('Authorization', `Bearer ${token}`);
  assert.equal(res.status, 403);
});

test('error messages are translated when X-App-Locale is set', async () => {
  const { token } = await makeAuthedUser('shipper');

  const enRes = await request(app)
    .get('/api/cargo/nearby')
    .set('Authorization', `Bearer ${token}`)
    .set('X-App-Locale', 'en');
  assert.equal(enRes.body.error, 'Only drivers can perform this action.');

  const uzRes = await request(app)
    .get('/api/cargo/nearby')
    .set('Authorization', `Bearer ${token}`)
    .set('X-App-Locale', 'uz');
  assert.equal(uzRes.body.error, 'Bu amalni faqat haydovchilar bajara oladi.');

  const ruRes = await request(app)
    .get('/api/cargo/nearby')
    .set('Authorization', `Bearer ${token}`)
    .set('X-App-Locale', 'ru');
  assert.equal(
    ruRes.body.error,
    'Это действие могут выполнять только водители.'
  );
});

test('POST /api/cargo creates a listing for an authenticated shipper', async () => {
  const { token } = await makeAuthedUser('shipper');
  const res = await request(app)
    .post('/api/cargo')
    .set('Authorization', `Bearer ${token}`)
    .send({
      cargoType: 'general',
      pickup: { label: 'A', lat: 41.3, lng: 69.24 },
      dropoff: { label: 'B', lat: 41.33, lng: 69.28 },
      price: 50000,
    });

  assert.equal(res.status, 201);
  assert.equal(res.body.listing.status, 'open');
});

test('POST /api/cargo passes weightTons and pickupDeadline through to the created listing', async () => {
  const { token } = await makeAuthedUser('shipper');
  const deadline = new Date(Date.now() + 60 * 60 * 1000).toISOString();
  const res = await request(app)
    .post('/api/cargo')
    .set('Authorization', `Bearer ${token}`)
    .send({
      cargoType: 'general',
      pickup: { label: 'A', lat: 41.3, lng: 69.24 },
      dropoff: { label: 'B', lat: 41.33, lng: 69.28 },
      price: 50000,
      weightTons: 3.5,
      pickupDeadline: deadline,
    });

  assert.equal(res.status, 201);
  assert.equal(res.body.listing.weightTons, 3.5);
  assert.equal(new Date(res.body.listing.pickupDeadline).getTime(), new Date(deadline).getTime());
});

test('POST /api/cargo lets the owner see the contact phones they set, but hides them from GET /api/cargo/nearby for another driver', async () => {
  const { token: shipperToken } = await makeAuthedUser('shipper');
  const createRes = await request(app)
    .post('/api/cargo')
    .set('Authorization', `Bearer ${shipperToken}`)
    .send({
      cargoType: 'general',
      pickup: { label: 'A', lat: 41.3, lng: 69.24 },
      dropoff: { label: 'B', lat: 41.33, lng: 69.28 },
      price: 50000,
      contactPhone: '+998901234567',
      contactPhone2: '+998907654321',
    });
  assert.equal(createRes.status, 201);
  assert.equal(createRes.body.listing.contactPhone, '+998901234567');
  assert.equal(createRes.body.listing.contactPhone2, '+998907654321');

  const { user: driver, token: driverToken } = await makeAuthedUser('driver');
  await db.run('UPDATE users SET lat = ?, lng = ? WHERE id = ?', [41.3, 69.24, driver.id]);
  const nearbyRes = await request(app)
    .get('/api/cargo/nearby')
    .set('Authorization', `Bearer ${driverToken}`);
  assert.equal(nearbyRes.status, 200);
  const seen = nearbyRes.body.listings.find((l) => l.id === createRes.body.listing.id);
  assert.equal(seen.contactPhone, null);
  assert.equal(seen.contactPhone2, null);
});

test('PUT /api/cargo/:id updates a listing owned by the requester', async () => {
  const { token } = await makeAuthedUser('shipper');
  const createRes = await request(app)
    .post('/api/cargo')
    .set('Authorization', `Bearer ${token}`)
    .send({
      cargoType: 'general',
      pickup: { label: 'A', lat: 41.3, lng: 69.24 },
      dropoff: { label: 'B', lat: 41.33, lng: 69.28 },
      price: 50000,
    });

  const res = await request(app)
    .put(`/api/cargo/${createRes.body.listing.id}`)
    .set('Authorization', `Bearer ${token}`)
    .send({
      cargoType: 'furniture',
      pickup: { label: 'A', lat: 41.3, lng: 69.24 },
      dropoff: { label: 'B', lat: 41.33, lng: 69.28 },
      price: 75000,
    });

  assert.equal(res.status, 200);
  assert.equal(res.body.listing.cargoType, 'furniture');
  assert.equal(res.body.listing.price, 75000);
});

test('PUT /api/cargo/:id passes weightTons and pickupDeadline through to the updated listing', async () => {
  const { token } = await makeAuthedUser('shipper');
  const createRes = await request(app)
    .post('/api/cargo')
    .set('Authorization', `Bearer ${token}`)
    .send({
      cargoType: 'general',
      pickup: { label: 'A', lat: 41.3, lng: 69.24 },
      dropoff: { label: 'B', lat: 41.33, lng: 69.28 },
      price: 50000,
    });

  const deadline = new Date(Date.now() + 60 * 60 * 1000).toISOString();
  const res = await request(app)
    .put(`/api/cargo/${createRes.body.listing.id}`)
    .set('Authorization', `Bearer ${token}`)
    .send({
      cargoType: 'general',
      pickup: { label: 'A', lat: 41.3, lng: 69.24 },
      dropoff: { label: 'B', lat: 41.33, lng: 69.28 },
      price: 50000,
      weightTons: 2,
      pickupDeadline: deadline,
    });

  assert.equal(res.status, 200);
  assert.equal(res.body.listing.weightTons, 2);
  assert.equal(new Date(res.body.listing.pickupDeadline).getTime(), new Date(deadline).getTime());
});

test('PUT /api/cargo/:id is rejected for a listing owned by someone else', async () => {
  const owner = await makeAuthedUser('shipper');
  const intruder = await makeAuthedUser('shipper');
  const createRes = await request(app)
    .post('/api/cargo')
    .set('Authorization', `Bearer ${owner.token}`)
    .send({
      cargoType: 'general',
      pickup: { label: 'A', lat: 41.3, lng: 69.24 },
      dropoff: { label: 'B', lat: 41.33, lng: 69.28 },
      price: 50000,
    });

  const res = await request(app)
    .put(`/api/cargo/${createRes.body.listing.id}`)
    .set('Authorization', `Bearer ${intruder.token}`)
    .send({
      cargoType: 'furniture',
      pickup: { label: 'A', lat: 41.3, lng: 69.24 },
      dropoff: { label: 'B', lat: 41.33, lng: 69.28 },
      price: 99999,
    });

  assert.equal(res.status, 409);
});

test('GET /api/profile requires auth', async () => {
  const res = await request(app).get('/api/profile');
  assert.equal(res.status, 401);
});

test('GET /api/profile returns the authenticated user, so the app can resume a session from just a stored token', async () => {
  const { user, token } = await makeAuthedUser('driver');
  const res = await request(app)
    .get('/api/profile')
    .set('Authorization', `Bearer ${token}`);
  assert.equal(res.status, 200);
  assert.equal(res.body.user.id, user.id);
  assert.equal(res.body.user.role, 'driver');
});

test('GET /api/profile/telegram/status reports unlinked for a fresh user', async () => {
  const { token } = await makeAuthedUser('shipper');
  const res = await request(app)
    .get('/api/profile/telegram/status')
    .set('Authorization', `Bearer ${token}`);
  assert.equal(res.status, 200);
  assert.equal(res.body.linked, false);
});

test('POST /api/profile/telegram/link-code issues a 6-character code', async () => {
  const { token } = await makeAuthedUser('shipper');
  const res = await request(app)
    .post('/api/profile/telegram/link-code')
    .set('Authorization', `Bearer ${token}`);
  assert.equal(res.status, 200);
  assert.equal(res.body.code.length, 6);
  assert.equal(res.body.ttlMinutes, 10);
  // No TELEGRAM_BOT_TOKEN in the test env, so the bot never starts and
  // there's no username to build a deep link from.
  assert.equal(res.body.botUsername, null);
  assert.equal(res.body.deepLink, null);
});

test('POST /api/profile/telegram/unlink is a no-op for an unlinked user', async () => {
  const { token } = await makeAuthedUser('shipper');
  const res = await request(app)
    .post('/api/profile/telegram/unlink')
    .set('Authorization', `Bearer ${token}`);
  assert.equal(res.status, 200);
  assert.equal(res.body.ok, true);
});

test('admin routes require login', async () => {
  const res = await request(app).get('/api/admin/stats');
  assert.equal(res.status, 401);
});

test('admin login with the wrong password is rejected', async () => {
  const res = await request(app)
    .post('/api/admin/login')
    .send({ password: 'wrong-password' });
  assert.equal(res.status, 401);
});

test('admin login with the right password unlocks the stats endpoint', async () => {
  const loginRes = await request(app)
    .post('/api/admin/login')
    .send({ password: 'test-admin-password' });
  assert.equal(loginRes.status, 200);
  assert.ok(loginRes.body.token);

  const statsRes = await request(app)
    .get('/api/admin/stats')
    .set('Authorization', `Bearer ${loginRes.body.token}`);
  assert.equal(statsRes.status, 200);
  assert.ok('usersByRole' in statsRes.body);
  assert.ok('listingsByStatus' in statsRes.body);
});

test('a regular user token cannot access admin routes', async () => {
  const { token } = await makeAuthedUser('shipper');
  const res = await request(app)
    .get('/api/admin/stats')
    .set('Authorization', `Bearer ${token}`);
  assert.equal(res.status, 401);
});
