const express = require('express');

const { requireAuth } = require('../middleware/auth');
const supportChatService = require('../services/supportChatService');
const notificationService = require('../services/notificationService');
const { t } = require('../i18n');

const router = express.Router();

router.get('/history', requireAuth, async (req, res) => {
  const messages = await supportChatService.history(req.userId);
  return res.json({ messages });
});

router.post('/read', requireAuth, async (req, res) => {
  await notificationService.markRead(req.userId, 'support');
  return res.json({ ok: true });
});

router.post('/message', requireAuth, async (req, res) => {
  const { message } = req.body || {};
  if (typeof message !== 'string' || !message.trim()) {
    return res.status(400).json({ error: t('A message is required.', req.locale) });
  }

  const reply = await supportChatService.reply(req.userId, message.trim());
  return res.json({ reply });
});

module.exports = router;
