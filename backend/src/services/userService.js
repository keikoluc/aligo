const db = require('../db');

// ALIGO's current market is Uzbekistan-only, so a local 9-digit number
// implicitly gets the +998 country code; anything already carrying it is
// normalized to one canonical "+998XXXXXXXXX" form — without this,
// "+998901234567" and "998901234567" (or one with spaces/dashes) would
// silently become two different accounts against a UNIQUE index on the
// raw string. Returns null for anything unrecognizable, which callers
// treat as a validation failure.
const UZ_COUNTRY_CODE = '998';
const UZ_PHONE_REGEX = /^\+998\d{9}$/;

function normalizePhone(raw) {
  if (typeof raw !== 'string') return null;
  const digits = raw.replace(/\D/g, '');
  let candidate;
  if (digits.length === 9) {
    candidate = `+${UZ_COUNTRY_CODE}${digits}`;
  } else if (digits.length === 12 && digits.startsWith(UZ_COUNTRY_CODE)) {
    candidate = `+${digits}`;
  } else {
    return null;
  }
  return UZ_PHONE_REGEX.test(candidate) ? candidate : null;
}

async function findByEmail(email) {
  return db.get('SELECT * FROM users WHERE email = ?', [email]);
}

async function findByPhone(phone) {
  return db.get('SELECT * FROM users WHERE phone = ?', [phone]);
}

async function createUser({
  email,
  fullName,
  avatarUrl,
  authProvider,
  isVerified,
  role,
  phone = null,
  passwordHash = null,
}) {
  const info = await db.run(
    `INSERT INTO users (email, full_name, avatar_url, auth_provider, is_verified, role, phone, password_hash)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
    [
      email,
      fullName || null,
      avatarUrl || null,
      authProvider,
      isVerified ? 1 : 0,
      role || null,
      phone,
      passwordHash,
    ]
  );

  return findById(info.lastInsertRowid);
}

async function findById(id) {
  return db.get('SELECT * FROM users WHERE id = ?', [id]);
}

async function markVerified(email) {
  await db.run('UPDATE users SET is_verified = 1 WHERE email = ?', [email]);
}

async function setPasswordHash(userId, passwordHash) {
  await db.run('UPDATE users SET password_hash = ? WHERE id = ?', [passwordHash, userId]);
}

async function setBlocked(userId, isBlocked) {
  const result = await db.run('UPDATE users SET is_blocked = ? WHERE id = ?', [
    isBlocked ? 1 : 0,
    userId,
  ]);
  return { ok: result.changes > 0 };
}

function toPublicUser(user) {
  return {
    id: user.id,
    email: user.email,
    fullName: user.full_name,
    avatarUrl: user.avatar_url,
    authProvider: user.auth_provider,
    isVerified: !!user.is_verified,
    isBlocked: !!user.is_blocked,
    role: user.role,
    phoneNumber: user.phone,
    address: user.address,
    age: user.age,
    lat: user.lat,
    lng: user.lng,
    telegramLanguage: user.telegram_language,
    isAvailable: !!user.is_available,
    // Lets the app show "set a password" vs "change your password" —
    // never the hash itself, obviously.
    hasPassword: !!user.password_hash,
    availableDropoff:
      user.available_dropoff_label != null
        ? {
            label: user.available_dropoff_label,
            lat: user.available_dropoff_lat,
            lng: user.available_dropoff_lng,
          }
        : null,
    availableDepartsAt: user.available_departs_at,
  };
}

module.exports = {
  normalizePhone,
  findByEmail,
  findByPhone,
  createUser,
  findById,
  markVerified,
  setPasswordHash,
  setBlocked,
  toPublicUser,
};
