const express = require('express');
const { rateLimit, ipKeyGenerator } = require('express-rate-limit');

const db = require('../db');
const { createOtp, verifyOtp, secondsUntilResendAllowed } = require('../services/otpService');
const { sendOtpEmail } = require('../services/mailer');
const { verifyGoogleIdToken } = require('../services/googleAuth');
const { issueToken } = require('../services/tokenService');
const userService = require('../services/userService');
const passwordService = require('../services/passwordService');
const onboardingService = require('../services/onboardingService');
const { t, localeFromRequest } = require('../i18n');

const router = express.Router();

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const VALID_ROLES = ['driver', 'shipper'];

// Daily login is phone+password now (see routes/auth.js's login/register
// below) — email OTP is only ever used for registration verification and
// password recovery, never as a normal sign-in path. See onboardingService.js
// for what happens after a token is issued (role/profile/vehicle routing).

// Email addresses are case-insensitive in practice — without this,
// "a@b.com" and "A@b.com" pass the UNIQUE constraint on users.email as
// two different rows, silently creating a duplicate account for the
// same person depending on which case they happened to type.
function normalizeEmail(email) {
  return typeof email === 'string' ? email.trim().toLowerCase() : email;
}

async function respondWithSession(res, user) {
  const token = issueToken(user);
  return res.json({ token, user: await onboardingService.toPublicUserWithOnboarding(user) });
}

// Keys rate limiting by whatever identifier the request is actually
// about (email or phone) rather than raw IP alone — a shared office/NAT
// IP shouldn't lock out every other tenant's account, but a single
// phone/email getting hammered still should be limited regardless of
// which IP it's coming from.
function identifierOrIp(fieldName) {
  return (req) => normalizeEmail(req.body?.[fieldName]) || req.body?.[fieldName] || ipKeyGenerator(req.ip);
}

const otpSendLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 5,
  message: (req) => ({
    error: t('Too many code requests. Please try again later.', localeFromRequest(req)),
  }),
  keyGenerator: identifierOrIp('email'),
});

const otpVerifyLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 15,
  message: (req) => ({
    error: t('Too many attempts. Please try again later.', localeFromRequest(req)),
  }),
  keyGenerator: identifierOrIp('email'),
});

const loginLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 10,
  message: (req) => ({
    error: t('Too many login attempts. Please try again later.', localeFromRequest(req)),
  }),
  keyGenerator: identifierOrIp('phone'),
});

const forgotPasswordLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 5,
  message: (req) => ({
    error: t('Too many requests. Please try again later.', localeFromRequest(req)),
  }),
  keyGenerator: identifierOrIp('phone'),
});

