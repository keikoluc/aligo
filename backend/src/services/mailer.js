// Transactional email via Brevo's HTTP API (https://developers.brevo.com/
// reference/sendtransacemail). HTTPS rather than SMTP on purpose: many
// hosts block outbound SMTP ports, HTTPS is never blocked. The sender
// address must belong to a domain verified in Brevo (Senders, Domains &
// Dedicated IPs > Domains — SPF + DKIM records on aligoo.uz), otherwise
// Brevo rejects or spam-folders the message.
//
// Two transports, picked by which credentials are configured:
//   BREVO_API_KEY (xkeysib-…)              → HTTP API (preferred)
//   SMTP_USER + SMTP_PASS (xsmtpsib-… key) → Brevo SMTP relay via nodemailer
const nodemailer = require('nodemailer');

const BREVO_API_URL = 'https://api.brevo.com/v3/smtp/email';

const DEFAULT_FROM_EMAIL = 'noreply@aligoo.uz';
const DEFAULT_FROM_NAME = 'Aligo';

// Per-locale copy. `purpose` picks the wording: 'verify' for a new
// account's email confirmation, 'reset' for forgot-password. Uzbek is the
// fallback, matching the rest of the backend (see i18n.js).
const COPY = {
  uz: {
    verify: {
      subject: (code) => `${code} — Aligo tasdiqlash kodi`,
      heading: 'Emailingizni tasdiqlang',
      body: "Aligo hisobingizni yaratishni yakunlash uchun quyidagi koddan foydalaning.",
    },
    reset: {
      subject: (code) => `${code} — Aligo parolni tiklash kodi`,
      heading: 'Parolni tiklash',
      body: 'Yangi parol o\'rnatish uchun quyidagi koddan foydalaning.',
    },
    expires: (m) => `Kod ${m} daqiqa davomida amal qiladi.`,
    ignore: "Agar bu so'rovni siz yubormagan bo'lsangiz, ushbu xatni e'tiborsiz qoldiring.",
    plain: (code, m) => `Aligo kodingiz: ${code}. Kod ${m} daqiqa amal qiladi.`,
  },
  ru: {
    verify: {
      subject: (code) => `${code} — код подтверждения Aligo`,
      heading: 'Подтвердите email',
      body: 'Используйте этот код, чтобы завершить создание аккаунта Aligo.',
    },
    reset: {
      subject: (code) => `${code} — код восстановления пароля Aligo`,
      heading: 'Восстановление пароля',
      body: 'Используйте этот код, чтобы задать новый пароль.',
    },
    expires: (m) => `Код действителен ${m} мин.`,
    ignore: 'Если вы не запрашивали код, просто проигнорируйте это письмо.',
    plain: (code, m) => `Ваш код Aligo: ${code}. Действителен ${m} мин.`,
  },
  en: {
    verify: {
      subject: (code) => `${code} is your Aligo verification code`,
      heading: 'Verify your email',
      body: 'Use the code below to finish setting up your Aligo account.',
    },
    reset: {
      subject: (code) => `${code} is your Aligo password reset code`,
      heading: 'Reset your password',
      body: 'Use the code below to set a new password.',
    },
    expires: (m) => `This code expires in ${m} minutes.`,
    ignore: "If you didn't request this, you can ignore this email.",
    plain: (code, m) => `Your Aligo code is ${code}. It expires in ${m} minutes.`,
  },
};

