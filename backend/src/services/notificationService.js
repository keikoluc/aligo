const db = require('../db');

// Persists the same transactional events cargoListingService already sends
// as push/Telegram (accept/pickup/complete/cancel/release/rate), so the
// in-app bell has something to show without a separate background job.
async function create(userId, type, title, body, data) {
  if (!userId) return;
  await db.run(
    `INSERT INTO notifications (user_id, type, title, body, data) VALUES (?, ?, ?, ?, ?)`,
    [userId, type, title, body || null, data ? JSON.stringify(data) : null]
  );
}

async function listRecent(userId, limit = 30) {
  const rows = await db.all(
    'SELECT * FROM notifications WHERE user_id = ? ORDER BY created_at DESC, id DESC LIMIT ?',
    [userId, limit]
  );
  return rows.map((row) => ({
    id: row.id,
    type: row.type,
    title: row.title,
    body: row.body,
    data: row.data ? JSON.parse(row.data) : null,
    createdAt: row.created_at,
  }));
}

// Both counts use a read-cursor on the user row (notifications_last_read_at /
// support_last_read_at) rather than a per-row "read" flag — cheap to update
// with a single UPDATE, no need to touch every row when the user checks in.
async function unreadCounts(userId) {
  const user = await db.get(
    'SELECT notifications_last_read_at, support_last_read_at FROM users WHERE id = ?',
    [userId]
  );

  const notificationsRow = await db.get(
    user.notifications_last_read_at
      ? 'SELECT COUNT(*) AS count FROM notifications WHERE user_id = ? AND created_at > ?'
      : 'SELECT COUNT(*) AS count FROM notifications WHERE user_id = ?',
    user.notifications_last_read_at ? [userId, user.notifications_last_read_at] : [userId]
  );

  const supportRow = await db.get(
    user.support_last_read_at
      ? "SELECT COUNT(*) AS count FROM support_messages WHERE user_id = ? AND role = 'admin' AND created_at > ?"
      : "SELECT COUNT(*) AS count FROM support_messages WHERE user_id = ? AND role = 'admin'",
    user.support_last_read_at ? [userId, user.support_last_read_at] : [userId]
  );

  return {
    unreadNotifications: Number(notificationsRow.count) || 0,
    unreadMessages: Number(supportRow.count) || 0,
  };
}

async function markRead(userId, kind) {
  const column = kind === 'support' ? 'support_last_read_at' : 'notifications_last_read_at';
  await db.run(`UPDATE users SET ${column} = ? WHERE id = ?`, [
    new Date().toISOString(),
    userId,
  ]);
  return { ok: true };
}

module.exports = { create, listRecent, unreadCounts, markRead };
