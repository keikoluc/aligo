const db = require('../db');
const { haversineKm, toPublicListing } = require('./cargoListingService');

// Postgres returns COUNT()/AVG() as numeric strings while better-sqlite3
// returns real JS numbers for the same query — normalize here so the JSON
// contract doesn't depend on which DB is active (same quirk handled
// locally in adminService.js and cargoListingService.js).
function toNumberOrNull(value) {
  return value == null ? null : Number(value);
}

function toPublicDriver(row, originLat, originLng) {
  return {
    id: row.id,
    fullName: row.full_name,
    phone: row.phone,
    ratingAvg: toNumberOrNull(row.rating_avg),
    ratingCount: toNumberOrNull(row.rating_count) ?? 0,
    vehicle: {
      brandModel: row.brand_model,
      color: row.color,
      sizeLabel: row.size_label,
      capacityTons: row.capacity_tons ?? null,
    },
    dropoff:
      row.available_dropoff_label != null
        ? {
            label: row.available_dropoff_label,
            lat: row.available_dropoff_lat,
            lng: row.available_dropoff_lng,
          }
        : null,
    departsAt: row.available_departs_at,
    distanceKm: haversineKm(originLat, originLng, row.lat, row.lng),
  };
}

// Score blends distance, rating, and how recently they went online/posted
// — a transparent, explainable stand-in for "AI recommended", not a real
// ML model (see plan). Higher is better.
function score({ distanceKm, ratingAvg, recencyHours }) {
  const distanceScore = 1 / (1 + distanceKm);
  const ratingScore = (ratingAvg ?? 3) / 5;
  const recencyScore = 1 / (1 + Math.max(recencyHours, 0));
  return distanceScore * 0.5 + ratingScore * 0.3 + recencyScore * 0.2;
}

async function listNearbyDrivers(originLat, originLng, limit = 10) {
  const rows = await db.all(`
    SELECT u.id, u.full_name, u.phone, u.lat, u.lng,
           u.available_dropoff_label, u.available_dropoff_lat, u.available_dropoff_lng,
           u.available_departs_at, u.availability_updated_at,
           dv.brand_model, dv.color, dv.size_label, dv.capacity_tons,
           dr.avg_stars AS rating_avg, dr.rating_count AS rating_count
    FROM users u
    LEFT JOIN driver_vehicles dv ON dv.user_id = u.id
    LEFT JOIN (SELECT ratee_id, AVG(stars) AS avg_stars, COUNT(*) AS rating_count FROM ratings GROUP BY ratee_id) dr
      ON dr.ratee_id = u.id
    WHERE u.role = 'driver' AND u.is_available = 1 AND u.lat IS NOT NULL AND u.lng IS NOT NULL
  `);

  const now = Date.now();
  const drivers = rows
    .map((row) => {
      const driver = toPublicDriver(row, originLat, originLng);
      const recencyHours = row.availability_updated_at
        ? (now - new Date(row.availability_updated_at).getTime()) / 3_600_000
        : 24;
      return {
        ...driver,
        _score: score({
          distanceKm: driver.distanceKm,
          ratingAvg: toNumberOrNull(row.rating_avg),
          recencyHours,
        }),
      };
    })
    .sort((a, b) => a.distanceKm - b.distanceKm)
    .slice(0, limit);

  const recommendedIds = new Set(
    [...drivers].sort((a, b) => b._score - a._score).slice(0, 3).map((d) => d.id)
  );

  return drivers.map(({ _score, ...driver }) => ({
    ...driver,
    recommended: recommendedIds.has(driver.id),
  }));
}

// Informational "market activity near me" for a shipper — every open
// listing regardless of who posted it, not filtered by vehicle
// requirements the way a driver's own nearby-loads view is.
async function listNearbyCargo(originLat, originLng, limit = 10) {
  const rows = await db.all(`SELECT * FROM cargo_listings WHERE status = 'open'`);
  return rows
    .map((row) => ({
      ...toPublicListing(row),
      distanceKm: haversineKm(originLat, originLng, row.pickup_lat, row.pickup_lng),
    }))
    .sort((a, b) => a.distanceKm - b.distanceKm)
    .slice(0, limit);
}

