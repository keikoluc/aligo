require('./helpers/testEnv');
const test = require('node:test');
const assert = require('node:assert/strict');
const request = require('supertest');

const app = require('../src/app');
const db = require('../src/db');
const userService = require('../src/services/userService');
const { issueToken } = require('../src/services/tokenService');

// Phone must be unique per user now (see the idx_users_phone migration).
let phoneCounter = 0;
function uniquePhone() {
  phoneCounter += 1;
  return `+99890${(1000000 + phoneCounter).toString().slice(-7)}`;
}

// A fully onboarding-complete user by default — PUT /api/profile/availability
// (below) now rejects an onboarding-incomplete driver going online (see
// onboardingService.js / profileService.setAvailability).
async function makeAuthedUser(role) {
  const user = await userService.createUser({
    email: `${role}-dash-route-${Math.random().toString(36).slice(2)}@test.com`,
    authProvider: 'email',
    isVerified: true,
  });
  await db.run(
    `UPDATE users SET role = ?, lat = ?, lng = ?, full_name = ?, phone = ?, address = ?, age = ?
     WHERE id = ?`,
    [role, 41.3, 69.24, `Test ${role}`, uniquePhone(), 'Tashkent', 30, user.id]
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

test('GET /api/dashboard/home requires auth', async () => {
  const res = await request(app).get('/api/dashboard/home');
  assert.equal(res.status, 401);
});

test('GET /api/dashboard/home returns a role-shaped payload for a shipper', async () => {
  const { token } = await makeAuthedUser('shipper');
  const res = await request(app)
    .get('/api/dashboard/home')
    .set('Authorization', `Bearer ${token}`);

  assert.equal(res.status, 200);
  assert.ok(Array.isArray(res.body.nearbyDrivers));
  assert.ok(Array.isArray(res.body.nearbyCargo));
  assert.ok(Array.isArray(res.body.trendingRoutes));
  assert.ok('unreadNotifications' in res.body.badges);
});

test('PUT /api/profile/availability toggles a driver online and back off', async () => {
  const { token } = await makeAuthedUser('driver');

  const online = await request(app)
    .put('/api/profile/availability')
    .set('Authorization', `Bearer ${token}`)
    .send({ isAvailable: true, lat: 41.31, lng: 69.25 });
  assert.equal(online.status, 200);
  assert.equal(online.body.user.isAvailable, true);

  const offline = await request(app)
    .put('/api/profile/availability')
    .set('Authorization', `Bearer ${token}`)
    .send({ isAvailable: false });
  assert.equal(offline.status, 200);
  assert.equal(offline.body.user.isAvailable, false);
});

test('PUT /api/profile/availability rejects a shipper', async () => {
  const { token } = await makeAuthedUser('shipper');
  const res = await request(app)
    .put('/api/profile/availability')
    .set('Authorization', `Bearer ${token}`)
    .send({ isAvailable: true, lat: 41.3, lng: 69.24 });
  assert.equal(res.status, 400);
});

test('GET /api/notifications and POST /api/notifications/read', async () => {
  const { token, user } = await makeAuthedUser('shipper');
  const notificationService = require('../src/services/notificationService');
  await notificationService.create(user.id, 'accepted', 'Title', 'Body');

  const list = await request(app)
    .get('/api/notifications')
    .set('Authorization', `Bearer ${token}`);
  assert.equal(list.status, 200);
  assert.equal(list.body.notifications.length, 1);
  assert.equal(list.body.badges.unreadNotifications, 1);

  const markRead = await request(app)
    .post('/api/notifications/read')
    .set('Authorization', `Bearer ${token}`);
  assert.equal(markRead.status, 200);

  const listAfter = await request(app)
    .get('/api/notifications')
    .set('Authorization', `Bearer ${token}`);
  assert.equal(listAfter.body.badges.unreadNotifications, 0);
});

test('POST /api/support/read clears the unread message badge', async () => {
  const { token, user } = await makeAuthedUser('shipper');
  await db.run(
    `INSERT INTO support_messages (user_id, role, content) VALUES (?, 'admin', 'hi')`,
    [user.id]
  );

  const before = await request(app)
    .get('/api/dashboard/home')
    .set('Authorization', `Bearer ${token}`);
  assert.equal(before.body.badges.unreadMessages, 1);

  const read = await request(app)
    .post('/api/support/read')
    .set('Authorization', `Bearer ${token}`);
  assert.equal(read.status, 200);

  const after = await request(app)
    .get('/api/dashboard/home')
    .set('Authorization', `Bearer ${token}`);
  assert.equal(after.body.badges.unreadMessages, 0);
});
