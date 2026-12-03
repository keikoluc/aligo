require('./helpers/testEnv');
const test = require('node:test');
const assert = require('node:assert/strict');

const { sendOtpEmail, buildOtpEmail } = require('../src/services/mailer');

test('buildOtpEmail localizes subject and body, falling back to Uzbek', () => {
  assert.match(buildOtpEmail('123456', { locale: 'ru' }).subject, /код подтверждения/);
  assert.match(buildOtpEmail('123456', { locale: 'en', purpose: 'reset' }).subject, /password reset/);
  assert.match(buildOtpEmail('123456', { locale: 'xx' }).subject, /tasdiqlash kodi/);
  assert.match(buildOtpEmail('654321').htmlContent, /654321/);
});

test('sendOtpEmail posts to Brevo with the api-key header and sender', async () => {
  process.env.BREVO_API_KEY = 'test-key';
  const originalFetch = global.fetch;
  let captured;
  global.fetch = async (url, init) => {
    captured = { url, init };
    return { ok: true, text: async () => '' };
  };
  try {
    await sendOtpEmail('user@test.com', '111222', { locale: 'uz', purpose: 'verify' });
  } finally {
    global.fetch = originalFetch;
    delete process.env.BREVO_API_KEY;
  }
  assert.equal(captured.url, 'https://api.brevo.com/v3/smtp/email');
  assert.equal(captured.init.headers['api-key'], 'test-key');
  const body = JSON.parse(captured.init.body);
  assert.deepEqual(body.to, [{ email: 'user@test.com' }]);
  assert.equal(body.sender.email, 'noreply@aligoo.uz');
  assert.match(body.htmlContent, /111222/);
});

test('sendOtpEmail throws on a Brevo error response', async () => {
  process.env.BREVO_API_KEY = 'test-key';
  const originalFetch = global.fetch;
  global.fetch = async () => ({ ok: false, status: 401, text: async () => 'unauthorized' });
  try {
    await assert.rejects(sendOtpEmail('a@test.com', '000000'), /Brevo API error: 401/);
  } finally {
    global.fetch = originalFetch;
    delete process.env.BREVO_API_KEY;
  }
});

test('sendOtpEmail refuses to send with no transport configured', async () => {
  delete process.env.BREVO_API_KEY;
  delete process.env.SMTP_USER;
  delete process.env.SMTP_PASS;
  await assert.rejects(sendOtpEmail('a@test.com', '000000'), /No email transport configured/);
});

test('sendOtpEmail falls back to SMTP when only SMTP credentials are set', async () => {
  const nodemailer = require('nodemailer');
  const originalCreate = nodemailer.createTransport;
  let transportOptions;
  let sent;
  nodemailer.createTransport = (opts) => {
    transportOptions = opts;
    return { sendMail: async (mail) => { sent = mail; } };
  };
  delete process.env.BREVO_API_KEY;
  process.env.SMTP_USER = 'login@smtp-brevo.com';
  process.env.SMTP_PASS = 'smtp-key';
  try {
    // Fresh module instance so the cached transport is built with the stub.
    delete require.cache[require.resolve('../src/services/mailer')];
    const fresh = require('../src/services/mailer');
    await fresh.sendOtpEmail('user@test.com', '333444', { locale: 'en', purpose: 'reset' });
  } finally {
    nodemailer.createTransport = originalCreate;
    delete process.env.SMTP_USER;
    delete process.env.SMTP_PASS;
  }
  assert.equal(transportOptions.host, 'smtp-relay.brevo.com');
  assert.equal(transportOptions.port, 587);
  assert.equal(transportOptions.auth.user, 'login@smtp-brevo.com');
  assert.equal(sent.to, 'user@test.com');
  assert.equal(sent.from.address, 'noreply@aligoo.uz');
  assert.match(sent.subject, /password reset/);
  assert.match(sent.html, /333444/);
});