function buildOtpEmail(code, { locale = 'uz', purpose = 'verify' } = {}) {
  const lang = COPY[locale] || COPY.uz;
  const variant = lang[purpose] || lang.verify;
  const minutes = process.env.OTP_TTL_MINUTES || '5';

  return {
    subject: variant.subject(code),
    textContent: `${lang.plain(code, minutes)}\n\n${lang.ignore}`,
    htmlContent: `<!doctype html>
<html lang="${locale}">
<body style="margin:0;padding:0;background:#F1F5F9;">
  <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#F1F5F9;padding:32px 16px;">
    <tr><td align="center">
      <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="max-width:480px;background:#FFFFFF;border-radius:16px;font-family:Arial,Helvetica,sans-serif;color:#0F172A;">
        <tr><td style="padding:28px 32px 0;font-size:22px;font-weight:800;color:#0047D1;">ALIGO</td></tr>
        <tr><td style="padding:20px 32px 0;font-size:20px;font-weight:700;">${variant.heading}</td></tr>
        <tr><td style="padding:8px 32px 0;font-size:15px;line-height:1.5;color:#334155;">${variant.body}</td></tr>
        <tr><td style="padding:24px 32px;">
          <div style="font-size:34px;font-weight:700;letter-spacing:10px;text-align:center;background:#EEF4FF;color:#0047D1;border-radius:12px;padding:16px 0;">${code}</div>
        </td></tr>
        <tr><td style="padding:0 32px;font-size:14px;color:#334155;">${lang.expires(minutes)}</td></tr>
        <tr><td style="padding:12px 32px 28px;font-size:13px;color:#64748B;">${lang.ignore}</td></tr>
      </table>
      <div style="font-family:Arial,Helvetica,sans-serif;font-size:12px;color:#94A3B8;padding-top:16px;">aligoo.uz</div>
    </td></tr>
  </table>
</body>
</html>`,
  };
}

function senderAddress() {
  return {
    name: process.env.MAIL_FROM_NAME || DEFAULT_FROM_NAME,
    email: process.env.MAIL_FROM_EMAIL || DEFAULT_FROM_EMAIL,
  };
}

async function sendViaApi(apiKey, toEmail, message, purpose) {
  const response = await fetch(BREVO_API_URL, {
    method: 'POST',
    headers: {
      'api-key': apiKey,
      'Content-Type': 'application/json',
      Accept: 'application/json',
    },
    body: JSON.stringify({
      sender: senderAddress(),
      to: [{ email: toEmail }],
      subject: message.subject,
      textContent: message.textContent,
      htmlContent: message.htmlContent,
      tags: [`otp-${purpose}`],
    }),
  });

  if (!response.ok) {
    const body = await response.text().catch(() => '');
    throw new Error(`Brevo API error: ${response.status} ${body}`);
  }
}

let smtpTransport;
function getSmtpTransport() {
  if (!smtpTransport) {
    const port = Number(process.env.SMTP_PORT || 587);
    smtpTransport = nodemailer.createTransport({
      host: process.env.SMTP_HOST || 'smtp-relay.brevo.com',
      port,
      secure: port === 465, // 587/2525 upgrade via STARTTLS
      requireTLS: port !== 465,
      auth: { user: process.env.SMTP_USER, pass: process.env.SMTP_PASS },
      connectionTimeout: 10000,
      greetingTimeout: 10000,
      socketTimeout: 20000,
    });
  }
  return smtpTransport;
}

async function sendViaSmtp(toEmail, message, purpose) {
  const { name, email } = senderAddress();
  await getSmtpTransport().sendMail({
    from: { name, address: email },
    to: toEmail,
    subject: message.subject,
    text: message.textContent,
    html: message.htmlContent,
    headers: { 'X-Mailin-Tag': `otp-${purpose}` },
  });
}

async function sendOtpEmail(toEmail, code, options = {}) {
  const purpose = options.purpose || 'verify';
  const message = buildOtpEmail(code, options);

  if (process.env.BREVO_API_KEY) {
    return sendViaApi(process.env.BREVO_API_KEY, toEmail, message, purpose);
  }
  if (process.env.SMTP_USER && process.env.SMTP_PASS) {
    return sendViaSmtp(toEmail, message, purpose);
  }
  throw new Error('No email transport configured — set BREVO_API_KEY or SMTP_USER/SMTP_PASS.');
}

module.exports = { sendOtpEmail, buildOtpEmail };
