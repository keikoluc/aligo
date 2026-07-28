const jwt = require('jsonwebtoken');

function issueToken(user) {
  return jwt.sign(
    { sub: user.id, email: user.email },
    process.env.JWT_SECRET,
    { expiresIn: process.env.JWT_EXPIRES_IN || '30d' }
  );
}

function verifyToken(token) {
  return jwt.verify(token, process.env.JWT_SECRET);
}

// Proof that an email just passed OTP verification but has no account
// yet — lets /auth/register create the account without re-sending or
// re-checking the one-time code, which is already consumed by then.
function issueRegistrationToken(email) {
  return jwt.sign({ purpose: 'register', email }, process.env.JWT_SECRET, {
    expiresIn: '10m',
  });
}

function verifyRegistrationToken(token) {
  const payload = jwt.verify(token, process.env.JWT_SECRET);
  if (payload.purpose !== 'register' || typeof payload.email !== 'string') {
    throw new Error('Not a registration token.');
  }
  return payload.email;
}

module.exports = {
  issueToken,
  verifyToken,
  issueRegistrationToken,
  verifyRegistrationToken,
};
