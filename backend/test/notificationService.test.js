require('./helpers/testEnv');
const test = require('node:test');
const assert = require('node:assert/strict');

const db = require('../src/db');
const userService = require('../src/services/userService');
const notificationService = require('../src/services/notificationService');

let userCounter = 0;
async function makeUser() {
  userCounter += 1;
  return userService.createUser({
    email: `notif${userCounter}@test.com`,
    authProvider: 'email',
    isVerified: true,
  });
}

test('create + listRecent + unreadCounts round-trip', async () => {
  const user = await makeUser();
  await notificationService.create(user.id, 'accepted', 'Title', 'Body', { listingId: 1 });

  const recent = await notificationService.listRecent(user.id);
  assert.equal(recent.length, 1);
  assert.equal(recent[0].title, 'Title');
  assert.deepEqual(recent[0].data, { listingId: 1 });

  const before = await notificationService.unreadCounts(user.id);
  assert.equal(before.unreadNotifications, 1);
});

test('markRead resets the unread notifications count to zero', async () => {
  const user = await makeUser();
  await notificationService.create(user.id, 'accepted', 'Title', 'Body');
  await notificationService.markRead(user.id, 'notifications');

  const after = await notificationService.unreadCounts(user.id);
  assert.equal(after.unreadNotifications, 0);
});

test('unreadMessages counts admin support replies since the last read', async () => {
  const user = await makeUser();
  await db.run(
    `INSERT INTO support_messages (user_id, role, content) VALUES (?, 'admin', 'hi')`,
    [user.id]
  );

  const before = await notificationService.unreadCounts(user.id);
  assert.equal(before.unreadMessages, 1);

  await notificationService.markRead(user.id, 'support');
  const after = await notificationService.unreadCounts(user.id);
  assert.equal(after.unreadMessages, 0);
});

test('unreadMessages ignores the user\'s own support messages', async () => {
  const user = await makeUser();
  await db.run(
    `INSERT INTO support_messages (user_id, role, content) VALUES (?, 'user', 'question')`,
    [user.id]
  );

  const counts = await notificationService.unreadCounts(user.id);
  assert.equal(counts.unreadMessages, 0);
});
