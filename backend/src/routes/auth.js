const express = require('express');
const { rateLimit, ipKeyGenerator } = require('express-rate-limit');

const { createOtp, verifyOtp } = require('../services/otpService');
const { sendOtpEmail } = require('../services/mailer');
const { verifyGoogleIdToken } = require('../services/googleAuth');
const {
  issueToken,
  issueRegistrationToken,
  verifyRegistrationToken,
} = require('../services/tokenService');
const userService = require('../services/userService');
const onboardingService = require('../services/onboardingService');
const { t, localeFromRequest } = require('../i18n');

const router = express.Router();

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const VALID_ROLES = ['driver', 'shipper'];

// Email addresses are case-insensitive in practice — without this,
// "a@b.com" and "A@b.com" pass the UNIQUE constraint on users.email as
// two different rows, silently creating a duplicate account for the
// same person depending on which case they happened to type.
function normalizeEmail(email) {
  return typeof email === 'string' ? email.trim().toLowerCase() : email;
}

const otpSendLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 5,
  message: (req) => ({
    error: t('Too many code requests. Please try again later.', localeFromRequest(req)),
  }),
  keyGenerator: (req) => normalizeEmail(req.body?.email) || ipKeyGenerator(req.ip),
});

const otpVerifyLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 15,
  message: (req) => ({
    error: t('Too many attempts. Please try again later.', localeFromRequest(req)),
  }),
  keyGenerator: (req) => normalizeEmail(req.body?.email) || ipKeyGenerator(req.ip),
});

router.post('/otp/send', otpSendLimiter, async (req, res) => {
  const email = normalizeEmail(req.body?.email);

  if (typeof email !== 'string' || !EMAIL_REGEX.test(email)) {
    return res
      .status(400)
      .json({ error: t('A valid email address is required.', req.locale) });
  }

  try {
    const code = await createOtp(email);
    await sendOtpEmail(email, code);
    return res.json({ message: 'Verification code sent.' });
  } catch (err) {
    console.error('Failed to send OTP email:', err.message);
    return res
      .status(502)
      .json({ error: t('Could not send verification email.', req.locale) });
  }
});

router.post('/otp/verify', otpVerifyLimiter, async (req, res) => {
  const email = normalizeEmail(req.body?.email);
  const { code } = req.body || {};

  if (typeof email !== 'string' || !EMAIL_REGEX.test(email)) {
    return res
      .status(400)
      .json({ error: t('A valid email address is required.', req.locale) });
  }
  if (typeof code !== 'string' || !/^\d{6}$/.test(code)) {
    return res
      .status(400)
      .json({ error: t('A valid 6-digit code is required.', req.locale) });
  }

  const result = await verifyOtp(email, code);
  if (!result.ok) {
    const messages = {
      not_found: 'No active code for this email. Request a new one.',
      expired: 'This code has expired. Request a new one.',
      invalid: 'Incorrect code.',
      too_many_attempts: 'Too many incorrect attempts. Request a new code.',
    };
    return res.status(400).json({
      error: t(messages[result.reason] || 'Verification failed.', req.locale),
    });
  }

  // The code is proven — but only an existing account can log in here.
  // A brand-new email never gets a user row from this endpoint; it gets
  // a short-lived registrationToken so the client can render the
  // registration step instead, without ever asking a returning user
  // for their name.
  const existingUser = await userService.findByEmail(email);
  if (!existingUser) {
    return res.json({
      needsRegistration: true,
      registrationToken: issueRegistrationToken(email),
    });
  }

  await userService.markVerified(email);
  const user = await userService.findByEmail(email);
  const token = issueToken(user);
  return res.json({
    needsRegistration: false,
    token,
    user: await onboardingService.toPublicUserWithOnboarding(user),
  });
});

router.post('/register', otpVerifyLimiter, async (req, res) => {
  const { registrationToken, fullName, role } = req.body || {};

  let email;
  try {
    email = normalizeEmail(verifyRegistrationToken(registrationToken));
  } catch {
    return res.status(400).json({
      error: t('This session has expired. Please verify your email again.', req.locale),
    });
  }

  const trimmedFullName = typeof fullName === 'string' ? fullName.trim() : '';
  if (trimmedFullName.length < 2) {
    return res
      .status(400)
      .json({ error: t('Full name is required.', req.locale) });
  }
  if (!VALID_ROLES.includes(role)) {
    return res.status(400).json({ error: t('Please select a role.', req.locale) });
  }

  // The email may have gained an account through another flow (e.g. a
  // second tab, or the Flutter app) between OTP verification and this
  // submit — treat that as a login rather than failing the request.
  let user = await userService.findByEmail(email);
  if (!user) {
    user = await userService.createUser({
      email,
      fullName: trimmedFullName,
      authProvider: 'email',
      isVerified: true,
      role,
    });
  }

  const token = issueToken(user);
  return res.json({ token, user: await onboardingService.toPublicUserWithOnboarding(user) });
});

router.post('/google', async (req, res) => {
  const { idToken } = req.body || {};

  if (typeof idToken !== 'string' || idToken.length === 0) {
    return res.status(400).json({ error: t('idToken is required.', req.locale) });
  }

  try {
    const profile = await verifyGoogleIdToken(idToken);

    if (!profile.emailVerified) {
      return res
        .status(401)
        .json({ error: t('Google email is not verified.', req.locale) });
    }

    const email = normalizeEmail(profile.email);
    let user = await userService.findByEmail(email);
    if (!user) {
      user = await userService.createUser({
        email,
        fullName: profile.fullName,
        avatarUrl: profile.avatarUrl,
        authProvider: 'google',
        isVerified: profile.emailVerified,
      });
    }

    const token = issueToken(user);
    return res.json({ token, user: await onboardingService.toPublicUserWithOnboarding(user) });
  } catch (err) {
    console.error('Google token verification failed:', err.message);
    return res
      .status(401)
      .json({ error: t('Invalid Google credential.', req.locale) });
  }
});

module.exports = router;
