const crypto = require('crypto');
const db = require('../db');

function hashCode(code) {
  return crypto.createHash('sha256').update(code).digest('hex');
}

function generateCode() {
  return crypto.randomInt(100000, 999999).toString();
}

// sqlite's `datetime('now')` (used for otp_codes.created_at's DEFAULT)
// produces a bare, space-separated, timezone-less UTC string
// ("YYYY-MM-DD HH:MM:SS") — without an explicit UTC marker, JS's Date
// constructor parses that as *local* time instead, silently corrupting
// any elapsed-time arithmetic whenever the process isn't running in UTC.
// Postgres returns a proper Date object or an ISO-8601 string (has 'T')
// for its TIMESTAMPTZ column, which parses correctly either way.
function parseDbTimestamp(value) {
  if (value instanceof Date) return value;
  if (typeof value === 'string' && value.includes(' ') && !value.includes('T')) {
    return new Date(`${value.replace(' ', 'T')}Z`);
  }
  return new Date(value);
}

async function createOtp(email) {
  const code = generateCode();
  const ttlMinutes = Number(process.env.OTP_TTL_MINUTES || 5);
  const expiresAt = new Date(Date.now() + ttlMinutes * 60 * 1000).toISOString();

  await db.run(
    'INSERT INTO otp_codes (email, code_hash, expires_at) VALUES (?, ?, ?)',
    [email, hashCode(code), expiresAt]
  );

  return code;
}

// Kept separate from createOtp (rather than folding the check into it)
// so createOtp's contract — "always creates a code, returns it" — stays
// simple for callers/tests that don't care about resend pacing, while
// routes that expose a user-facing "resend" action (register,
// resend-verification, forgot-password) can check this first.
const RESEND_COOLDOWN_SECONDS = 60;

async function secondsUntilResendAllowed(email) {
  // Only an *unconsumed* code counts toward the cooldown — once the
  // previous code was actually used (email verified, password reset),
  // there's nothing left to spam-protect against, so a fresh request
  // right after shouldn't be blocked by a code that's no longer live.
  const record = await db.get(
    'SELECT created_at FROM otp_codes WHERE email = ? AND consumed = 0 ORDER BY id DESC LIMIT 1',
    [email]
  );
  if (!record) return 0;
  const elapsedSeconds = (Date.now() - parseDbTimestamp(record.created_at).getTime()) / 1000;
  const remaining = RESEND_COOLDOWN_SECONDS - elapsedSeconds;
  return remaining > 0 ? Math.ceil(remaining) : 0;
}

const MAX_ATTEMPTS = 5;

async function verifyOtp(email, code) {
  const record = await db.get(
    `SELECT * FROM otp_codes
     WHERE email = ? AND consumed = 0
     ORDER BY id DESC LIMIT 1`,
    [email]
  );

  if (!record) {
    return { ok: false, reason: 'not_found' };
  }
  if (record.attempts >= MAX_ATTEMPTS) {
    return { ok: false, reason: 'too_many_attempts' };
  }
  if (new Date(record.expires_at).getTime() < Date.now()) {
    return { ok: false, reason: 'expired' };
  }

  await db.run('UPDATE otp_codes SET attempts = attempts + 1 WHERE id = ?', [record.id]);

  if (record.code_hash !== hashCode(code)) {
    return { ok: false, reason: 'invalid' };
  }

  await db.run('UPDATE otp_codes SET consumed = 1 WHERE id = ?', [record.id]);
  return { ok: true };
}

module.exports = { createOtp, verifyOtp, secondsUntilResendAllowed };
