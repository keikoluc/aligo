const express = require('express');

const { requireAuth } = require('../middleware/auth');
const notificationService = require('../services/notificationService');

const router = express.Router();

router.get('/', requireAuth, async (req, res) => {
  const [notifications, badges] = await Promise.all([
    notificationService.listRecent(req.userId),
    notificationService.unreadCounts(req.userId),
  ]);
  return res.json({ notifications, badges });
});

router.post('/read', requireAuth, async (req, res) => {
  await notificationService.markRead(req.userId, 'notifications');
  return res.json({ ok: true });
});

module.exports = router;
