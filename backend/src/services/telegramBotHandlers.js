const { Markup } = require('telegraf');
const telegramClient = require('./telegramClient');
const telegramLinkService = require('./telegramLinkService');
const cargoListingService = require('./cargoListingService');
const dispatchService = require('./dispatchService');
const { t } = require('../i18n');

// The bot talks directly to Telegram, outside the Flutter app's i18n
// pipeline (X-App-Locale header). A user can override the language via
// /language (stored on their linked account, shared with the Mini App —
// see telegramLinkService.setLanguage); until they do, it falls back to
// Telegram's own per-chat `language_code` — uz/ru/en if recognized,
// otherwise uz (the app's own default), never blank.
async function localeOf(ctx) {
  const user = await telegramLinkService.findByChatId(ctx.chat.id);
  if (user?.telegram_language) return user.telegram_language;
  const code = ctx.from?.language_code;
  return code === 'ru' ? 'ru' : code === 'en' ? 'en' : 'uz';
}

const STRINGS = {
  welcomeUnlinked: {
    uz: "Aligo botiga xush kelibsiz!\n\nHisobingizni bog'lash uchun ilovada Menyu → Telegram bo'limiga o'ting va kodni shu yerga yuboring: /link KOD",
    ru: 'Добро пожаловать в бот Aligo!\n\nЧтобы привязать аккаунт, откройте в приложении Меню → Telegram и отправьте сюда код: /link КОД',
    en: "Welcome to the Aligo bot!\n\nTo link your account, open Menu → Telegram in the app and send the code here: /link CODE",
  },
  welcomeLinked: {
    uz: (name) => `Qaytganingizdan xursandmiz, ${name}!`,
    ru: (name) => `С возвращением, ${name}!`,
    en: (name) => `Welcome back, ${name}!`,
  },
  linkUsageHint: {
    uz: "Kodni shunday yuboring: /link KOD",
    ru: 'Отправьте код так: /link КОД',
    en: 'Send the code like this: /link CODE',
  },
  linkInvalid: {
    uz: "Kod noto'g'ri yoki muddati tugagan. Ilovadan yangi kod oling.",
    ru: 'Код неверен или срок его действия истёк. Получите новый код в приложении.',
    en: 'That code is invalid or has expired. Get a new one from the app.',
  },
  linkSuccess: {
    uz: (name) => `✅ Hisobingiz bog'landi, ${name}! Endi shu yerdan bildirishnomalar olasiz.`,
    ru: (name) => `✅ Аккаунт привязан, ${name}! Теперь вы будете получать уведомления здесь.`,
    en: (name) => `✅ Account linked, ${name}! You'll now get notifications here.`,
  },
  unlinkSuccess: {
    uz: "Hisobingiz Telegram'dan uzildi.",
    ru: 'Ваш аккаунт отвязан от Telegram.',
    en: 'Your account has been unlinked from Telegram.',
  },
  notLinked: {
    uz: "Hisobingiz hali bog'lanmagan. Ilovada Menyu → Telegram bo'limidan kod oling va /link KOD yuboring.",
    ru: 'Ваш аккаунт ещё не привязан. Получите код в приложении (Меню → Telegram) и отправьте /link КОД.',
    en: 'Your account isn\'t linked yet. Get a code from the app (Menu → Telegram) and send /link CODE.',
  },
  wrongRole: {
    uz: 'Bu amal sizning rolingiz uchun mavjud emas.',
    ru: 'Это действие недоступно для вашей роли.',
    en: 'This action is not available for your role.',
  },
  unknownCommand: {
    uz: "Quyidagi menyudan birini tanlang:",
    ru: 'Выберите один из пунктов меню:',
    en: 'Please choose one of the menu options:',
  },
  openAppPrompt: {
    uz: "🧩 To'liq ilovani (yuk joylash, xarita va h.k.) shu yerdan oching:",
    ru: '🧩 Откройте полное приложение (размещение груза, карта и т.д.) отсюда:',
    en: "🧩 Open the full app (post loads, map, and more) from here:",
  },
  btnOpenApp: { uz: '🧩 Ilovani ochish', ru: '🧩 Открыть приложение', en: '🧩 Open app' },
  btnMyShipments: { uz: '📦 Mening yuklarim', ru: '📦 Мои грузы', en: '📦 My shipments' },
  btnNearbyLoads: { uz: '🚚 Yaqin yuklar', ru: '🚚 Грузы рядом', en: '🚚 Nearby loads' },
  btnMyDeliveries: { uz: '🚛 Yetkazib berishlarim', ru: '🚛 Мои доставки', en: '🚛 My deliveries' },
  btnLanguage: { uz: '🌐 Til', ru: '🌐 Язык', en: '🌐 Language' },
  noOpenLoads: {
    uz: "Hozircha yaqin atrofda ochiq yuk yo'q.",
    ru: 'Пока нет открытых грузов поблизости.',
    en: 'No open loads nearby right now.',
  },
  noDeliveries: {
    uz: "Sizda faol yetkazib berishlar yo'q.",
    ru: 'У вас нет активных доставок.',
    en: 'You have no active deliveries.',
  },
  noShipments: {
    uz: "Siz hali yuk joylamagansiz.",
    ru: 'Вы пока не разместили ни одного груза.',
    en: "You haven't posted any shipments yet.",
  },
  actionAccept: { uz: '✅ Qabul qilish', ru: '✅ Принять', en: '✅ Accept' },
  actionPickup: { uz: '📦 Yuklab oldim', ru: '📦 Забрал груз', en: '📦 Picked up' },
  actionComplete: { uz: '🏁 Yetkazdim', ru: '🏁 Доставлено', en: '🏁 Delivered' },
  actionRelease: { uz: '🔓 Voz kechish', ru: '🔓 Отказаться', en: '🔓 Release' },
  actionCancel: { uz: '❌ Bekor qilish', ru: '❌ Отменить', en: '❌ Cancel' },
  actionEdit: { uz: '✏️ Tahrirlash', ru: '✏️ Изменить', en: '✏️ Edit' },
  acceptedOk: { uz: '✅ Yuk qabul qilindi!', ru: '✅ Груз принят!', en: '✅ Load accepted!' },
  pickupOk: { uz: "📦 Yuk olib ketildi deb belgilandi.", ru: '📦 Отмечено как забрано.', en: '📦 Marked as picked up.' },
  completeOk: { uz: '🏁 Yetkazildi deb belgilandi!', ru: '🏁 Отмечено как доставлено!', en: '🏁 Marked as delivered!' },
  releaseOk: { uz: "🔓 Yukdan voz kechdingiz.", ru: 'Вы отказались от груза.', en: 'You released this load.' },
  cancelOk: { uz: '❌ Yuk bekor qilindi.', ru: '❌ Груз отменён.', en: '❌ Shipment cancelled.' },
  actionFailed: {
    uz: "Bu amalni bajarib bo'lmadi — holat allaqachon o'zgargan bo'lishi mumkin.",
    ru: 'Не удалось выполнить действие — статус, возможно, уже изменился.',
    en: 'Could not perform that action — the status may have already changed.',
  },
  chooseLanguage: {
    uz: 'Tilni tanlang:',
    ru: 'Выберите язык:',
    en: 'Choose a language:',
  },
  languageSet: {
    uz: "✅ Til o'zbekchaga o'zgartirildi.",
    ru: '✅ Язык изменён на русский.',
    en: '✅ Language switched to English.',
  },
  offerAcceptedOk: {
    uz: '✅ Taklif qabul qilindi — yuk sizga tayinlandi!',
    ru: '✅ Предложение принято — груз назначен вам!',
    en: '✅ Offer accepted — the load is now yours!',
  },
  offerDeclinedOk: {
    uz: "Taklif rad etildi. ALIGO keyingi haydovchini qidiradi.",
    ru: 'Предложение отклонено. ALIGO найдёт следующего водителя.',
    en: 'Offer declined. ALIGO will look for the next driver.',
  },
  offerNoLongerAvailable: {
    uz: "Bu taklif endi mavjud emas — muddati tugagan yoki allaqachon hal qilingan.",
    ru: 'Это предложение больше недоступно — истёк срок или уже решено.',
    en: 'This offer is no longer available — it expired or was already resolved.',
  },
};

