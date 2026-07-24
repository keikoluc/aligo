const { verifyToken } = require('../services/tokenService');
const userService = require('../services/userService');
const { t } = require('../i18n');

async function requireAuth(req, res, next) {
  const header = req.headers.authorization || '';
  const [scheme, token] = header.split(' ');

  if (scheme !== 'Bearer' || !token) {
    return res.status(401).json({ error: 'Authentication required.' });
  }

  let userId;
  try {
    userId = verifyToken(token).sub;
  } catch {
    return res.status(401).json({ error: 'Invalid or expired session.' });
  }

  // A blocked/deleted account's existing token is otherwise still
  // cryptographically valid for its full lifetime — check against the
  // current DB row so a moderation action takes effect immediately
  // instead of waiting for the token to expire.
  const user = await userService.findById(userId);
  if (!user) {
    return res.status(401).json({ error: 'Invalid or expired session.' });
  }
  if (user.is_blocked) {
    return res
      .status(403)
      .json({ error: t('Your account has been blocked.', req.locale) });
  }

  req.userId = userId;
  req.user = user;
  next();
}

module.exports = { requireAuth };