// ---------------------------------------------------------------------
// Registration: collects only the fields every account needs regardless
// of role (name/phone/email/password) — role-specific business data
// (vehicle, etc.) is deferred to the existing onboarding funnel
// (onboardingService.js / ProfileFormScreen), reached automatically once
// the token from verify-email routes through routeForOnboarding().
// ---------------------------------------------------------------------
router.post('/register', otpSendLimiter, async (req, res) => {
  const { fullName, phone, email: rawEmail, password, passwordConfirm, role } = req.body || {};
  const email = normalizeEmail(rawEmail);

  const trimmedFullName = typeof fullName === 'string' ? fullName.trim() : '';
  if (trimmedFullName.length < 2) {
    return res.status(400).json({ error: t('Full name is required.', req.locale) });
  }
  if (typeof email !== 'string' || !EMAIL_REGEX.test(email)) {
    return res
      .status(400)
      .json({ error: t('A valid email address is required.', req.locale) });
  }
  const normalizedPhone = userService.normalizePhone(phone);
  if (!normalizedPhone) {
    return res
      .status(400)
      .json({ error: t('A valid phone number is required.', req.locale) });
  }
  if (!VALID_ROLES.includes(role)) {
    return res.status(400).json({ error: t('Please select a role.', req.locale) });
  }
  const passwordError = passwordService.validatePassword(password);
  if (passwordError) {
    return res.status(400).json({ error: t(passwordError, req.locale) });
  }
  if (password !== passwordConfirm) {
    return res.status(400).json({ error: t('Passwords do not match.', req.locale) });
  }

  const existingByEmail = await userService.findByEmail(email);
  if (existingByEmail?.is_verified) {
    return res.status(409).json({
      error: t('An account with this email already exists. Please log in instead.', req.locale),
    });
  }

  // A phone already claimed by a *different, verified* account can't be
  // reused — but if it belongs to the same pending row this registration
  // is about to update (a retry), that's fine.
  const existingByPhone = await userService.findByPhone(normalizedPhone);
  if (existingByPhone && existingByPhone.id !== existingByEmail?.id && existingByPhone.is_verified) {
    return res.status(409).json({
      error: t('An account with this phone number already exists.', req.locale),
    });
  }
  if (existingByPhone && existingByPhone.id !== existingByEmail?.id && !existingByPhone.is_verified) {
    // Belongs to a *different* still-pending signup — extremely unlikely
    // at any real scale, but don't let two abandoned registrations fight
    // over the same phone.
    return res.status(409).json({
      error: t('An account with this phone number already exists.', req.locale),
    });
  }

  const passwordHash = await passwordService.hashPassword(password);

  let user;
  if (existingByEmail) {
    // Retrying an incomplete signup (never got past email verification)
    // — overwrite rather than permanently squatting the email/phone on
    // an abandoned attempt.
    await db.run(
      `UPDATE users SET full_name = ?, phone = ?, password_hash = ?, role = ?, is_verified = 0
       WHERE id = ?`,
      [trimmedFullName, normalizedPhone, passwordHash, role, existingByEmail.id]
    );
    user = await userService.findById(existingByEmail.id);
  } else {
    user = await userService.createUser({
      email,
      fullName: trimmedFullName,
      authProvider: 'email',
      isVerified: false,
      role,
      phone: normalizedPhone,
      passwordHash,
    });
  }

  const retryAfterSeconds = await secondsUntilResendAllowed(email);
  if (retryAfterSeconds === 0) {
    try {
      const code = await createOtp(email);
      await sendOtpEmail(email, code, { locale: req.locale, purpose: 'verify' });
    } catch (err) {
      console.error('Failed to send registration OTP email:', err.message);
      return res
        .status(502)
        .json({ error: t('Could not send verification email.', req.locale) });
    }
  }

  return res.status(201).json({
    message: t('Verification code sent.', req.locale),
    email,
    retryAfterSeconds,
  });
});

router.post('/verify-email', otpVerifyLimiter, async (req, res) => {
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

  const user = await userService.findByEmail(email);
  if (!user) {
    return res.status(404).json({ error: t('User not found.', req.locale) });
  }
  await userService.markVerified(email);
  const verifiedUser = await userService.findById(user.id);
  return respondWithSession(res, verifiedUser);
});

router.post('/resend-verification', otpSendLimiter, async (req, res) => {
  const email = normalizeEmail(req.body?.email);
  if (typeof email !== 'string' || !EMAIL_REGEX.test(email)) {
    return res
      .status(400)
      .json({ error: t('A valid email address is required.', req.locale) });
  }

  const user = await userService.findByEmail(email);
  // Only meaningful for a pending (not yet verified) registration — an
  // unknown email or an already-verified account both get the same
  // generic response, so this can't be used to probe which emails exist.
  if (user && !user.is_verified) {
    const retryAfterSeconds = await secondsUntilResendAllowed(email);
    if (retryAfterSeconds > 0) {
      return res.status(429).json({
        error: t('Please wait before requesting another code.', req.locale),
        retryAfterSeconds,
      });
    }
    try {
      const code = await createOtp(email);
      await sendOtpEmail(email, code, { locale: req.locale, purpose: 'verify' });
    } catch (err) {
      console.error('Failed to resend verification OTP email:', err.message);
    }
  }

  return res.json({ message: t('If a pending registration exists for this email, a new code was sent.', req.locale) });
});

