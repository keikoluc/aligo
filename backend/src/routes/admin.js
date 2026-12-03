const express = require('express');
const crypto = require('crypto');
const jwt = require('jsonwebtoken');
const rateLimit = require('express-rate-limit');

const { requireAdmin } = require('../middleware/adminAuth');
const adminService = require('../services/adminService');
const { t } = require('../i18n');

const router = express.Router();

// The admin password is the only thing guarding the whole dashboard —
// cap guesses per IP.
const adminLoginLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 10,
  standardHeaders: true,
  legacyHeaders: false,
  message: { error: 'Too many login attempts. Please try again later.' },
});

function passwordMatches(candidate, expected) {
  const a = crypto.createHash('sha256').update(candidate).digest();
  const b = crypto.createHash('sha256').update(expected).digest();
  return crypto.timingSafeEqual(a, b);
}

router.post('/login', adminLoginLimiter, (req, res) => {
  if (!process.env.ADMIN_PASSWORD) {
    return res
      .status(503)
      .json({ error: t('Admin login is not configured.', req.locale) });
  }

  const { password } = req.body || {};
  if (typeof password !== 'string' || !passwordMatches(password, process.env.ADMIN_PASSWORD)) {
    return res.status(401).json({ error: t('Incorrect password.', req.locale) });
  }

  const token = jwt.sign({ role: 'admin' }, process.env.JWT_SECRET, {
    expiresIn: '12h',
  });
  return res.json({ token });
});

router.get('/stats', requireAdmin, async (req, res) => {
  return res.json(await adminService.getStats());
});

router.get('/analytics', requireAdmin, async (req, res) => {
  const { from, to } = req.query;
  const days = Number(req.query.days) || 30;
  return res.json(await adminService.getAnalytics({ days, from, to }));
});

router.get('/users', requireAdmin, async (req, res) => {
  const users = await adminService.listUsers(req.query.search);
  return res.json({ users });
});

router.post('/users/:id/block', requireAdmin, async (req, res) => {
  const userId = Number(req.params.id);
  if (!Number.isInteger(userId)) {
    return res.status(400).json({ error: t('Invalid user id.', req.locale) });
  }

  const result = await adminService.setUserBlocked(userId, true);
  if (!result.ok) {
    return res.status(404).json({ error: t('User not found.', req.locale) });
  }
  return res.json({ ok: true });
});

router.post('/users/:id/unblock', requireAdmin, async (req, res) => {
  const userId = Number(req.params.id);
  if (!Number.isInteger(userId)) {
    return res.status(400).json({ error: t('Invalid user id.', req.locale) });
  }

  const result = await adminService.setUserBlocked(userId, false);
  if (!result.ok) {
    return res.status(404).json({ error: t('User not found.', req.locale) });
  }
  return res.json({ ok: true });
});

router.get('/listings', requireAdmin, async (req, res) => {
  const listings = await adminService.listListings(req.query.status);
  return res.json({ listings });
});

router.post('/listings/:id/cancel', requireAdmin, async (req, res) => {
  const listingId = Number(req.params.id);
  if (!Number.isInteger(listingId)) {
    return res.status(400).json({ error: t('Invalid listing id.', req.locale) });
  }

  const result = await adminService.forceCancelListing(listingId);
  if (!result.ok) {
    return res.status(404).json({
      error: t('Listing not found or already completed.', req.locale),
    });
  }
  return res.json({ ok: true });
});

module.exports = router;