const CARGO_TYPE_LABELS = {
  general: { uz: 'Umumiy yuk', ru: 'Обычный груз', en: 'General cargo' },
  furniture: { uz: 'Mebel', ru: 'Мебель', en: 'Furniture' },
  construction: { uz: 'Qurilish materiallari', ru: 'Стройматериалы', en: 'Construction materials' },
  perishable: { uz: 'Oziq-ovqat', ru: 'Продукты питания', en: 'Food / perishable' },
  equipment: { uz: 'Uskuna / texnika', ru: 'Оборудование / техника', en: 'Equipment / machinery' },
};

const STATUS_LABELS = {
  open: { uz: 'Ochiq', ru: 'Открыт', en: 'Open' },
  accepted: { uz: 'Qabul qilindi', ru: 'Принят', en: 'Accepted' },
  in_transit: { uz: "Yo'lda", ru: 'В пути', en: 'In transit' },
  completed: { uz: 'Yetkazildi', ru: 'Доставлен', en: 'Completed' },
  cancelled: { uz: 'Bekor qilindi', ru: 'Отменён', en: 'Cancelled' },
};

function S(key, locale, ...args) {
  const entry = STRINGS[key][locale] ?? STRINGS[key].uz;
  return typeof entry === 'function' ? entry(...args) : entry;
}

