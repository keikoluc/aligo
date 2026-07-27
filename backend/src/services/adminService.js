const db = require('../db');

// Postgres returns COUNT()/AVG() as numeric strings (to avoid silent
// precision loss) while better-sqlite3 returns real JS numbers for the
// same query — normalize here so the admin panel's JSON contract
// doesn't depend on which DB is active.
function toNumberOrNull(value) {
  return value == null ? null : Number(value);
}

async function getStats() {
  const [userRows, listingRows, ratingRow, verificationRow, priceRow] =
    await Promise.all([
      db.all("SELECT role, COUNT(*) AS count FROM users GROUP BY role"),
      db.all('SELECT status, COUNT(*) AS count FROM cargo_listings GROUP BY status'),
      db.get('SELECT COUNT(*) AS count, AVG(stars) AS avg_stars FROM ratings'),
      db.get(
        'SELECT SUM(is_verified) AS verified, COUNT(*) AS total FROM users'
      ),
      db.get('SELECT AVG(price) AS avg_price FROM cargo_listings'),
    ]);

  const verified = toNumberOrNull(verificationRow.verified) ?? 0;
  const totalUsers = toNumberOrNull(verificationRow.total) ?? 0;

  return {
    usersByRole: Object.fromEntries(
      userRows.map((r) => [r.role || 'unassigned', toNumberOrNull(r.count)])
    ),
    listingsByStatus: Object.fromEntries(
      listingRows.map((r) => [r.status, toNumberOrNull(r.count)])
    ),
    totalRatings: toNumberOrNull(ratingRow.count) ?? 0,
    avgRating: toNumberOrNull(ratingRow.avg_stars),
    verifiedUsers: verified,
    pendingVerification: totalUsers - verified,
    avgListingPrice: toNumberOrNull(priceRow.avg_price),
  };
}

// Buckets a list of DB timestamps into per-day counts over `dayKeys` —
// done in JS rather than SQL so the same code works whether created_at is
// Postgres TIMESTAMPTZ or SQLite's TEXT datetime string, with no
// dialect-specific date-truncation/filtering needed.
function bucketByDay(timestamps, dayKeys) {
  const buckets = new Map(dayKeys.map((key) => [key, 0]));
  for (const ts of timestamps) {
    const day = new Date(ts).toISOString().slice(0, 10);
    if (buckets.has(day)) buckets.set(day, buckets.get(day) + 1);
  }
  return Array.from(buckets.entries()).map(([date, count]) => ({ date, count }));
}

// All UTC calendar-day keys ("YYYY-MM-DD") from `start` through `end`,
// inclusive — the x-axis for signupsByDay/listingsByDay.
function dayKeysBetween(start, end) {
  const keys = [];
  const cursor = new Date(Date.UTC(start.getUTCFullYear(), start.getUTCMonth(), start.getUTCDate()));
  const last = new Date(Date.UTC(end.getUTCFullYear(), end.getUTCMonth(), end.getUTCDate()));
  while (cursor.getTime() <= last.getTime()) {
    keys.push(cursor.toISOString().slice(0, 10));
    cursor.setUTCDate(cursor.getUTCDate() + 1);
  }
  return keys;
}

