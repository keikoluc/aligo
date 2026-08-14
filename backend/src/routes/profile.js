const express = require('express');

const { requireAuth } = require('../middleware/auth');
const profileService = require('../services/profileService');
const userService = require('../services/userService');
const telegramLinkService = require('../services/telegramLinkService');
const telegramClient = require('../services/telegramClient');
const driverPreferencesService = require('../services/driverPreferencesService');
const onboardingService = require('../services/onboardingService');
const passwordService = require('../services/passwordService');
const { t } = require('../i18n');

const router = express.Router();

// Lets the app resume a session on launch (it only persists a token, not
// the profile) instead of always dropping back to the login screen — and,
// since this is also the very first thing the app calls on every launch,
// it's the single place onboardingStatus needs to be right for startup
// routing to work at all.
router.get('/', requireAuth, async (req, res) => {
  const user = await userService.findById(req.userId);
  if (!user) {
    return res.status(404).json({ error: t('User not found.', req.locale) });
  }
  return res.json({ user: await onboardingService.toPublicUserWithOnboarding(user) });
});

router.put('/', requireAuth, async (req, res) => {
  const { role, fullName, phone, address, age, vehicle, lat, lng } =
    req.body || {};

  const result = await profileService.saveProfile(req.userId, {
    role,
    fullName,
    phone,
    address,
    age,
    vehicle,
    lat,
    lng,
  });

  if (!result.ok) {
    return res.status(400).json({ error: t(result.error, req.locale) });
  }

  return res.json({ user: await onboardingService.toPublicUserWithOnboarding(result.user) });
});

// Setting a password for the first time (Google-only or legacy accounts
// — see onboardingService's hasPassword flag) doesn't need the current
// one, since holding a valid session token already proves identity;
// *changing* an existing password does, as a standard extra check.
router.put('/password', requireAuth, async (req, res) => {
  const { currentPassword, newPassword, newPasswordConfirm } = req.body || {};
  const user = await userService.findById(req.userId);

  if (user.password_hash) {
    const currentOk = await passwordService.verifyPassword(currentPassword, user.password_hash);
    if (!currentOk) {
      return res.status(401).json({ error: t('Incorrect current password.', req.locale) });
    }
  }

  const passwordError = passwordService.validatePassword(newPassword);
  if (passwordError) {
    return res.status(400).json({ error: t(passwordError, req.locale) });
  }
  if (newPassword !== newPasswordConfirm) {
    return res.status(400).json({ error: t('Passwords do not match.', req.locale) });
  }

  const passwordHash = await passwordService.hashPassword(newPassword);
  await userService.setPasswordHash(user.id, passwordHash);
  return res.json({ user: await onboardingService.toPublicUserWithOnboarding(await userService.findById(user.id)) });
});

router.put('/push-token', requireAuth, async (req, res) => {
  const { fcmToken } = req.body || {};
  const result = await profileService.savePushToken(req.userId, fcmToken);
  if (!result.ok) {
    return res.status(400).json({ error: t(result.error, req.locale) });
  }
  return res.json({ ok: true });
});

router.put('/availability', requireAuth, async (req, res) => {
  const { isAvailable, lat, lng, dropoff, departsAt } = req.body || {};
  const result = await profileService.setAvailability(req.userId, {
    isAvailable,
    lat,
    lng,
    dropoff,
    departsAt,
  });
  if (!result.ok) {
    if (result.reason === 'profile_incomplete') {
      return res.status(403).json({
        error: t(result.error, req.locale),
        code: 'PROFILE_INCOMPLETE',
        onboardingStatus: result.onboardingStatus,
      });
    }
    return res.status(400).json({ error: t(result.error, req.locale) });
  }
  return res.json({ user: userService.toPublicUser(result.user) });
});

// Dispatch-behavior preferences ("what work will ALIGO bring me") — kept
// separate from the vehicle-capability fields on PUT / (saveVehicle),
// since it's driven from its own settings screen, not onboarding.
router.get('/preferences', requireAuth, async (req, res) => {
  const preferences = await driverPreferencesService.getPreferences(req.userId);
  return res.json({ preferences });
});

router.put('/preferences', requireAuth, async (req, res) => {
  const {
    autoOffersEnabled,
    minPrice,
    maxDistanceKm,
    preferredRegions,
    preferredCargoTypes,
    workingHoursStart,
    workingHoursEnd,
  } = req.body || {};
  const result = await driverPreferencesService.savePreferences(req.userId, {
    autoOffersEnabled,
    minPrice,
    maxDistanceKm,
    preferredRegions,
    preferredCargoTypes,
    workingHoursStart,
    workingHoursEnd,
  });
  if (!result.ok) {
    return res.status(400).json({ error: t(result.error, req.locale) });
  }
  return res.json({ preferences: result.preferences });
});

router.get('/telegram/status', requireAuth, async (req, res) => {
  const user = await userService.findById(req.userId);
  return res.json({ linked: !!user.telegram_chat_id });
});

router.post('/telegram/link-code', requireAuth, async (req, res) => {
  const { code, ttlMinutes } = await telegramLinkService.createLinkCode(req.userId);
  const botUsername = await telegramClient.getBotUsername();
  return res.json({
    code,
    ttlMinutes,
    botUsername,
    deepLink: botUsername ? `https://t.me/${botUsername}?start=link_${code}` : null,
  });
});

router.post('/telegram/unlink', requireAuth, async (req, res) => {
  await telegramLinkService.unlink(req.userId);
  return res.json({ ok: true });
});

module.exports = router;