function cargoLabel(key, locale) {
  return CARGO_TYPE_LABELS[key]?.[locale] || key;
}

function statusLabel(status, locale) {
  return STATUS_LABELS[status]?.[locale] || status;
}

const CURRENCY = { uz: "so'm", ru: 'сум', en: 'UZS' };
const WEIGHT_UNIT = { uz: 't', ru: 'т', en: 't' };

function listingSummary(row, locale) {
  const lines = [
    `📦 ${cargoLabel(row.cargo_type, locale)}  ·  ${statusLabel(row.status, locale)}`,
    `${row.pickup_label} → ${row.dropoff_label}`,
    `💰 ${row.price} ${CURRENCY[locale] || CURRENCY.uz}`,
  ];
  if (row.weight_tons != null) {
    lines.push(`⚖️ ${row.weight_tons} ${WEIGHT_UNIT[locale] || WEIGHT_UNIT.uz}`);
  }
  if (typeof row.distanceKm === 'number') {
    lines.push(`📍 ${row.distanceKm.toFixed(1)} km`);
  }
  return lines.join('\n');
}

// Editing a load needs a real form (address search, checkboxes, etc.) that
// doesn't fit in a chat — so instead of a callback button, this deep-links
// straight into the Mini App's edit screen for that one listing (see
// miniapp/app.js's `?edit=` handling in `boot()`).
function editListingUrl(listingId) {
  const base = telegramClient.getMiniAppUrl();
  if (!base) return null;
  const sep = base.includes('?') ? '&' : '?';
  return `${base}${sep}edit=${listingId}`;
}

function openAppKeyboard(locale) {
  const url = telegramClient.getMiniAppUrl();
  if (!url) return undefined;
  return Markup.inlineKeyboard([[Markup.button.webApp(S('btnOpenApp', locale), url)]]);
}

function languageKeyboard() {
  return Markup.inlineKeyboard([
    [Markup.button.callback("🇺🇿 O'zbekcha", 'lang:uz')],
    [Markup.button.callback('🇷🇺 Русский', 'lang:ru')],
    [Markup.button.callback('🇬🇧 English', 'lang:en')],
  ]);
}