// ---------------------------------------------------------------------
// Normal daily login — phone + password. No OTP.
// ---------------------------------------------------------------------
router.post('/login', loginLimiter, async (req, res) => {
  const { phone, password } = req.body || {};
  const normalizedPhone = userService.normalizePhone(phone);
  const genericError = () =>
    res.status(401).json({ error: t('Incorrect phone number or password.', req.locale) });

  if (!normalizedPhone || typeof password !== 'string') {
    return genericError();
  }

  const user = await userService.findByPhone(normalizedPhone);
  if (!user) {
    return genericError();
  }
  if (user.is_blocked) {
    return res.status(403).json({ error: t('Your account has been blocked.', req.locale) });
  }
  if (!user.password_hash) {
    // Deliberately more specific than the generic case above — this
    // phone *does* belong to an account (pre-dates password login, or
    // signed up via Google), it just hasn't set a password yet. The
    // client routes this straight to "forgot password", which doubles
    // as the first-password-set flow for exactly this situation.
    return res.status(401).json({
      error: t('This account has no password set yet. Use "Forgot password" to create one.', req.locale),
      reason: 'no_password_set',
    });
  }
  const passwordOk = await passwordService.verifyPassword(password, user.password_hash);
  if (!passwordOk) {
    return genericError();
  }
  if (!user.is_verified) {
    return res.status(403).json({
      error: t('Please verify your email before logging in.', req.locale),
      reason: 'email_not_verified',
    });
  }

  return respondWithSession(res, user);
});

// ---------------------------------------------------------------------
// Forgot password: phone -> OTP (sent to the account's email on file) ->
// new password. Also the migration path for any account that predates
// password login (Google sign-ups, or accounts from before this
// feature) to set their first one.
// ---------------------------------------------------------------------
router.post('/forgot-password', forgotPasswordLimiter, async (req, res) => {
  const normalizedPhone = userService.normalizePhone(req.body?.phone);
  const genericResponse = () =>
    res.json({ message: t('If that account exists, a verification code was sent.', req.locale) });

  if (!normalizedPhone) {
    return genericResponse();
  }

  const user = await userService.findByPhone(normalizedPhone);
  if (user?.email) {
    const retryAfterSeconds = await secondsUntilResendAllowed(user.email);
    if (retryAfterSeconds === 0) {
      try {
        const code = await createOtp(user.email);
        await sendOtpEmail(user.email, code, { locale: req.locale, purpose: 'reset' });
      } catch (err) {
        console.error('Failed to send password-reset OTP email:', err.message);
      }
    }
  }
  // Always the same shape/timing-insensitive-ish response, whether or
  // not the phone matched an account — avoids account enumeration.
  return genericResponse();
});

router.post('/reset-password', otpVerifyLimiter, async (req, res) => {
  const { phone, code, newPassword, newPasswordConfirm } = req.body || {};
  const normalizedPhone = userService.normalizePhone(phone);
  const genericInvalidCode = () =>
    res.status(400).json({ error: t('Incorrect code.', req.locale) });

  const passwordError = passwordService.validatePassword(newPassword);
  if (passwordError) {
    return res.status(400).json({ error: t(passwordError, req.locale) });
  }
  if (newPassword !== newPasswordConfirm) {
    return res.status(400).json({ error: t('Passwords do not match.', req.locale) });
  }
  if (!normalizedPhone || typeof code !== 'string' || !/^\d{6}$/.test(code)) {
    return genericInvalidCode();
  }

  const user = await userService.findByPhone(normalizedPhone);
  if (!user?.email) {
    // No account for this phone (or no email on file to have received a
    // code at all) — shaped identically to "wrong code" so this can't be
    // used to probe which phone numbers are registered.
    return genericInvalidCode();
  }

  const result = await verifyOtp(user.email, code);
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

  const passwordHash = await passwordService.hashPassword(newPassword);
  await userService.setPasswordHash(user.id, passwordHash);
  // Resetting a password proves control of the account's email inbox —
  // treat that as equivalent to email verification too, in case this is
  // also a pre-existing unverified/passwordless account.
  await userService.markVerified(user.email);
  const updatedUser = await userService.findById(user.id);
  return respondWithSession(res, updatedUser);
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

    return respondWithSession(res, user);
  } catch (err) {
    console.error('Google token verification failed:', err.message);
    return res
      .status(401)
      .json({ error: t('Invalid Google credential.', req.locale) });
  }
});

module.exports = router;
