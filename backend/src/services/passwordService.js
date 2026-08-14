const bcrypt = require('bcrypt');

// Cost factor 12 — bcrypt's own recommended floor for new code as of
// this writing; each +1 roughly doubles hashing time, so this is a
// deliberate security/latency tradeoff, not an arbitrary number.
const SALT_ROUNDS = 12;
const MIN_PASSWORD_LENGTH = 8;

function validatePassword(password) {
  if (typeof password !== 'string' || password.length < MIN_PASSWORD_LENGTH) {
    return `Password must be at least ${MIN_PASSWORD_LENGTH} characters.`;
  }
  return null;
}

async function hashPassword(password) {
  return bcrypt.hash(password, SALT_ROUNDS);
}

// Never throws on a bad/missing hash — a passwordless account (Google
// sign-up, or one that predates this feature) has passwordHash === null,
// and callers should treat that as "doesn't match" rather than crashing.
async function verifyPassword(password, passwordHash) {
  if (!passwordHash || typeof password !== 'string') return false;
  return bcrypt.compare(password, passwordHash);
}

module.exports = { validatePassword, hashPassword, verifyPassword, MIN_PASSWORD_LENGTH };