function menuFor(user, locale) {
  let rows;
  if (user.role === 'shipper') {
    rows = [[S('btnMyShipments', locale)]];
  } else if (user.role === 'driver') {
    rows = [[S('btnNearbyLoads', locale)], [S('btnMyDeliveries', locale)]];
  } else {
    return Markup.removeKeyboard();
  }
  // Utility row, always last: opening the Mini App straight from the
  // persistent reply keyboard (instead of only the one-off inline message
  // sent after /start or /link) and a quick shortcut to /language, so
  // neither requires the user to remember a slash command.
  const url = telegramClient.getMiniAppUrl();
  const utilityRow = [];
  if (url) utilityRow.push(Markup.button.webApp(S('btnOpenApp', locale), url));
  utilityRow.push(S('btnLanguage', locale));
  rows.push(utilityRow);
  return Markup.keyboard(rows).resize();
}

function matchesButton(text, key) {
  return Object.values(STRINGS[key]).includes(text);
}

async function requireLinkedRole(ctx, role, locale) {
  const user = await telegramLinkService.findByChatId(ctx.chat.id);
  if (!user) {
    await ctx.reply(S('notLinked', locale));
    return null;
  }
  if (user.role !== role) {
    await ctx.reply(S('wrongRole', locale));
    return null;
  }
  return user;
}

async function sendNearbyLoads(ctx, user, locale) {
  const result = await cargoListingService.listNearby(user.id);
  // Same distinction the REST /cargo/nearby route makes (see cargo.js) —
  // "no address on file" is a different, actionable problem from "no
  // open loads nearby right now" and shouldn't be flattened into it.
  if (!result.ok) {
    await ctx.reply(t(result.error, locale));
    return;
  }
  const listings = result.listings;
  if (listings.length === 0) {
    await ctx.reply(S('noOpenLoads', locale));
    return;
  }
  for (const row of listings.slice(0, 10)) {
    await ctx.reply(
      listingSummary(row, locale),
      Markup.inlineKeyboard([
        [Markup.button.callback(S('actionAccept', locale), `accept:${row.id}`)],
      ])
    );
  }
}

async function sendMyDeliveries(ctx, user, locale) {
  const rows = await cargoListingService.listMineAsDriver(user.id);
  const active = rows.filter((r) => r.status === 'accepted' || r.status === 'in_transit');
  if (active.length === 0) {
    await ctx.reply(S('noDeliveries', locale));
    return;
  }
  for (const row of active.slice(0, 10)) {
    const buttons = [];
    if (row.status === 'accepted') {
      buttons.push(Markup.button.callback(S('actionPickup', locale), `pickup:${row.id}`));
    }
    if (row.status === 'in_transit') {
      buttons.push(Markup.button.callback(S('actionComplete', locale), `complete:${row.id}`));
    }
    buttons.push(Markup.button.callback(S('actionRelease', locale), `release:${row.id}`));
    await ctx.reply(listingSummary(row, locale), Markup.inlineKeyboard([buttons]));
  }
}

async function sendMyShipments(ctx, user, locale) {
  const rows = await cargoListingService.listMine(user.id);
  if (rows.length === 0) {
    await ctx.reply(S('noShipments', locale));
    return;
  }
  for (const row of rows.slice(0, 10)) {
    let markup;
    if (row.status === 'open') {
      const buttons = [];
      const editUrl = editListingUrl(row.id);
      if (editUrl) buttons.push(Markup.button.webApp(S('actionEdit', locale), editUrl));
      buttons.push(Markup.button.callback(S('actionCancel', locale), `cancel:${row.id}`));
      markup = Markup.inlineKeyboard([buttons]);
    }
    await ctx.reply(listingSummary(row, locale), markup);
  }
}

async function handleLink(ctx, code, locale) {
  const result = await telegramLinkService.consumeLinkCode(code, ctx.chat.id);
  if (!result.ok) {
    await ctx.reply(S('linkInvalid', locale));
    return;
  }
  await ctx.reply(
    S('linkSuccess', locale, result.user.full_name || ''),
    menuFor(result.user, locale)
  );
  const appKeyboard = openAppKeyboard(locale);
  if (appKeyboard) {
    await ctx.reply(S('openAppPrompt', locale), appKeyboard);
  }
}