async function getUrgentCargo(originLat, originLng, hoursThreshold = 6, limit = 10) {
  const deadline = new Date(Date.now() + hoursThreshold * 60 * 60 * 1000).toISOString();
  const rows = await db.all(
    `SELECT * FROM cargo_listings
     WHERE status = 'open' AND pickup_deadline IS NOT NULL AND pickup_deadline <= ?
     ORDER BY pickup_deadline ASC
     LIMIT ?`,
    [deadline, limit]
  );
  return rows.map((row) => ({
    ...toPublicListing(row),
    distanceKm:
      originLat != null && originLng != null
        ? haversineKm(originLat, originLng, row.pickup_lat, row.pickup_lng)
        : null,
  }));
}

async function getTrendingRoutes(limit = 5) {
  const since = new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString();
  const rows = await db.all(
    `SELECT pickup_label, dropoff_label, COUNT(*) AS cargo_count,
            COUNT(DISTINCT driver_id) AS driver_count, AVG(price) AS avg_price
     FROM cargo_listings
     WHERE created_at >= ?
     GROUP BY pickup_label, dropoff_label
     ORDER BY cargo_count DESC
     LIMIT ?`,
    [since, limit]
  );
  return rows.map((row) => ({
    pickupLabel: row.pickup_label,
    dropoffLabel: row.dropoff_label,
    cargoCount: toNumberOrNull(row.cargo_count) ?? 0,
    driverCount: toNumberOrNull(row.driver_count) ?? 0,
    avgPrice: toNumberOrNull(row.avg_price),
  }));
}

// Buckets rows into per-day averages over `dayKeys` — same "do it in JS"
// approach as adminService.bucketByDay, since created_at's format differs
// between Postgres (TIMESTAMPTZ) and sqlite (TEXT datetime).
function avgPriceByDay(rows, dayKeys) {
  const sums = new Map(dayKeys.map((key) => [key, { total: 0, count: 0 }]));
  for (const row of rows) {
    const day = new Date(row.created_at).toISOString().slice(0, 10);
    const bucket = sums.get(day);
    if (!bucket) continue;
    bucket.total += row.price;
    bucket.count += 1;
  }
  return dayKeys.map((date) => {
    const bucket = sums.get(date);
    return { date, avgPrice: bucket.count > 0 ? bucket.total / bucket.count : null };
  });
}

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

// Falls back to the single busiest route (from getTrendingRoutes) when the
// caller doesn't ask about a specific one — the dashboard's price card
// needs *some* route to show by default.
async function getPriceAnalytics(pickupLabel, dropoffLabel) {
  if (!pickupLabel || !dropoffLabel) {
    const [topRoute] = await getTrendingRoutes(1);
    if (!topRoute) return null;
    return getPriceAnalytics(topRoute.pickupLabel, topRoute.dropoffLabel);
  }

  const statsRow = await db.get(
    `SELECT AVG(price) AS avg_price, MIN(price) AS min_price, MAX(price) AS max_price, COUNT(*) AS count
     FROM cargo_listings WHERE pickup_label = ? AND dropoff_label = ?`,
    [pickupLabel, dropoffLabel]
  );
  if (!toNumberOrNull(statsRow.count)) return null;

  const rangeEnd = new Date();
  const rangeStart = new Date(rangeEnd.getTime() - 6 * 24 * 60 * 60 * 1000);
  const dayKeys = dayKeysBetween(rangeStart, rangeEnd);
  const rows = await db.all(
    `SELECT price, created_at FROM cargo_listings
     WHERE pickup_label = ? AND dropoff_label = ? AND created_at >= ?
     ORDER BY created_at ASC`,
    [pickupLabel, dropoffLabel, rangeStart.toISOString()]
  );

  return {
    pickupLabel,
    dropoffLabel,
    avgPrice: toNumberOrNull(statsRow.avg_price),
    minPrice: toNumberOrNull(statsRow.min_price),
    maxPrice: toNumberOrNull(statsRow.max_price),
    weeklyTrend: avgPriceByDay(rows, dayKeys),
  };
}

module.exports = {
  listNearbyDrivers,
  listNearbyCargo,
  getUrgentCargo,
  getTrendingRoutes,
  getPriceAnalytics,
};
