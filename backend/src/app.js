const express = require('express');
const cors = require('cors');

const authRoutes = require('./routes/auth');
const profileRoutes = require('./routes/profile');
const cargoRoutes = require('./routes/cargo');
const adminRoutes = require('./routes/admin');
const telegramMiniAppRoutes = require('./routes/telegramMiniApp');
const supportRoutes = require('./routes/support');
const dashboardRoutes = require('./routes/dashboard');
const notificationsRoutes = require('./routes/notifications');
const { localeFromRequest } = require('./i18n');
const appVersion = require('./config/appVersion');

const app = express();

// Production traffic always arrives through one reverse proxy (the edge
// nginx in deploy/nginx/conf.d/aligo.conf). Without this, req.ip is that
// proxy's container IP for every request, so express-rate-limit put ALL
// users in one shared bucket — e.g. 10 logins per 15 min for the whole app.
app.set('trust proxy', 1);

app.use(cors());
app.use(express.json());

// The Flutter app sends its active language in X-App-Locale (see
// core/network/*_api.dart); routes use req.locale to translate error
// messages via src/i18n.js's t().
app.use((req, res, next) => {
  req.locale = localeFromRequest(req);
  next();
});

app.get('/health', (req, res) => {
  res.json({ status: 'ok' });
});

app.get('/api/app/version', (req, res) => {
  res.json(appVersion);
});

app.use('/api/auth', authRoutes);
app.use('/api/profile', profileRoutes);
app.use('/api/cargo', cargoRoutes);
app.use('/api/admin', adminRoutes);
app.use('/api/telegram-miniapp', telegramMiniAppRoutes);
app.use('/api/support', supportRoutes);
app.use('/api/dashboard', dashboardRoutes);
app.use('/api/notifications', notificationsRoutes);
app.use('/admin', express.static(`${__dirname}/../admin-panel`));
app.use('/miniapp', express.static(`${__dirname}/../miniapp`));

app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ error: 'Internal server error.' });
});

module.exports = app;