// acceptListing/pickupListing/completeListing/releaseListing/cancelListing
// return a short `reason` code, not a message — routes/cargo.js turns
// that into a real sentence via `t()` for the REST API, but the bot calls
// these services directly, bypassing that route entirely. Without a
// mapping here, every rejection (wrong vehicle, too heavy, deadline
// passed, already taken, ...) read as the same generic "couldn't do
// that", with no way for the driver/shipper to tell what actually went
// wrong or whether trying again would help. `reasonMessages` keys are
// exactly the English strings already registered in ../i18n, mirroring
// routes/cargo.js's per-action wording (see that file for the full set).
async function runAction(ctx, { role, run, okKey, reasonMessages = {} }) {
  const locale = await localeOf(ctx);
  const user = await requireLinkedRole(ctx, role, locale);
  await ctx.answerCbQuery().catch(() => {});
  if (!user) return;

  const listingId = Number(ctx.match[1]);
  const result = await run(user.id, listingId);
  if (!result.ok) {
    const message = reasonMessages[result.reason];
    await ctx.reply(message ? t(message, locale) : S('actionFailed', locale));
    return;
  }
  await ctx.editMessageReplyMarkup(undefined).catch(() => {});
  await ctx.reply(S(okKey, locale));
}

function registerHandlers() {
  const bot = telegramClient.getBot();
  if (!bot) return;

  bot.start(async (ctx) => {
    const locale = await localeOf(ctx);
    const payload = ctx.startPayload || '';
    if (payload.startsWith('link_')) {
      await handleLink(ctx, payload.slice(5), locale);
      return;
    }
    const user = await telegramLinkService.findByChatId(ctx.chat.id);
    if (user) {
      await ctx.reply(S('welcomeLinked', locale, user.full_name || ''), menuFor(user, locale));
    } else {
      await ctx.reply(S('welcomeUnlinked', locale));
    }
    const appKeyboard = openAppKeyboard(locale);
    if (appKeyboard) {
      await ctx.reply(S('openAppPrompt', locale), appKeyboard);
    }
  });

  bot.command('link', async (ctx) => {
    const locale = await localeOf(ctx);
    const code = ctx.message.text.split(/\s+/).slice(1)[0];
    if (!code) {
      await ctx.reply(S('linkUsageHint', locale));
      return;
    }
    await handleLink(ctx, code, locale);
  });

  bot.command('unlink', async (ctx) => {
    const locale = await localeOf(ctx);
    const user = await telegramLinkService.findByChatId(ctx.chat.id);
    if (!user) {
      await ctx.reply(S('notLinked', locale));
      return;
    }
    await telegramLinkService.unlink(user.id);
    await ctx.reply(S('unlinkSuccess', locale), Markup.removeKeyboard());
  });

  bot.command('language', async (ctx) => {
    const locale = await localeOf(ctx);
    await ctx.reply(S('chooseLanguage', locale), languageKeyboard());
  });

  bot.action(/^lang:(uz|ru|en)$/, async (ctx) => {
    await ctx.answerCbQuery().catch(() => {});
    const language = ctx.match[1];
    const user = await telegramLinkService.findByChatId(ctx.chat.id);
    if (!user) {
      await ctx.reply(S('notLinked', language));
      return;
    }
    await telegramLinkService.setLanguage(user.id, language);
    await ctx.editMessageReplyMarkup(undefined).catch(() => {});
    await ctx.reply(S('languageSet', language), menuFor(user, language));
  });

  bot.action(/^accept:(\d+)$/, (ctx) =>
    runAction(ctx, {
      role: 'driver',
      run: cargoListingService.acceptListing,
      okKey: 'acceptedOk',
      reasonMessages: {
        not_found: 'Listing not found.',
        vehicle_mismatch: 'Your vehicle does not have a capability this load requires.',
        capacity_mismatch: 'This load is heavier than your registered vehicle capacity.',
        deadline_passed: "This load's pickup deadline has already passed.",
        already_taken: 'This load was already accepted by another driver.',
      },
    })
  );
  bot.action(/^pickup:(\d+)$/, (ctx) =>
    runAction(ctx, {
      role: 'driver',
      run: cargoListingService.pickupListing,
      okKey: 'pickupOk',
      reasonMessages: {
        not_found: 'Listing not found.',
        not_your_delivery:
          'This delivery is not currently assigned to you, or was already picked up.',
      },
    })
  );
  bot.action(/^complete:(\d+)$/, (ctx) =>
    runAction(ctx, {
      role: 'driver',
      run: cargoListingService.completeListing,
      okKey: 'completeOk',
      reasonMessages: {
        not_found: 'Listing not found.',
        not_your_delivery:
          'This delivery is not currently assigned to you, or the cargo has not been picked up yet.',
      },
    })
  );
  bot.action(/^release:(\d+)$/, (ctx) =>
    runAction(ctx, {
      role: 'driver',
      run: cargoListingService.releaseListing,
      okKey: 'releaseOk',
      reasonMessages: {
        not_found: 'Listing not found.',
        not_your_delivery: 'This delivery is not currently assigned to you.',
      },
    })
  );
  bot.action(/^cancel:(\d+)$/, (ctx) =>
    runAction(ctx, {
      role: 'shipper',
      run: cargoListingService.cancelListing,
      okKey: 'cancelOk',
      reasonMessages: {
        not_found: 'Listing not found.',
        not_cancellable:
          'This listing can no longer be cancelled — the cargo may have already been picked up.',
      },
    })
  );

  // System-initiated offers (see dispatchService.notifyOffer) — the first
  // Telegram message in this bot the driver didn't ask for, sent when
  // auto-dispatch picks them as a candidate. Same action-callback/runAction
  // plumbing as accept/pickup/complete/release/cancel above, just routed
  // through dispatchService.respondToOffer instead of cargoListingService
  // directly, since responding here has to resolve the *offer* first.
  bot.action(/^offeraccept:(\d+)$/, (ctx) =>
    runAction(ctx, {
      role: 'driver',
      run: (userId, offerId) => dispatchService.respondToOffer(userId, offerId, 'accept'),
      okKey: 'offerAcceptedOk',
      reasonMessages: {
        not_found: 'This offer is no longer available.',
        no_longer_available: 'This offer is no longer available.',
        already_taken: 'This load was already accepted by another driver.',
      },
    })
  );
  bot.action(/^offerdecline:(\d+)$/, (ctx) =>
    runAction(ctx, {
      role: 'driver',
      run: (userId, offerId) => dispatchService.respondToOffer(userId, offerId, 'decline'),
      okKey: 'offerDeclinedOk',
      reasonMessages: {
        not_found: 'This offer is no longer available.',
        no_longer_available: 'This offer is no longer available.',
      },
    })
  );

  bot.on('text', async (ctx) => {
    const text = ctx.message.text;
    if (text.startsWith('/')) return;

    const locale = await localeOf(ctx);
    const user = await telegramLinkService.findByChatId(ctx.chat.id);
    if (!user) {
      await ctx.reply(S('notLinked', locale));
      return;
    }
    if (matchesButton(text, 'btnMyShipments') && user.role === 'shipper') {
      await sendMyShipments(ctx, user, locale);
      return;
    }
    if (matchesButton(text, 'btnNearbyLoads') && user.role === 'driver') {
      await sendNearbyLoads(ctx, user, locale);
      return;
    }
    if (matchesButton(text, 'btnMyDeliveries') && user.role === 'driver') {
      await sendMyDeliveries(ctx, user, locale);
      return;
    }
    if (matchesButton(text, 'btnLanguage')) {
      await ctx.reply(S('chooseLanguage', locale), languageKeyboard());
      return;
    }
    await ctx.reply(S('unknownCommand', locale), menuFor(user, locale));
  });
}

module.exports = { registerHandlers };
