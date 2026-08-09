const db = require('../db');
const userService = require('./userService');

// Dispatch-behavior preferences a driver sets separately from their vehicle
// capability data (driver_vehicles) — what they *want* (min price, how far
// they'll go, which routes/regions/cargo types they favor, working hours,
// whether ALIGO may send them automatic offers at all), not what their
// truck *is*. Consumed by matchScoreService/dispatchService when ranking
// candidates for auto-dispatch.

function parseJsonArray(text) {
  if (!text) return [];
  try {
    const parsed = JSON.parse(text);
    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return [];
  }
}

function toPublic(row) {
  if (!row) {
    // No row yet (driver never opened the preferences screen) — the same
    // defaults the DB column defaults encode, so callers never have to
    // special-case "row doesn't exist yet".
    return {
      autoOffersEnabled: true,
      minPrice: null,
      maxDistanceKm: null,
      preferredRegions: [],
      preferredCargoTypes: [],
      workingHoursStart: null,
      workingHoursEnd: null,
    };
  }
  return {
    autoOffersEnabled: !!row.auto_offers_enabled,
    minPrice: row.min_price ?? null,
    maxDistanceKm: row.max_distance_km ?? null,
    preferredRegions: parseJsonArray(row.preferred_regions),
    preferredCargoTypes: parseJsonArray(row.preferred_cargo_types),
    workingHoursStart: row.working_hours_start ?? null,
    workingHoursEnd: row.working_hours_end ?? null,
  };
}

async function findRawByUserId(userId) {
  return db.get('SELECT * FROM driver_preferences WHERE user_id = ?', [userId]);
}

async function getPreferences(userId) {
  const row = await findRawByUserId(userId);
  return toPublic(row);
}

function validate({ minPrice, maxDistanceKm, workingHoursStart, workingHoursEnd }) {
  if (minPrice != null && (typeof minPrice !== 'number' || !Number.isFinite(minPrice) || minPrice < 0)) {
    return 'Minimum price must be a non-negative number.';
  }
  if (
    maxDistanceKm != null &&
    (typeof maxDistanceKm !== 'number' || !Number.isFinite(maxDistanceKm) || maxDistanceKm <= 0)
  ) {
    return 'Maximum distance must be a positive number of kilometers.';
  }
  const timePattern = /^([01]\d|2[0-3]):[0-5]\d$/;
  if (workingHoursStart != null && !timePattern.test(workingHoursStart)) {
    return 'Working hours start must be in HH:MM format.';
  }
  if (workingHoursEnd != null && !timePattern.test(workingHoursEnd)) {
    return 'Working hours end must be in HH:MM format.';
  }
  return null;
}

async function savePreferences(userId, payload) {
  const user = await userService.findById(userId);
  if (!user || user.role !== 'driver') {
    return { ok: false, error: 'Only drivers can set dispatch preferences.' };
  }
  const error = validate(payload);
  if (error) {
    return { ok: false, error };
  }

  const {
    autoOffersEnabled = true,
    minPrice = null,
    maxDistanceKm = null,
    preferredRegions = [],
    preferredCargoTypes = [],
    workingHoursStart = null,
    workingHoursEnd = null,
  } = payload;

  const params = [
    autoOffersEnabled ? 1 : 0,
    minPrice,
    maxDistanceKm,
    JSON.stringify(Array.isArray(preferredRegions) ? preferredRegions : []),
    JSON.stringify(Array.isArray(preferredCargoTypes) ? preferredCargoTypes : []),
    workingHoursStart,
    workingHoursEnd,
    new Date().toISOString(),
  ];

  const updateResult = await db.run(
    `UPDATE driver_preferences
     SET auto_offers_enabled = ?, min_price = ?, max_distance_km = ?,
         preferred_regions = ?, preferred_cargo_types = ?,
         working_hours_start = ?, working_hours_end = ?, updated_at = ?
     WHERE user_id = ?`,
    [...params, userId]
  );

  if (updateResult.changes === 0) {
    await db.run(
      `INSERT INTO driver_preferences
         (user_id, auto_offers_enabled, min_price, max_distance_km,
          preferred_regions, preferred_cargo_types, working_hours_start, working_hours_end, updated_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [userId, ...params]
    );
  }

  return { ok: true, preferences: await getPreferences(userId) };
}

module.exports = { getPreferences, savePreferences, findRawByUserId, parseJsonArray };