// `options` is either a bare number of trailing days ending today (the
// original call shape — still how existing callers and tests invoke this),
// or { days, to } / { from, to } to look at any past window, e.g. an admin
// picking a specific month instead of only ever "the last 30 days".
async function getAnalytics(options = 30) {
  const opts = typeof options === 'number' ? { days: options } : options || {};
  const rangeEnd = opts.to ? new Date(opts.to) : new Date();
  const rangeStart = opts.from
    ? new Date(opts.from)
    : new Date(rangeEnd.getTime() - ((opts.days || 30) - 1) * 24 * 60 * 60 * 1000);
  const dayKeys = dayKeysBetween(rangeStart, rangeEnd);
  const dayKeySet = new Set(dayKeys);

  const [userRows, listingRows, vehicleRow, topDriverRows] = await Promise.all([
    db.all('SELECT created_at FROM users ORDER BY created_at DESC'),
    db.all('SELECT created_at, cargo_type FROM cargo_listings ORDER BY created_at DESC'),
    db.get(`
      SELECT
        SUM(has_refrigeration) AS refrigeration,
        SUM(has_side_rear_tent) AS side_rear_tent,
        SUM(has_lift) AS lift,
        SUM(has_tie_down_straps) AS tie_down_straps,
        COUNT(*) AS total
      FROM driver_vehicles
    `),
    db.all(`
      SELECT u.id, u.full_name, u.email, COUNT(r.id) AS rating_count, AVG(r.stars) AS avg_stars
      FROM users u
      JOIN ratings r ON r.ratee_id = u.id
      WHERE u.role = 'driver'
      GROUP BY u.id, u.full_name, u.email
      ORDER BY avg_stars DESC, rating_count DESC
      LIMIT 10
    `),
  ]);

  // Scoped to the same window as the day buckets above, rather than an
  // all-time GROUP BY — an admin picking a past month expects the cargo
  // mix for that month, not the site's lifetime totals.
  const cargoTypeCounts = new Map();
  for (const row of listingRows) {
    const day = new Date(row.created_at).toISOString().slice(0, 10);
    if (!dayKeySet.has(day)) continue;
    cargoTypeCounts.set(row.cargo_type, (cargoTypeCounts.get(row.cargo_type) || 0) + 1);
  }

  return {
    signupsByDay: bucketByDay(userRows.map((r) => r.created_at), dayKeys),
    listingsByDay: bucketByDay(listingRows.map((r) => r.created_at), dayKeys),
    cargoTypeDistribution: Object.fromEntries(cargoTypeCounts),
    vehicleAmenities: {
      refrigeration: toNumberOrNull(vehicleRow.refrigeration) ?? 0,
      sideRearTent: toNumberOrNull(vehicleRow.side_rear_tent) ?? 0,
      lift: toNumberOrNull(vehicleRow.lift) ?? 0,
      tieDownStraps: toNumberOrNull(vehicleRow.tie_down_straps) ?? 0,
      totalVehicles: toNumberOrNull(vehicleRow.total) ?? 0,
    },
    topRatedDrivers: topDriverRows.map((r) => ({
      id: r.id,
      fullName: r.full_name,
      email: r.email,
      ratingCount: toNumberOrNull(r.rating_count),
      avgRating: toNumberOrNull(r.avg_stars),
    })),
  };
}

async function listUsers(search) {
  const SELECT =
    'SELECT id, email, full_name, role, phone, is_verified, is_blocked, created_at FROM users';
  if (search) {
    return db.all(
      `${SELECT} WHERE email LIKE ? OR full_name LIKE ? ORDER BY id DESC LIMIT 200`,
      [`%${search}%`, `%${search}%`]
    );
  }
  return db.all(`${SELECT} ORDER BY id DESC LIMIT 200`);
}

async function listListings(status) {
  const SELECT =
    'SELECT id, cargo_type, status, price, shipper_id, driver_id, created_at FROM cargo_listings';
  if (status) {
    return db.all(`${SELECT} WHERE status = ? ORDER BY created_at DESC LIMIT 200`, [
      status,
    ]);
  }
  return db.all(`${SELECT} ORDER BY created_at DESC LIMIT 200`);
}

// Admin override: force a listing off the board regardless of whose turn
// it is to act, for moderation (e.g. a stuck or disputed delivery).
// Completed listings are left alone — the trade already happened.
async function forceCancelListing(listingId) {
  const result = await db.run(
    "UPDATE cargo_listings SET status = 'cancelled' WHERE id = ? AND status != 'completed'",
    [listingId]
  );
  return { ok: result.changes > 0 };
}

async function setUserBlocked(userId, isBlocked) {
  const result = await db.run('UPDATE users SET is_blocked = ? WHERE id = ?', [
    isBlocked ? 1 : 0,
    userId,
  ]);
  return { ok: result.changes > 0 };
}

module.exports = {
  getStats,
  getAnalytics,
  listUsers,
  listListings,
  forceCancelListing,
  setUserBlocked,
};
