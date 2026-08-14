const db = require('../db');
const userService = require('./userService');
const onboardingService = require('./onboardingService');

const VALID_ROLES = ['driver', 'shipper'];
const VEHICLE_FIELDS = ['brandModel', 'color', 'plateNumber', 'sizeLabel'];

function validate({ role, fullName, phone, address, age, vehicle }) {
  if (!VALID_ROLES.includes(role)) {
    return 'Role must be "driver" or "shipper".';
  }
  if (typeof fullName !== 'string' || !fullName.trim()) {
    return 'Full name is required.';
  }
  if (userService.normalizePhone(phone) == null) {
    return 'A valid phone number is required.';
  }
  if (typeof address !== 'string' || !address.trim()) {
    return 'Address is required.';
  }
  if (!Number.isInteger(age) || age < 16 || age > 100) {
    return 'A valid age is required.';
  }
  if (role === 'driver') {
    if (!vehicle || typeof vehicle !== 'object') {
      return 'Vehicle information is required for drivers.';
    }
    for (const field of VEHICLE_FIELDS) {
      if (typeof vehicle[field] !== 'string' || !vehicle[field].trim()) {
        return `Vehicle ${field} is required.`;
      }
    }
    // The one field nearby-loads matching actually checks against a
    // listing's weight (see cargoListingService's driverMeetsRequirements)
    // — required going forward so newly onboarded drivers can't slip
    // through with an unmatchable vehicle. Existing drivers who registered
    // before this field existed keep a null capacity, which matching
    // treats as "unknown" rather than blocking them outright.
    if (
      typeof vehicle.capacityTons !== 'number' ||
      !Number.isFinite(vehicle.capacityTons) ||
      vehicle.capacityTons <= 0 ||
      vehicle.capacityTons > 200
    ) {
      return 'Vehicle load capacity (in tons) is required.';
    }
  }
  return null;
}

async function saveVehicle(userId, vehicle) {
  const amenities = vehicle.amenities || {};
  const capacityTons =
    typeof vehicle.capacityTons === 'number' && Number.isFinite(vehicle.capacityTons)
      ? vehicle.capacityTons
      : null;
  const params = [
    vehicle.brandModel,
    vehicle.color,
    vehicle.plateNumber,
    vehicle.sizeLabel,
    amenities.refrigerated ? 1 : 0,
    amenities.sideRearTent ? 1 : 0,
    amenities.lift ? 1 : 0,
    amenities.tieDownStraps ? 1 : 0,
    capacityTons,
  ];

  const updateResult = await db.run(
    `UPDATE driver_vehicles
     SET brand_model = ?, color = ?, plate_number = ?, size_label = ?,
         has_refrigeration = ?, has_side_rear_tent = ?, has_lift = ?, has_tie_down_straps = ?,
         capacity_tons = ?
     WHERE user_id = ?`,
    [...params, userId]
  );

  if (updateResult.changes === 0) {
    await db.run(
      `INSERT INTO driver_vehicles
         (user_id, brand_model, color, plate_number, size_label,
          has_refrigeration, has_side_rear_tent, has_lift, has_tie_down_straps, capacity_tons)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [userId, ...params]
    );
  }
}

async function saveProfile(userId, payload) {
  const error = validate(payload);
  if (error) {
    return { ok: false, error };
  }

  const { role, fullName, phone, address, age, vehicle, lat, lng } = payload;
  const normalizedPhone = userService.normalizePhone(phone);

  // Someone else already has this phone — the UNIQUE index (see
  // db/postgres.js, db/sqlite.js) would reject the write anyway; check
  // first so this comes back as a normal validation error instead of an
  // unhandled constraint-violation exception.
  const existingOwner = await userService.findByPhone(normalizedPhone);
  if (existingOwner && existingOwner.id !== userId) {
    return { ok: false, error: 'This phone number is already registered to another account.' };
  }

  await db.run(
    'UPDATE users SET role = ?, full_name = ?, phone = ?, address = ?, age = ?, lat = ?, lng = ? WHERE id = ?',
    [
      role,
      fullName.trim(),
      normalizedPhone,
      address.trim(),
      age,
      typeof lat === 'number' ? lat : null,
      typeof lng === 'number' ? lng : null,
      userId,
    ]
  );

  if (role === 'driver') {
    await saveVehicle(userId, vehicle);
  }

  const user = await userService.findById(userId);
  return { ok: true, user };
}

async function savePushToken(userId, fcmToken) {
  if (typeof fcmToken !== 'string' || !fcmToken.trim()) {
    return { ok: false, error: 'A valid FCM token is required.' };
  }
  await db.run('UPDATE users SET fcm_token = ? WHERE id = ?', [
    fcmToken.trim(),
    userId,
  ]);
  return { ok: true };
}

// Toggles a driver's "ready for work" presence — only drivers going online
// declare where they're headed, since only that combination (available +
// destination) is meaningful for a shipper browsing nearby drivers.
async function setAvailability(userId, { isAvailable, lat, lng, dropoff, departsAt }) {
  const user = await userService.findById(userId);
  if (!user || user.role !== 'driver') {
    return { ok: false, error: 'Only drivers can toggle availability.' };
  }
  if (typeof isAvailable !== 'boolean') {
    return { ok: false, error: 'isAvailable must be a boolean.' };
  }
  if (
    isAvailable &&
    (typeof lat !== 'number' || typeof lng !== 'number')
  ) {
    return { ok: false, error: 'Current location is required to go online.' };
  }
  // Going online is an operational action, same as accepting a load — an
  // onboarding-incomplete driver (no vehicle on file, say) shouldn't be
  // able to present themselves to shippers as available. Going offline is
  // always allowed regardless.
  if (isAvailable) {
    const status = await onboardingService.getOnboardingStatus(user);
    if (status.onboardingStatus !== 'completed') {
      return { ok: false, error: 'Complete your profile before going online.', reason: 'profile_incomplete', onboardingStatus: status.onboardingStatus };
    }
  }
  const hasDropoff = isAvailable && dropoff && typeof dropoff.label === 'string' && dropoff.label.trim();

  await db.run(
    `UPDATE users
     SET is_available = ?, lat = ?, lng = ?,
         available_dropoff_label = ?, available_dropoff_lat = ?, available_dropoff_lng = ?,
         available_departs_at = ?, availability_updated_at = ?
     WHERE id = ?`,
    [
      isAvailable ? 1 : 0,
      isAvailable ? lat : user.lat,
      isAvailable ? lng : user.lng,
      hasDropoff ? dropoff.label.trim() : null,
      hasDropoff ? dropoff.lat : null,
      hasDropoff ? dropoff.lng : null,
      isAvailable && departsAt ? String(departsAt) : null,
      new Date().toISOString(),
      userId,
    ]
  );

  const updated = await userService.findById(userId);
  return { ok: true, user: updated };
}

module.exports = { saveProfile, savePushToken, setAvailability };
