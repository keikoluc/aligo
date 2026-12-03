require('dotenv').config();

// Production runs only on the Aligo server (api.aligoo.uz, docker compose
// in /opt/aligo). An old Render deployment of this repo must never come
// back to life: a second instance would long-poll the same Telegram bot
// (stealing updates from production) and run its own dispatch scheduler.
// Render sets RENDER=true in every service's environment, so refuse to
// boot there.
if (process.env.RENDER) {
  console.error(
    'Aligo backend: refusing to start on Render. Production runs only on ' +
      'the Aligo server (api.aligoo.uz).',
  );
  process.exit(1);
}

const http = require('http');
const app = require('./app');
const { initRealtime } = require('./realtime');
const telegramClient = require('./services/telegramClient');
const { registerHandlers } = require('./services/telegramBotHandlers');
const { startDispatchScheduler } = require('./services/dispatchScheduler');

const server = http.createServer(app);
initRealtime(server);

// No-ops if TELEGRAM_BOT_TOKEN isn't set (see telegramClient.js) — the
// token is a manual step via @BotFather, same as Firebase's service
// account key.
registerHandlers();
telegramClient.start();

// Auto-dispatch's only time-based piece — see dispatchScheduler.js for why
// an in-process interval is sufficient (no queue/worker infra needed).
startDispatchScheduler();

const PORT = process.env.PORT || 4000;
server.listen(PORT, () => {
  console.log(`Aligo backend listening on port ${PORT}`);
});
