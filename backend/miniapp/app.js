// Aligo Telegram Mini App — a lightweight vanilla-JS client for the same
// REST API the Flutter app uses (see backend/src/routes/cargo.js). Auth
// works differently though: instead of email OTP, the Telegram Mini App
// exchanges its signed `initData` for a normal Aligo JWT (see
// /api/telegram-miniapp/auth and /link, backed by telegramAuthService.js).
(function () {
  const tg = window.Telegram && window.Telegram.WebApp;
  if (tg) {
    tg.ready();
    tg.expand();
  }

  // Adopt the host Telegram client's colors (bg/section/text/hint) so the
  // Mini App blends into whichever theme the user has picked, instead of
  // only reacting to the browser's prefers-color-scheme. Brand colors
  // (amber accents) stay hardcoded in style.css — only chrome follows the
  // host theme. Falls back to the CSS defaults when embedded outside
  // Telegram (e.g. testing in a plain browser).
  function applyTelegramTheme() {
    if (!tg || !tg.themeParams) return;
    const p = tg.themeParams;
    const root = document.documentElement.style;
    if (p.bg_color) root.setProperty('--bg', p.bg_color);
    if (p.secondary_bg_color) root.setProperty('--surface', p.secondary_bg_color);
    if (p.bg_color) root.setProperty('--surface-2', p.bg_color);
    if (p.text_color) root.setProperty('--text', p.text_color);
    if (p.hint_color) root.setProperty('--text-muted', p.hint_color);
    try {
      tg.setHeaderColor('bg_color');
      tg.setBackgroundColor('bg_color');
    } catch {
      // Older Telegram clients don't support these calls — harmless no-op.
    }
  }
  if (tg) {
    applyTelegramTheme();
    tg.onEvent('themeChanged', applyTelegramTheme);
  }

  // ---------- Native Telegram chrome (MainButton / BackButton / Haptics) ----------
  // Using the host's own bottom action button and back arrow (instead of
  // in-page buttons) makes the Mini App feel native. When running outside
  // Telegram (no `tg`), every helper below is a no-op and screens fall back
  // to their in-page `<button>`/back-link markup, which stays in the DOM.

  const hasMainButton = !!(tg && tg.MainButton);
  const hasBackButton = !!(tg && tg.BackButton);
  const hasHaptic = !!(tg && tg.HapticFeedback);

  function haptic(kind) {
    if (!hasHaptic) return;
    if (kind === 'success' || kind === 'error' || kind === 'warning') {
      tg.HapticFeedback.notificationOccurred(kind);
    } else {
      tg.HapticFeedback.impactOccurred(kind || 'light');
    }
  }

  let mainButtonOffClick = null;
  function useMainButton(text, onClick) {
    if (mainButtonOffClick) {
      mainButtonOffClick();
      mainButtonOffClick = null;
    }
    if (!hasMainButton) return false;
    tg.MainButton.setParams({ text, color: '#f59e0b', text_color: '#1a1200' });
    tg.MainButton.show();
    tg.MainButton.enable();
    tg.MainButton.hideProgress();
    tg.MainButton.onClick(onClick);
    mainButtonOffClick = () => tg.MainButton.offClick(onClick);
    return true;
  }
  function clearMainButton() {
    if (mainButtonOffClick) {
      mainButtonOffClick();
      mainButtonOffClick = null;
    }
    if (hasMainButton) tg.MainButton.hide();
  }

  let backButtonOffClick = null;
  function useBackButton(onClick) {
    if (backButtonOffClick) {
      backButtonOffClick();
      backButtonOffClick = null;
    }
    if (!hasBackButton) return false;
    tg.BackButton.show();
    tg.BackButton.onClick(onClick);
    backButtonOffClick = () => tg.BackButton.offClick(onClick);
    return true;
  }
  function clearBackButton() {
    if (backButtonOffClick) {
      backButtonOffClick();
      backButtonOffClick = null;
    }
    if (hasBackButton) tg.BackButton.hide();
  }

  // Same public token used by the Flutter app's GeocodingService — safe
  // for client-side use (Mapbox `pk.` tokens are meant to be public).
  const MAPBOX_TOKEN =
    'pk.eyJ1Ijoia2Vpa29sdWMiLCJhIjoiY21yNzNmcnN2MHlrMzJ5cXJsbzI5dG1ubSJ9.IUM29uRGwwPtb3m2jZKjoQ';

  // A user's language choice (Settings screen) is remembered locally and
  // synced to their account (PUT /api/telegram-miniapp/language) so it
  // stays in sync with the bot's /language command. Until they pick one,
  // it falls back to Telegram's own client language.
  const LANG_STORAGE_KEY = 'aligo_miniapp_lang';
  function detectLocale() {
    const code = (tg && tg.initDataUnsafe && tg.initDataUnsafe.user && tg.initDataUnsafe.user.language_code) || 'uz';
    return code === 'ru' ? 'ru' : code === 'en' ? 'en' : 'uz';
  }
  let LANG = localStorage.getItem(LANG_STORAGE_KEY) || detectLocale();

  const STR = {
    linkTitle: { uz: "Aligo'ga xush kelibsiz", ru: 'Добро пожаловать в Aligo', en: 'Welcome to Aligo' },
    linkIntro: {
      uz: 'Hisobingizni ulash uchun Aligo ilovasida Menyu → Telegram bo\'limidan kod oling va shu yerga kiriting.',
      ru: 'Чтобы привязать аккаунт, получите код в приложении Aligo (Меню → Telegram) и введите его здесь.',
      en: 'To link your account, get a code from the Aligo app (Menu → Telegram) and enter it here.',
    },
    codeLabel: { uz: 'Kod', ru: 'Код', en: 'Code' },
    linkButton: { uz: 'Ulash', ru: 'Привязать', en: 'Link' },
    invalidCode: { uz: "Kod noto'g'ri yoki muddati tugagan.", ru: 'Код неверен или истёк.', en: 'Code is invalid or expired.' },
    connectionError: { uz: "Serverga ulanib bo'lmadi.", ru: 'Не удалось подключиться к серверу.', en: 'Could not reach the server.' },
    myShipments: { uz: 'Mening yuklarim', ru: 'Мои грузы', en: 'My shipments' },
    nearbyLoads: { uz: 'Yaqin yuklar', ru: 'Грузы рядом', en: 'Nearby loads' },
    myDeliveries: { uz: 'Yetkazib berishlarim', ru: 'Мои доставки', en: 'My deliveries' },
    noShipments: { uz: "Hali yuk joylanmagan.", ru: 'Пока нет грузов.', en: 'No shipments yet.' },
    noOpenLoads: { uz: "Yaqin atrofda ochiq yuk yo'q.", ru: 'Поблизости нет открытых грузов.', en: 'No open loads nearby.' },
    noDeliveries: { uz: "Faol yetkazib berish yo'q.", ru: 'Нет активных доставок.', en: 'No active deliveries.' },
    accept: { uz: 'Qabul qilish', ru: 'Принять', en: 'Accept' },
    pickup: { uz: 'Yuklab oldim', ru: 'Забрал', en: 'Picked up' },
    complete: { uz: 'Yetkazdim', ru: 'Доставлено', en: 'Delivered' },
    release: { uz: 'Voz kechish', ru: 'Отказаться', en: 'Release' },
    cancel: { uz: 'Bekor qilish', ru: 'Отменить', en: 'Cancel' },
    newLoad: { uz: 'Yangi yuk', ru: 'Новый груз', en: 'New load' },
    postLoadTitle: { uz: 'Yangi yuk joylash', ru: 'Разместить груз', en: 'Post a new load' },
    editLoadTitle: { uz: 'Yukni tahrirlash', ru: 'Изменить груз', en: 'Edit load' },
    editButton: { uz: 'Tahrirlash', ru: 'Изменить', en: 'Edit' },
    saveChanges: { uz: 'Saqlash', ru: 'Сохранить', en: 'Save changes' },
    updated: { uz: "O'zgarishlar saqlandi!", ru: 'Изменения сохранены!', en: 'Changes saved!' },
    notEditable: {
      uz: "Bu yukni endi tahrirlab bo'lmaydi — haydovchi allaqachon qabul qilgan bo'lishi mumkin.",
      ru: 'Этот груз больше нельзя редактировать — возможно, водитель уже принял его.',
      en: 'This load can no longer be edited — a driver may have already accepted it.',
    },
    cargoType: { uz: 'Yuk turi', ru: 'Тип груза', en: 'Cargo type' },
    description: { uz: 'Tavsif (ixtiyoriy)', ru: 'Описание (необязательно)', en: 'Description (optional)' },
    weightLabel: { uz: "Og'irligi, tonna (ixtiyoriy)", ru: 'Вес, тонн (необязательно)', en: 'Weight, tons (optional)' },
    weightUnit: { uz: 't', ru: 'т', en: 't' },
    pickupDeadlineLabel: {
      uz: 'Olib ketish muddati (ixtiyoriy)',
      ru: 'Срок забора груза (необязательно)',
      en: 'Pickup deadline (optional)',
    },
    deadlineOverdue: { uz: "Muddati o'tdi", ru: 'Просрочено', en: 'Deadline passed' },
    contactPhoneLabel: {
      uz: 'Aloqa raqami (ixtiyoriy)',
      ru: 'Контактный номер (необязательно)',
      en: 'Contact phone (optional)',
    },
    contactPhone2Label: {
      uz: "Qo'shimcha raqam (ixtiyoriy)",
      ru: 'Доп. номер (необязательно)',
      en: 'Additional phone (optional)',
    },
    etaHoursMinutes: { uz: '{h}s {m}daq', ru: '{h}ч {m}мин', en: '{h}h {m}m' },
    etaMinutesOnly: { uz: '{m}daq', ru: '{m}мин', en: '{m}m' },
    pickupLabel: { uz: 'Qayerdan', ru: 'Откуда', en: 'Pickup' },
    dropoffLabel: { uz: 'Qayerga', ru: 'Куда', en: 'Dropoff' },
    searchAddress: { uz: 'Manzil qidirish...', ru: 'Поиск адреса...', en: 'Search address...' },
    priceLabel: { uz: "Narx (so'm)", ru: 'Цена (сум)', en: 'Price (UZS)' },
    specialRequirements: { uz: "Qo'shimcha talablar", ru: 'Доп. требования', en: 'Special requirements' },
    post: { uz: 'Joylash', ru: 'Разместить', en: 'Post' },
    back: { uz: '← Orqaga', ru: '← Назад', en: '← Back' },
    posted: { uz: 'Yuk joylandi!', ru: 'Груз размещён!', en: 'Load posted!' },
    genericError: { uz: 'Xatolik yuz berdi.', ru: 'Произошла ошибка.', en: 'Something went wrong.' },
    cargoGeneral: { uz: 'Umumiy yuk', ru: 'Обычный груз', en: 'General cargo' },
    cargoFurniture: { uz: 'Mebel', ru: 'Мебель', en: 'Furniture' },
    cargoConstruction: { uz: 'Qurilish materiallari', ru: 'Стройматериалы', en: 'Construction materials' },
    cargoPerishable: { uz: 'Oziq-ovqat', ru: 'Продукты', en: 'Food / perishable' },
    cargoEquipment: { uz: 'Uskuna / texnika', ru: 'Оборудование', en: 'Equipment / machinery' },
    amenityRefrigerated: { uz: 'Muzlatgich', ru: 'Холодильник', en: 'Refrigerated' },
    amenitySideRearTent: { uz: 'Yon/orqa tent', ru: 'Боковой/задний тент', en: 'Side/rear tent' },
    amenityLift: { uz: 'Lift', ru: 'Лифт', en: 'Lift' },
    amenityTieDownStraps: { uz: 'Bog\'lash tasmalari', ru: 'Стяжные ремни', en: 'Tie-down straps' },
    statusOpen: { uz: 'Ochiq', ru: 'Открыт', en: 'Open' },
    statusAccepted: { uz: 'Qabul qilindi', ru: 'Принят', en: 'Accepted' },
    statusInTransit: { uz: "Yo'lda", ru: 'В пути', en: 'In transit' },
    statusCompleted: { uz: 'Yetkazildi', ru: 'Доставлен', en: 'Completed' },
    statusCancelled: { uz: 'Bekor qilindi', ru: 'Отменён', en: 'Cancelled' },
    settingsTitle: { uz: 'Sozlamalar', ru: 'Настройки', en: 'Settings' },
    languageSectionLabel: { uz: 'Til', ru: 'Язык', en: 'Language' },
    langUzbek: { uz: "O'zbekcha", ru: 'Узбекский', en: 'Uzbek' },
    langRussian: { uz: 'Ruscha', ru: 'Русский', en: 'Russian' },
    langEnglish: { uz: 'Inglizcha', ru: 'Английский', en: 'English' },
    accountSectionLabel: { uz: 'Hisob', ru: 'Аккаунт', en: 'Account' },
    unlinkAccountButton: {
      uz: "Hisobni Telegram'dan uzish",
      ru: 'Отвязать аккаунт от Telegram',
      en: 'Unlink account from Telegram',
    },
    unlinkConfirmText: {
      uz: "Hisobingizni Telegram'dan uzmoqchimisiz?",
      ru: 'Отвязать аккаунт от Telegram?',
      en: 'Unlink your account from Telegram?',
    },
  };
  function t(key) {
    return (STR[key] && (STR[key][LANG] || STR[key].uz)) || key;
  }

  const CARGO_TYPES = [
    ['general', 'cargoGeneral', '📦'],
    ['furniture', 'cargoFurniture', '🛋️'],
    ['construction', 'cargoConstruction', '🧱'],
    ['perishable', 'cargoPerishable', '🥦'],
    ['equipment', 'cargoEquipment', '⚙️'],
  ];
  // UZS/km, not a flat add-on — see pricingService.FEATURE_SURCHARGES for
  // why (running e.g. refrigeration for a 500km haul costs a lot more
  // than for a 1km hop, so a flat surcharge charged the same either way
  // didn't make sense).
  const FEATURES = [
    ['refrigerated', 'amenityRefrigerated', 1000],
    ['sideRearTent', 'amenitySideRearTent', 500],
    ['lift', 'amenityLift', 700],
    ['tieDownStraps', 'amenityTieDownStraps', 350],
  ];

  const root = document.getElementById('root');
  const state = { token: null, user: null, driverTab: 'nearby' };

  function toast(message, type) {
    haptic(type === 'success' ? 'success' : 'error');
    const icon = type === 'success' ? '✅' : '⚠️';
    const el = document.createElement('div');
    el.className = 'toast';
    el.innerHTML = `<span class="toast-icon">${icon}</span><span>${escapeHtml(message)}</span>`;
    document.body.appendChild(el);
    setTimeout(() => el.remove(), 2800);
  }

  async function api(path, options = {}) {
    const headers = Object.assign(
      { 'Content-Type': 'application/json', 'X-App-Locale': LANG },
      state.token ? { Authorization: `Bearer ${state.token}` } : {},
      options.headers || {}
    );
    let response;
    try {
      response = await fetch(path, Object.assign({}, options, { headers }));
    } catch {
      throw new Error(t('connectionError'));
    }
    const body = await response.json().catch(() => ({}));
    if (!response.ok) {
      throw new Error(body.error || t('genericError'));
    }
    return body;
  }

  function el(html) {
    const div = document.createElement('div');
    div.innerHTML = html.trim();
    return div.firstElementChild;
  }

  function escapeHtml(value) {
    return String(value ?? '').replace(/[&<>"']/g, (ch) => ({
      '&': '&amp;',
      '<': '&lt;',
      '>': '&gt;',
      '"': '&quot;',
      "'": '&#39;',
    }[ch]));
  }

  // ---------- Auth ----------

  async function boot() {
    const initData = tg ? tg.initData : '';
    try {
      const result = await api('/api/telegram-miniapp/auth', {
        method: 'POST',
        body: JSON.stringify({ initData }),
      });
      if (result.linked) {
        state.token = result.token;
        state.user = result.user;
        // The account's stored preference (settable from either the Mini
        // App or the bot's /language command) wins over whatever was
        // guessed/cached locally, so both stay in sync.
        if (result.user.telegramLanguage && result.user.telegramLanguage !== LANG) {
          LANG = result.user.telegramLanguage;
          localStorage.setItem(LANG_STORAGE_KEY, LANG);
        }
        // The bot's "Edit" button on an open shipment (telegramBotHandlers.js
        // sendMyShipments) deep-links here with `?edit=<id>` so tapping it
        // jumps straight into the edit form instead of the shipper's list.
        const editId = new URLSearchParams(window.location.search).get('edit');
        if (editId && result.user.role === 'shipper') {
          try {
            const { listing } = await api(`/api/cargo/${editId}`);
            if (listing.status === 'open') {
              renderLoadFormScreen(listing);
              return;
            }
            toast(t('notEditable'));
          } catch (err) {
            toast(err.message);
          }
        }
        renderHome();
      } else {
        renderLinkScreen();
      }
    } catch (err) {
      renderLinkScreen(err.message);
    }
  }

  function renderLinkScreen(errorMessage) {
    root.innerHTML = '';
    clearBackButton();
    const screen = el(`
      <div class="screen">
        <div class="header">
          <div class="logo-dot"></div><h1>Aligo</h1>
          <button class="icon-btn" id="settings-btn" aria-label="Settings">⚙️</button>
        </div>
        <h2>${t('linkTitle')}</h2>
        <p>${t('linkIntro')}</p>
        <div class="field">
          <label>${t('codeLabel')}</label>
          <input id="code-input" type="text" maxlength="6" autocapitalize="characters" placeholder="ABC123" />
        </div>
        ${errorMessage ? `<p style="color: var(--error)">${escapeHtml(errorMessage)}</p>` : ''}
        <button class="btn btn-primary" id="link-btn">${t('linkButton')}</button>
      </div>
    `);
    root.appendChild(screen);
    screen.querySelector('#settings-btn').addEventListener('click', () => renderSettingsScreen(() => renderLinkScreen(errorMessage)));

    const fallbackBtn = screen.querySelector('#link-btn');

    async function submitLink() {
      const code = screen.querySelector('#code-input').value.trim();
      if (!code) return;
      fallbackBtn.disabled = true;
      if (hasMainButton) tg.MainButton.showProgress();
      try {
        const result = await api('/api/telegram-miniapp/link', {
          method: 'POST',
          body: JSON.stringify({ initData: tg ? tg.initData : '', code }),
        });
        state.token = result.token;
        state.user = result.user;
        haptic('success');
        renderHome();
      } catch (err) {
        haptic('error');
        renderLinkScreen(err.message || t('invalidCode'));
      } finally {
        fallbackBtn.disabled = false;
        if (hasMainButton) tg.MainButton.hideProgress();
      }
    }

    fallbackBtn.addEventListener('click', submitLink);
    if (useMainButton(t('linkButton'), submitLink)) {
      fallbackBtn.hidden = true;
    }
  }

  // ---------- Settings ----------

  const LANGUAGES = [
    ['uz', 'langUzbek'],
    ['ru', 'langRussian'],
    ['en', 'langEnglish'],
  ];

  const LANGUAGE_FLAGS = { uz: '🇺🇿', ru: '🇷🇺', en: '🇬🇧' };

  function renderSettingsScreen(onBack) {
    root.innerHTML = '';
    clearMainButton();
    const screen = el(`
      <div class="screen">
        <div class="back-link" id="back-link">${t('back')}</div>
        <h2>${t('settingsTitle')}</h2>
        <div class="settings-group-label">${t('languageSectionLabel')}</div>
        <div id="lang-list"></div>
        ${
          state.token
            ? `<div class="settings-group-label">${t('accountSectionLabel')}</div>
               <button class="btn btn-danger" id="unlink-btn">${t('unlinkAccountButton')}</button>`
            : ''
        }
      </div>
    `);
    root.appendChild(screen);
    const backLink = screen.querySelector('#back-link');
    backLink.addEventListener('click', onBack);
    if (useBackButton(onBack)) backLink.hidden = true;

    const langList = screen.querySelector('#lang-list');
    function renderLangList() {
      langList.innerHTML = LANGUAGES.map(
        ([code, labelKey]) => `
          <div class="settings-row ${code === LANG ? 'active' : ''}" data-lang="${code}">
            <span class="row-icon">${LANGUAGE_FLAGS[code] || '🌐'}</span>
            <span class="row-label">${t(labelKey)}</span>
            ${code === LANG ? '<span class="row-check">✓</span>' : ''}
          </div>
        `
      ).join('');
      langList.querySelectorAll('[data-lang]').forEach((row) => {
        row.addEventListener('click', async () => {
          const lang = row.dataset.lang;
          if (lang === LANG) return;
          haptic('light');
          LANG = lang;
          localStorage.setItem(LANG_STORAGE_KEY, lang);
          if (state.token) {
            api('/api/telegram-miniapp/language', {
              method: 'PUT',
              body: JSON.stringify({ language: lang }),
            }).catch(() => {});
          }
          renderSettingsScreen(onBack);
        });
      });
    }
    renderLangList();

    const unlinkBtn = screen.querySelector('#unlink-btn');
    if (unlinkBtn) {
      unlinkBtn.addEventListener('click', async () => {
        const confirmed = tg && tg.showConfirm
          ? await new Promise((resolve) => tg.showConfirm(t('unlinkConfirmText'), resolve))
          : window.confirm(t('unlinkConfirmText'));
        if (!confirmed) return;
        unlinkBtn.disabled = true;
        try {
          await api('/api/telegram-miniapp/unlink', { method: 'POST' });
          state.token = null;
          state.user = null;
          renderLinkScreen();
        } catch (err) {
          toast(err.message);
          unlinkBtn.disabled = false;
        }
      });
    }
  }

  // ---------- Home ----------

  function renderHome() {
    if (state.user.role === 'shipper') {
      renderShipperHome();
    } else {
      renderDriverHome();
    }
  }

  function statusPill(status) {
    const key = 'status' + status.replace(/(^|_)([a-z])/g, (_, __, c) => c.toUpperCase());
    return `<span class="pill pill-${status}">${t(key)}</span>`;
  }

  function cargoTypeLabel(key) {
    const found = CARGO_TYPES.find((c) => c[0] === key);
    return found ? t(found[1]) : escapeHtml(key);
  }

  function cargoTypeIcon(key) {
    const found = CARGO_TYPES.find((c) => c[0] === key);
    return found ? found[2] : '📦';
  }

  // "{h}s {m}daq" -> "2s 15daq" — the same simple template substitution
  // approach as the rest of STR, just with placeholders instead of a full
  // ICU MessageFormat (this file has no i18n library to lean on).
  function formatEta(totalMinutes) {
    const minutes = Math.round(totalMinutes);
    const hours = Math.floor(minutes / 60);
    const mins = minutes % 60;
    const template = hours > 0 ? t('etaHoursMinutes') : t('etaMinutesOnly');
    return template.replace('{h}', hours).replace('{m}', mins);
  }

  function listingCard(listing, actionsHtml) {
    const weightLine =
      listing.weightTons != null
        ? `<div class="card-meta">⚖️ ${listing.weightTons} ${t('weightUnit')}</div>`
        : '';
    // The real routed pickup→dropoff distance/duration (Mapbox, computed
    // once on the backend when the listing was created — see
    // cargoListingService.computeRoute), not the driver's current
    // distance to the pickup point.
    const routeLine =
      listing.routeDistanceKm != null && listing.routeDurationMin != null
        ? `<div class="card-meta">🛣️ ${Math.round(listing.routeDistanceKm)} km · ${formatEta(listing.routeDurationMin)}</div>`
        : '';
    // Nothing auto-expires a stale listing server-side — it just stops
    // being offered to drivers past this point (see cargoListingService's
    // isPickupDeadlineExpired) while staying visible here so the shipper
    // can notice and act (edit it, or cancel).
    let deadlineLine = '';
    if (listing.pickupDeadline) {
      const deadline = new Date(listing.pickupDeadline);
      const overdue = listing.status === 'open' && deadline.getTime() < Date.now();
      const formatted = deadline.toLocaleString(LANG, {
        day: 'numeric',
        month: 'short',
        hour: '2-digit',
        minute: '2-digit',
      });
      deadlineLine = `<div class="card-meta${overdue ? ' card-meta-warn' : ''}">⏰ ${overdue ? t('deadlineOverdue') : formatted}</div>`;
    }
    return `
      <div class="card status-${listing.status}" data-id="${listing.id}">
        <div class="card-row">
          <div class="card-title">${cargoTypeIcon(listing.cargoType)} ${cargoTypeLabel(listing.cargoType)}</div>
          ${statusPill(listing.status)}
        </div>
        <div class="card-route">${escapeHtml(listing.pickup.label)} <span class="arrow">→</span> ${escapeHtml(listing.dropoff.label)}</div>
        ${weightLine}
        ${routeLine}
        ${deadlineLine}
        <div class="card-price">${Math.round(listing.price)} so'm</div>
        ${actionsHtml || ''}
      </div>
    `;
  }

  // A driver's saved profile address goes stale the moment they drive
  // away from it, so "nearby loads" prefers their live device GPS —
  // falling back to silence (and the backend's own profile-address
  // fallback, see cargoListingService.listNearby) if permission is denied,
  // unsupported, or just slow to resolve.
  function getDeviceLocation(timeoutMs) {
    return new Promise((resolve) => {
      if (!navigator.geolocation) {
        resolve(null);
        return;
      }
      const timer = setTimeout(() => resolve(null), timeoutMs || 6000);
      navigator.geolocation.getCurrentPosition(
        (pos) => {
          clearTimeout(timer);
          resolve({ lat: pos.coords.latitude, lng: pos.coords.longitude });
        },
        () => {
          clearTimeout(timer);
          resolve(null);
        },
        { enableHighAccuracy: true, timeout: timeoutMs || 6000, maximumAge: 60000 }
      );
    });
  }

  function skeletonCards(count) {
    return Array.from({ length: count || 3 })
      .map(() => '<div class="card skeleton-card"></div>')
      .join('');
  }

  function emptyState(text, icon) {
    return `<div class="empty-state"><div class="empty-icon">${icon || '📭'}</div><div class="empty-text">${escapeHtml(text)}</div></div>`;
  }

  async function renderShipperHome() {
    root.innerHTML = '';
    clearMainButton();
    clearBackButton();
    const screen = el(`
      <div class="screen">
        <div class="header">
          <div class="logo-dot"></div><h1>${t('myShipments')}</h1>
          <button class="icon-btn" id="settings-btn" aria-label="Settings">⚙️</button>
        </div>
        <div id="list-container">${skeletonCards()}</div>
        <button class="fab" id="new-load-fab" aria-label="${t('newLoad')}">+</button>
      </div>
    `);
    root.appendChild(screen);
    screen.querySelector('#new-load-fab').addEventListener('click', () => {
      haptic('light');
      renderLoadFormScreen(null);
    });
    screen.querySelector('#settings-btn').addEventListener('click', () => renderSettingsScreen(renderShipperHome));

    try {
      const { listings } = await api('/api/cargo/mine');
      const container = screen.querySelector('#list-container');
      if (listings.length === 0) {
        container.innerHTML = emptyState(t('noShipments'), '📦');
        return;
      }
      container.innerHTML = listings
        .map((l) =>
          listingCard(
            l,
            l.status === 'open'
              ? `<div class="card-actions">
                   <button class="btn btn-outline btn-small" data-action="edit" data-id="${l.id}">${t('editButton')}</button>
                   <button class="btn btn-danger btn-small" data-action="cancel" data-id="${l.id}">${t('cancel')}</button>
                 </div>`
              : ''
          )
        )
        .join('');
      container.addEventListener('click', async (e) => {
        const editBtn = e.target.closest('[data-action="edit"]');
        if (editBtn) {
          haptic('light');
          const listing = listings.find((l) => String(l.id) === editBtn.dataset.id);
          if (listing) renderLoadFormScreen(listing);
          return;
        }
        const btn = e.target.closest('[data-action="cancel"]');
        if (!btn) return;
        haptic('light');
        btn.disabled = true;
        try {
          await api(`/api/cargo/${btn.dataset.id}/cancel`, { method: 'POST' });
          renderShipperHome();
        } catch (err) {
          toast(err.message);
          btn.disabled = false;
        }
      });
    } catch (err) {
      screen.querySelector('#list-container').innerHTML = emptyState(err.message, '⚠️');
    }
  }

  async function renderDriverHome() {
    root.innerHTML = '';
    clearMainButton();
    clearBackButton();
    const screen = el(`
      <div class="screen">
        <div class="header">
          <div class="logo-dot"></div><h1>Aligo</h1>
          <button class="icon-btn" id="settings-btn" aria-label="Settings">⚙️</button>
        </div>
        <div class="tabs">
          <div class="tab ${state.driverTab === 'nearby' ? 'active' : ''}" data-tab="nearby">${t('nearbyLoads')}</div>
          <div class="tab ${state.driverTab === 'deliveries' ? 'active' : ''}" data-tab="deliveries">${t('myDeliveries')}</div>
        </div>
        <div id="list-container">${skeletonCards()}</div>
      </div>
    `);
    root.appendChild(screen);
    screen.querySelector('#settings-btn').addEventListener('click', () => renderSettingsScreen(renderDriverHome));

    screen.querySelectorAll('.tab').forEach((tabEl) => {
      tabEl.addEventListener('click', () => {
        if (tabEl.dataset.tab === state.driverTab) return;
        haptic('light');
        state.driverTab = tabEl.dataset.tab;
        renderDriverHome();
      });
    });

    const container = screen.querySelector('#list-container');
    try {
      if (state.driverTab === 'nearby') {
        const location = await getDeviceLocation();
        const query = location
          ? `?${new URLSearchParams({ lat: String(location.lat), lng: String(location.lng) })}`
          : '';
        const { listings } = await api(`/api/cargo/nearby${query}`);
        if (listings.length === 0) {
          container.innerHTML = emptyState(t('noOpenLoads'), '🚚');
          return;
        }
        container.innerHTML = listings
          .map((l) =>
            listingCard(
              l,
              `<div class="card-actions"><button class="btn btn-primary btn-small" data-action="accept" data-id="${l.id}">${t('accept')}</button></div>`
            )
          )
          .join('');
      } else {
        const { listings } = await api('/api/cargo/deliveries');
        const active = listings.filter((l) => l.status === 'accepted' || l.status === 'in_transit');
        if (active.length === 0) {
          container.innerHTML = emptyState(t('noDeliveries'), '🚛');
          return;
        }
        container.innerHTML = active
          .map((l) => {
            const actions = [];
            if (l.status === 'accepted') {
              actions.push(`<button class="btn btn-primary btn-small" data-action="pickup" data-id="${l.id}">${t('pickup')}</button>`);
            }
            if (l.status === 'in_transit') {
              actions.push(`<button class="btn btn-primary btn-small" data-action="complete" data-id="${l.id}">${t('complete')}</button>`);
            }
            actions.push(`<button class="btn btn-outline btn-small" data-action="release" data-id="${l.id}">${t('release')}</button>`);
            return listingCard(l, `<div class="card-actions">${actions.join('')}</div>`);
          })
          .join('');
      }

      container.addEventListener('click', async (e) => {
        const btn = e.target.closest('button[data-action]');
        if (!btn) return;
        haptic('light');
        const action = btn.dataset.action;
        btn.disabled = true;
        try {
          await api(`/api/cargo/${btn.dataset.id}/${action}`, { method: 'POST' });
          renderDriverHome();
        } catch (err) {
          toast(err.message);
          btn.disabled = false;
        }
      });
    } catch (err) {
      container.innerHTML = emptyState(err.message, '⚠️');
    }
  }

  // ---------- Post / edit a load (shipper) ----------
  // Shared by both flows: `existingListing` is null when posting a brand
  // new load, or a listing object (from /mine or a single-listing fetch)
  // when editing one already posted — see the `?edit=` deep link in boot()
  // and the "Edit" button in renderShipperHome().

  // `<input type="datetime-local">`'s value format is local wall-clock
  // time with no timezone ("YYYY-MM-DDTHH:mm") — `new Date(iso)` below
  // reads it back the same way in submitForm, so this round-trips without
  // a UTC conversion step either direction.
  function toDatetimeLocalValue(iso) {
    const d = new Date(iso);
    const pad = (n) => String(n).padStart(2, '0');
    return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}T${pad(d.getHours())}:${pad(d.getMinutes())}`;
  }

  function renderLoadFormScreen(existingListing) {
    const isEdit = !!existingListing;
    root.innerHTML = '';
    clearMainButton();
    const points = {
      pickup: isEdit ? { ...existingListing.pickup } : null,
      dropoff: isEdit ? { ...existingListing.dropoff } : null,
    };
    const requiredFeatures = new Set(
      isEdit
        ? FEATURES.filter(([key]) => existingListing.requiredFeatures?.[key]).map(([key]) => key)
        : []
    );

    const screen = el(`
      <div class="screen">
        <div class="back-link" id="back-link">${t('back')}</div>
        <h2>${isEdit ? t('editLoadTitle') : t('postLoadTitle')}</h2>
        <div class="field">
          <label>${t('cargoType')}</label>
          <select id="cargo-type">
            ${CARGO_TYPES.map(
              ([key, labelKey, icon]) =>
                `<option value="${key}" ${isEdit && existingListing.cargoType === key ? 'selected' : ''}>${icon} ${t(labelKey)}</option>`
            ).join('')}
          </select>
        </div>
        <div class="field">
          <label>${t('description')}</label>
          <textarea id="description">${isEdit && existingListing.description ? escapeHtml(existingListing.description) : ''}</textarea>
        </div>
        <div class="field">
          <label>${t('weightLabel')}</label>
          <input id="weight" type="number" inputmode="decimal" step="0.1" min="0" value="${isEdit && existingListing.weightTons != null ? existingListing.weightTons : ''}" />
        </div>
        <div class="field">
          <label>${t('pickupDeadlineLabel')}</label>
          <input id="pickup-deadline" type="datetime-local" min="${toDatetimeLocalValue(new Date().toISOString())}" value="${isEdit && existingListing.pickupDeadline ? toDatetimeLocalValue(existingListing.pickupDeadline) : ''}" />
        </div>
        <div class="field">
          <label>${t('contactPhoneLabel')}</label>
          <input id="contact-phone" type="tel" placeholder="+998 90 123 45 67" value="${
            isEdit
              ? escapeHtml(existingListing.contactPhone || '')
              : escapeHtml(state.user.phoneNumber || '')
          }" />
        </div>
        <div class="field">
          <label>${t('contactPhone2Label')}</label>
          <input id="contact-phone-2" type="tel" placeholder="+998 90 123 45 67" value="${isEdit ? escapeHtml(existingListing.contactPhone2 || '') : ''}" />
        </div>
        <div class="field">
          <label>${t('pickupLabel')}</label>
          <input id="pickup-search" type="text" placeholder="${t('searchAddress')}" value="${isEdit ? escapeHtml(existingListing.pickup.label) : ''}" />
          <div class="suggestions" id="pickup-suggestions" style="display:none"></div>
        </div>
        <div class="field">
          <label>${t('dropoffLabel')}</label>
          <input id="dropoff-search" type="text" placeholder="${t('searchAddress')}" value="${isEdit ? escapeHtml(existingListing.dropoff.label) : ''}" />
          <div class="suggestions" id="dropoff-suggestions" style="display:none"></div>
        </div>
        <h2>${t('specialRequirements')}</h2>
        <div id="features"></div>
        <div class="field">
          <label>${t('priceLabel')}</label>
          <input id="price" type="number" inputmode="numeric" value="${isEdit ? Math.round(existingListing.price) : ''}" />
        </div>
        <button class="btn btn-primary" id="submit-btn">${isEdit ? t('saveChanges') : t('post')}</button>
      </div>
    `);
    root.appendChild(screen);

    const backLink = screen.querySelector('#back-link');
    backLink.addEventListener('click', renderShipperHome);
    if (useBackButton(renderShipperHome)) backLink.hidden = true;

    const featuresContainer = screen.querySelector('#features');
    featuresContainer.innerHTML = FEATURES.map(
      ([key, labelKey, surcharge]) => `
        <label class="checkbox-row">
          <input type="checkbox" data-feature="${key}" ${requiredFeatures.has(key) ? 'checked' : ''} />
          <span>${t(labelKey)}</span>
          <span class="surcharge">+${surcharge} so'm/km</span>
        </label>
      `
    ).join('');
    featuresContainer.addEventListener('change', (e) => {
      const key = e.target.dataset.feature;
      if (!key) return;
      if (e.target.checked) requiredFeatures.add(key);
      else requiredFeatures.delete(key);
      maybeEstimate();
    });

    function setupAddressSearch(inputId, suggestionsId, pointKey) {
      const input = screen.querySelector(`#${inputId}`);
      const suggestions = screen.querySelector(`#${suggestionsId}`);
      let debounceTimer;
      input.addEventListener('input', () => {
        clearTimeout(debounceTimer);
        const query = input.value.trim();
        if (query.length < 3) {
          suggestions.style.display = 'none';
          return;
        }
        debounceTimer = setTimeout(async () => {
          try {
            const res = await fetch(
              `https://api.mapbox.com/geocoding/v5/mapbox.places/${encodeURIComponent(query)}.json?access_token=${MAPBOX_TOKEN}&limit=5`
            );
            const body = await res.json();
            const features = body.features || [];
            suggestions.innerHTML = features
              .map(
                (f, i) =>
                  `<div class="suggestion-item" data-index="${i}">${escapeHtml(f.place_name)}</div>`
              )
              .join('');
            suggestions.style.display = features.length ? 'block' : 'none';
            suggestions.dataset.features = JSON.stringify(
              features.map((f) => ({ label: f.place_name, lat: f.center[1], lng: f.center[0] }))
            );
          } catch {
            suggestions.style.display = 'none';
          }
        }, 350);
      });
      suggestions.addEventListener('click', (e) => {
        const item = e.target.closest('.suggestion-item');
        if (!item) return;
        const candidates = JSON.parse(suggestions.dataset.features || '[]');
        const candidate = candidates[Number(item.dataset.index)];
        if (!candidate) return;
        points[pointKey] = candidate;
        input.value = candidate.label;
        suggestions.style.display = 'none';
        maybeEstimate();
      });
    }
    setupAddressSearch('pickup-search', 'pickup-suggestions', 'pickup');
    setupAddressSearch('dropoff-search', 'dropoff-suggestions', 'dropoff');

    screen.querySelector('#cargo-type').addEventListener('change', maybeEstimate);

    async function maybeEstimate() {
      if (!points.pickup || !points.dropoff) return;
      const cargoType = screen.querySelector('#cargo-type').value;
      const query = new URLSearchParams({
        cargoType,
        pickupLat: String(points.pickup.lat),
        pickupLng: String(points.pickup.lng),
        dropoffLat: String(points.dropoff.lat),
        dropoffLng: String(points.dropoff.lng),
      });
      for (const key of requiredFeatures) query.set(key, 'true');
      try {
        const result = await api(`/api/cargo/estimate?${query.toString()}`);
        screen.querySelector('#price').value = Math.round(result.suggestedPrice);
      } catch {
        // Non-fatal — the shipper can still enter a price manually.
      }
    }

    const fallbackSubmitBtn = screen.querySelector('#submit-btn');

    async function submitForm() {
      if (!points.pickup || !points.dropoff) {
        toast(t('genericError'));
        return;
      }
      const price = Number(screen.querySelector('#price').value);
      if (!price || price <= 0) {
        toast(t('genericError'));
        return;
      }
      const weightInput = screen.querySelector('#weight').value.trim();
      const weightTons = weightInput ? Number(weightInput) : null;
      if (weightInput && (!Number.isFinite(weightTons) || weightTons <= 0)) {
        toast(t('genericError'));
        return;
      }
      const deadlineInput = screen.querySelector('#pickup-deadline').value;
      const pickupDeadline = deadlineInput ? new Date(deadlineInput).toISOString() : null;
      const contactPhone = screen.querySelector('#contact-phone').value.trim() || null;
      const contactPhone2 = screen.querySelector('#contact-phone-2').value.trim() || null;
      fallbackSubmitBtn.disabled = true;
      if (hasMainButton) tg.MainButton.showProgress();
      try {
        await api(isEdit ? `/api/cargo/${existingListing.id}` : '/api/cargo', {
          method: isEdit ? 'PUT' : 'POST',
          body: JSON.stringify({
            cargoType: screen.querySelector('#cargo-type').value,
            description: screen.querySelector('#description').value.trim() || null,
            pickup: points.pickup,
            dropoff: points.dropoff,
            price,
            weightTons,
            pickupDeadline,
            contactPhone,
            contactPhone2,
            requiredFeatures: Object.fromEntries(FEATURES.map(([key]) => [key, requiredFeatures.has(key)])),
          }),
        });
        toast(isEdit ? t('updated') : t('posted'), 'success');
        renderShipperHome();
      } catch (err) {
        toast(err.message);
        fallbackSubmitBtn.disabled = false;
        if (hasMainButton) tg.MainButton.hideProgress();
      }
    }

    fallbackSubmitBtn.addEventListener('click', submitForm);
    if (useMainButton(isEdit ? t('saveChanges') : t('post'), submitForm)) {
      fallbackSubmitBtn.hidden = true;
    }
  }

  boot();
})();
