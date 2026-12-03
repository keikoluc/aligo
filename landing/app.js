// Aligo public landing page — a plain static site (no build step),
// following the same vanilla-JS/no-framework convention as
// backend/miniapp/app.js. Served from a different origin (aligoo.uz)
// than the API (api.aligoo.uz), so unlike the mini app it always uses
// an absolute API_BASE rather than relative fetch paths.
(function () {
  // Defensive cleanup: the Flutter app used to live at "/" and could have
  // left a service worker registered at this scope in a returning
  // visitor's browser (see flutter_service_worker.js in this same
  // folder, which is the primary fix — this just covers any other stale
  // registration at "/" too).
  if ('serviceWorker' in navigator) {
    navigator.serviceWorker.getRegistrations().then((regs) => {
      regs.forEach((reg) => reg.unregister());
    });
  }

  const API_BASE = ['localhost', '127.0.0.1'].includes(location.hostname)
    ? 'http://localhost:4000'
    : 'https://api.aligoo.uz';

  // Same public token already shipped in the Flutter app
  // (lib/core/config/app_config.dart) and the Telegram Mini App
  // (backend/miniapp/app.js) — safe for client-side use.
  const MAPBOX_TOKEN =
    'pk.eyJ1Ijoia2Vpa29sdWMiLCJhIjoiY21yNzNmcnN2MHlrMzJ5cXJsbzI5dG1ubSJ9.IUM29uRGwwPtb3m2jZKjoQ';

  const LANG_STORAGE_KEY = 'aligo_landing_lang';

  function detectLocale() {
    const nav = (navigator.language || 'uz').slice(0, 2);
    return nav === 'ru' ? 'ru' : nav === 'en' ? 'en' : 'uz';
  }
  const storage = {
    get(key) {
      try { return localStorage.getItem(key); } catch { return null; }
    },
    set(key, value) {
      try { localStorage.setItem(key, value); } catch { /* storage disabled */ }
    },
  };
  let LANG = storage.get(LANG_STORAGE_KEY) || detectLocale();

  const STR = {
    navAbout: { uz: 'Biz haqimizda', ru: 'О нас', en: 'About us' },
    navFeatures: { uz: 'Imkoniyatlar', ru: 'Возможности', en: 'Features' },
    navHow: { uz: 'Qanday ishlaydi', ru: 'Как это работает', en: 'How it works' },
    navCalculator: { uz: 'Narxni hisoblash', ru: 'Расчёт стоимости', en: 'Calculate price' },
    navContact: { uz: 'Aloqa', ru: 'Контакты', en: 'Contact' },
    getStarted: { uz: 'Bepul boshlash', ru: 'Начать бесплатно', en: 'Get started free' },
    loginBtn: { uz: 'Kirish', ru: 'Войти', en: 'Sign in' },
    heroEyebrow: {
      uz: 'Aqlli moslashtirish platformasi',
      ru: 'Платформа умного подбора',
      en: 'Intelligent matching platform',
    },
    heroTitle: {
      uz: 'Aligo – yangi davr logistikasi',
      ru: 'Aligo — логистика нового поколения',
      en: 'Aligo — logistics for a new era',
    },
    heroSubtitle: {
      uz: "Siz qidirmaysiz — ALIGO mos yuk yoki haydovchini o'zi topib beradi, so'ng yetkazib berishni oxirigacha kuzatadi.",
      ru: 'Вам не нужно искать — ALIGO сам подбирает подходящий груз или водителя и отслеживает доставку до конца.',
      en: "You don't search — ALIGO automatically finds the right match and tracks the delivery all the way through.",
    },
    heroCtaSecondary: { uz: 'Hisobga kirish', ru: 'Войти в аккаунт', en: 'Sign in' },
    heroStat1Value: { uz: "0%", ru: '0%', en: '0%' },
    heroStat1Label: { uz: 'Komissiya', ru: 'Комиссия', en: 'Commission' },
    heroStat2Value: { uz: '24/7', ru: '24/7', en: '24/7' },
    heroStat2Label: { uz: 'Jonli kuzatuv', ru: 'Отслеживание', en: 'Live tracking' },
    heroStat3Value: { uz: '100%', ru: '100%', en: '100%' },
    heroStat3Label: { uz: 'Shaffof narx', ru: 'Прозрачная цена', en: 'Transparent pricing' },
    heroFloatingBadge: { uz: 'Jonli kuzatuv', ru: 'В реальном времени', en: 'Live tracking' },
    heroMatchBadge: {
      uz: 'Mos haydovchi topildi',
      ru: 'Подходящий водитель найден',
      en: 'Matching driver found',
    },
    heroFloatingCardTitle: { uz: 'Yetkazib berildi', ru: 'Доставлено', en: 'Delivered' },
    heroFloatingCardBody: { uz: '12 daqiqada', ru: 'за 12 минут', en: 'in 12 minutes' },
    aboutTitle: { uz: 'Biz haqimizda', ru: 'О нас', en: 'About us' },
    aboutSubtitle: {
      uz: "Aligo — jo'natuvchilar va haydovchilarni bog'laydigan yuk tashish platformasi.",
      ru: 'Aligo — платформа грузоперевозок, соединяющая отправителей и водителей.',
      en: 'Aligo is a cargo-shipping platform connecting shippers and drivers.',
    },
    featuresTitle: { uz: 'Imkoniyatlar', ru: 'Возможности', en: 'Features' },
    featuresSubtitle: {
      uz: 'Aligo har bir yetkazib berishni xavfsiz va shaffof qiladi.',
      ru: 'Aligo делает каждую доставку безопасной и прозрачной.',
      en: 'Aligo makes every delivery safe and transparent.',
    },
    feature1Title: { uz: 'Mos haydovchi tanlanadi', ru: 'Подходящий водитель', en: 'Matching drivers only' },
    feature1Body: {
      uz: "Yukni turi va manzillari bilan joylang — kerakli uskunaga (muzlatgich, tent, lift, bog'lash tasmalari) ega haydovchilargina uni qabul qila oladi.",
      ru: 'Разместите груз с типом и адресами — принять его смогут только водители с нужным оборудованием (холодильник, тент, лифт, стяжные ремни).',
      en: 'Post your load with its type and addresses — only drivers whose vehicle has the required equipment (refrigeration, tent, lift, tie-down straps) can accept it.',
    },
    feature2Title: { uz: 'Jonli kuzatuv', ru: 'Живое отслеживание', en: 'Live tracking' },
    feature2Body: {
      uz: "Yuklash va yetkazib berish davomida haydovchining joylashuvi real vaqtda xaritada ko'rsatiladi.",
      ru: 'Во время погрузки и доставки местоположение водителя показывается на карте в реальном времени.',
      en: "During pickup and delivery, the driver's location shows on the map in real time.",
    },
    feature3Title: { uz: 'Shaffof narxlash', ru: 'Прозрачные цены', en: 'Transparent pricing' },
    feature3Body: {
      uz: "Masofa va yuk turiga qarab taxminiy narx avtomatik hisoblanadi — qo'shimcha xizmatlar narxi ham oldindan ko'rinadi.",
      ru: 'Ориентировочная цена рассчитывается автоматически по расстоянию и типу груза — стоимость доп. услуг видна заранее.',
      en: 'An estimated price is calculated automatically from distance and cargo type — extra-service surcharges are shown upfront too.',
    },
    feature4Title: { uz: 'Baholash tizimi', ru: 'Система оценок', en: 'Ratings' },
    feature4Body: {
      uz: "Yetkazib berish tugagach, jo'natuvchi va haydovchi bir-birini baholaydi.",
      ru: 'После завершения доставки отправитель и водитель оценивают друг друга.',
      en: 'After delivery, the shipper and driver rate each other.',
    },
    howTitle: { uz: 'Qanday ishlaydi', ru: 'Как это работает', en: 'How it works' },
    step1Title: { uz: 'Yuk joylang', ru: 'Разместите груз', en: 'Post a load' },
    step1Body: {
      uz: 'Manzil, yuk turi va narxni kiriting.',
      ru: 'Укажите адрес, тип груза и цену.',
      en: 'Enter the addresses, cargo type, and price.',
    },
    step2Title: { uz: 'Haydovchi qabul qiladi', ru: 'Водитель принимает', en: 'A driver accepts' },
    step2Body: {
      uz: 'Mos transportga ega haydovchi yukni qabul qiladi.',
      ru: 'Водитель с подходящим транспортом принимает заказ.',
      en: 'A driver with a matching vehicle accepts the load.',
    },
    step3Title: { uz: 'Jonli kuzating', ru: 'Следите в реальном времени', en: 'Track it live' },
    step3Body: {
      uz: 'Yuklash va yetkazib berish jarayonini xaritada kuzating.',
      ru: 'Следите за погрузкой и доставкой на карте.',
      en: 'Watch pickup and delivery progress on the map.',
    },
    step4Title: { uz: 'Baholang', ru: 'Оцените', en: 'Rate it' },
    step4Body: {
      uz: 'Yetkazib berilgach, tajribangizni baholang.',
      ru: 'После доставки оцените свой опыт.',
      en: 'Once delivered, rate your experience.',
    },
    calcTitle: { uz: 'Narxni hisoblash', ru: 'Расчёт стоимости', en: 'Calculate price' },
    calcSubtitle: {
      uz: 'Taxminiy narxni bilish uchun manzillar va yuk turini tanlang.',
      ru: 'Выберите адреса и тип груза, чтобы узнать ориентировочную цену.',
      en: 'Pick the addresses and cargo type to see an estimated price.',
    },
    pickupLabel: { uz: 'Qayerdan', ru: 'Откуда', en: 'Pickup' },
    dropoffLabel: { uz: 'Qayerga', ru: 'Куда', en: 'Dropoff' },
    searchAddress: { uz: 'Manzil qidirish...', ru: 'Поиск адреса...', en: 'Search address...' },
    cargoType: { uz: 'Yuk turi', ru: 'Тип груза', en: 'Cargo type' },
    specialRequirements: { uz: "Qo'shimcha talablar", ru: 'Доп. требования', en: 'Special requirements' },
    calcButton: { uz: 'Hisoblash', ru: 'Рассчитать', en: 'Calculate' },
    calcDistance: { uz: 'Masofa', ru: 'Расстояние', en: 'Distance' },
    calcDuration: { uz: 'Taxminiy vaqt', ru: 'Ориент. время', en: 'Estimated time' },
    calcPrice: { uz: 'Taxminiy narx', ru: 'Ориент. цена', en: 'Estimated price' },
    calcNote: {
      uz: "Bu taxminiy narx. Ilovada yuk joylaganda narxni o'zingiz belgilashingiz mumkin.",
      ru: 'Это ориентировочная цена. При размещении груза в приложении вы можете указать свою цену.',
      en: 'This is only an estimate — you can still set your own price when posting the load in the app.',
    },
    unitKm: { uz: 'km', ru: 'км', en: 'km' },
    unitMin: { uz: 'daqiqa', ru: 'мин', en: 'min' },
    unitHour: { uz: 'soat', ru: 'ч', en: 'h' },
    currency: { uz: "so'm", ru: 'сум', en: 'UZS' },
    calcFillFields: {
      uz: 'Ikkala manzilni ham tanlang.',
      ru: 'Выберите оба адреса.',
      en: 'Choose both addresses.',
    },
    calcGenericError: {
      uz: 'Narxni hisoblab bo\'lmadi. Birozdan so\'ng qayta urinib ko\'ring.',
      ru: 'Не удалось рассчитать цену. Повторите попытку позже.',
      en: 'Could not calculate a price. Please try again shortly.',
    },
    downloadTitle: { uz: 'Aligo bilan bugun boshlang', ru: 'Начните работать с Aligo сегодня', en: 'Start with Aligo today' },
    downloadBody: {
      uz: "Hech narsa o'rnatish shart emas — Aligo to'g'ridan-to'g'ri brauzerda ishlaydi, telefonda ham, kompyuterda ham.",
      ru: 'Ничего устанавливать не нужно — Aligo работает прямо в браузере, на телефоне и на компьютере.',
      en: 'Nothing to install — Aligo runs right in your browser, on your phone or your computer.',
    },
    downloadFeature1: { uz: "Ro'yxatdan o'tish bepul", ru: 'Бесплатная регистрация', en: 'Free to sign up' },
    downloadFeature2: { uz: 'Komissiyasiz', ru: 'Без комиссии', en: 'Commission-free' },
    downloadFeature3: { uz: 'Jonli kuzatuv real vaqtda', ru: 'Отслеживание в реальном времени', en: 'Real-time live tracking' },
    contactTitle: { uz: 'Aloqa', ru: 'Контакты', en: 'Contact' },
    allRightsReserved: {
      uz: 'Barcha huquqlar himoyalangan.',
      ru: 'Все права защищены.',
      en: 'All rights reserved.',
    },
    // Cargo types / features — kept identical to backend/miniapp/app.js
    // so the calculator matches what a shipper sees in the real app.
    cargoGeneral: { uz: 'Umumiy yuk', ru: 'Обычный груз', en: 'General cargo' },
    cargoFurniture: { uz: 'Mebel', ru: 'Мебель', en: 'Furniture' },
    cargoConstruction: { uz: 'Qurilish materiallari', ru: 'Стройматериалы', en: 'Construction materials' },
    cargoPerishable: { uz: 'Oziq-ovqat', ru: 'Продукты', en: 'Food / perishable' },
    cargoEquipment: { uz: 'Uskuna / texnika', ru: 'Оборудование', en: 'Equipment / machinery' },
    amenityRefrigerated: { uz: 'Muzlatgich', ru: 'Холодильник', en: 'Refrigerated' },
    amenitySideRearTent: { uz: 'Yon/orqa tent', ru: 'Боковой/задний тент', en: 'Side/rear tent' },
    amenityLift: { uz: 'Lift', ru: 'Лифт', en: 'Lift' },
    amenityTieDownStraps: { uz: "Bog'lash tasmalari", ru: 'Стяжные ремни', en: 'Tie-down straps' },
    themeToggleLabel: { uz: "Ko'rinish", ru: 'Тема', en: 'Theme' },
    themeLightLabel: { uz: "Yorug' rejim", ru: 'Светлая тема', en: 'Light mode' },
    themeDarkLabel: { uz: "Qorong'i rejim", ru: 'Тёмная тема', en: 'Dark mode' },
  };

  function escapeHtml(value) {
    return String(value).replace(/[&<>"']/g, (c) => ({
      '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;',
    })[c]);
  }

  function t(key) {
    return (STR[key] && (STR[key][LANG] || STR[key].uz)) || key;
  }

  const CARGO_TYPES = [
    ['general', 'cargoGeneral'],
    ['furniture', 'cargoFurniture'],
    ['construction', 'cargoConstruction'],
    ['perishable', 'cargoPerishable'],
    ['equipment', 'cargoEquipment'],
  ];
  const FEATURES = [
    ['refrigerated', 'amenityRefrigerated', 15000],
    ['sideRearTent', 'amenitySideRearTent', 8000],
    ['lift', 'amenityLift', 10000],
    ['tieDownStraps', 'amenityTieDownStraps', 5000],
  ];

  function applyTranslations() {
    document.documentElement.lang = LANG;
    document.querySelectorAll('[data-i18n]').forEach((el) => {
      el.textContent = t(el.dataset.i18n);
    });
    document.querySelectorAll('[data-i18n-placeholder]').forEach((el) => {
      el.placeholder = t(el.dataset.i18nPlaceholder);
    });
    document.getElementById('lang-toggle').textContent = LANG.toUpperCase();
    renderCargoTypeOptions();
    renderFeatureCheckboxes();
    // The theme toggle's aria-label is composed from two translated
    // strings rather than a single data-i18n attribute — refresh it too.
    applyTheme();
  }

  function renderCargoTypeOptions() {
    const select = document.getElementById('cargo-type');
    const previous = select.value;
    select.innerHTML = CARGO_TYPES.map(
      ([key, labelKey]) => `<option value="${key}">${t(labelKey)}</option>`
    ).join('');
    if (previous) select.value = previous;
  }

  function renderFeatureCheckboxes() {
    const container = document.getElementById('features');
    const checked = new Set(
      Array.from(container.querySelectorAll('input:checked')).map((el) => el.dataset.feature)
    );
    container.innerHTML = FEATURES.map(
      ([key, labelKey, surcharge]) => `
        <label class="checkbox-row">
          <input type="checkbox" data-feature="${key}" ${checked.has(key) ? 'checked' : ''} />
          <span>${t(labelKey)}</span>
          <span class="surcharge">+${surcharge.toLocaleString('uz-UZ')} ${t('currency')}</span>
        </label>
      `
    ).join('');
  }

  // ---------- Language toggle ----------

  const LANG_CYCLE = ['uz', 'ru', 'en'];
  document.getElementById('lang-toggle').addEventListener('click', () => {
    const next = LANG_CYCLE[(LANG_CYCLE.indexOf(LANG) + 1) % LANG_CYCLE.length];
    LANG = next;
    storage.set(LANG_STORAGE_KEY, next);
    applyTranslations();
  });

  // ---------- Theme (light / dark) ----------
  // Just two states, not three — a first-time visitor gets whichever
  // matches their OS preference (via the media query in style.css, no
  // JS needed for that part), and the toggle only ever switches
  // between light and dark from then on. Once they've clicked it once,
  // that explicit choice is what's persisted and reapplied on return
  // visits (see the inline <script> in <head>, which avoids a flash of
  // the wrong theme for that case).

  const THEME_STORAGE_KEY = 'aligo_landing_theme';
  const THEME_ICONS = { light: '☀️', dark: '🌙' };
  const systemPrefersDark = () =>
    window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches;

  // The stored value if the user has explicitly chosen one, otherwise
  // null — in which case the OS preference decides, live, without ever
  // being written to storage until they actually pick a side.
  let explicitTheme = storage.get(THEME_STORAGE_KEY);
  const currentTheme = () => explicitTheme || (systemPrefersDark() ? 'dark' : 'light');

  function applyTheme() {
    if (explicitTheme) {
      document.documentElement.setAttribute('data-theme', explicitTheme);
    } else {
      document.documentElement.removeAttribute('data-theme');
    }
    const theme = currentTheme();
    const modeLabel = t(`theme${theme[0].toUpperCase()}${theme.slice(1)}Label`);
    document.querySelectorAll('.theme-toggle').forEach((btn) => {
      btn.querySelector('.theme-icon').textContent = THEME_ICONS[theme];
      btn.setAttribute('aria-label', `${t('themeToggleLabel')}: ${modeLabel}`);
    });
  }
  applyTheme();

  document.querySelectorAll('.theme-toggle').forEach((btn) => {
    btn.addEventListener('click', () => {
      explicitTheme = currentTheme() === 'dark' ? 'light' : 'dark';
      storage.set(THEME_STORAGE_KEY, explicitTheme);
      applyTheme();
      document.getElementById('site-nav').classList.remove('open');
    });
  });

  // ---------- Mobile nav ----------

  const navBurger = document.getElementById('nav-burger');
  navBurger.addEventListener('click', () => {
    const open = document.getElementById('site-nav').classList.toggle('open');
    navBurger.setAttribute('aria-expanded', String(open));
  });
  document.getElementById('site-nav').addEventListener('click', (e) => {
    if (e.target.tagName === 'A') {
      document.getElementById('site-nav').classList.remove('open');
      navBurger.setAttribute('aria-expanded', 'false');
    }
  });

  // ---------- Address search (Mapbox Geocoding) ----------
  // Same pattern as backend/miniapp/app.js's setupAddressSearch.

  const points = { pickup: null, dropoff: null };

  function setupAddressSearch(inputId, suggestionsId, pointKey) {
    const input = document.getElementById(inputId);
    const suggestions = document.getElementById(suggestionsId);
    let debounceTimer;
    input.addEventListener('input', () => {
      clearTimeout(debounceTimer);
      points[pointKey] = null;
      const query = input.value.trim();
      if (query.length < 3) {
        suggestions.hidden = true;
        return;
      }
      debounceTimer = setTimeout(async () => {
        try {
          const res = await fetch(
            `https://api.mapbox.com/geocoding/v5/mapbox.places/${encodeURIComponent(query)}.json?access_token=${MAPBOX_TOKEN}&limit=5&country=uz`
          );
          const body = await res.json();
          const features = body.features || [];
          suggestions.innerHTML = features
            .map((f, i) => `<div class="suggestion-item" data-index="${i}">${escapeHtml(f.place_name)}</div>`)
            .join('');
          suggestions.hidden = features.length === 0;
          suggestions.dataset.features = JSON.stringify(
            features.map((f) => ({ label: f.place_name, lat: f.center[1], lng: f.center[0] }))
          );
        } catch {
          suggestions.hidden = true;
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
      suggestions.hidden = true;
    });
    document.addEventListener('click', (e) => {
      if (!suggestions.contains(e.target) && e.target !== input) suggestions.hidden = true;
    });
  }
  setupAddressSearch('pickup-search', 'pickup-suggestions', 'pickup');
  setupAddressSearch('dropoff-search', 'dropoff-suggestions', 'dropoff');

  // ---------- Calculator ----------

  // A Tashkent→Termez trip is ~700 min — "11 soat 40 daqiqa" reads far
  // better than "700 min".
  function formatDuration(totalMinutes) {
    const minutes = Math.max(1, Math.round(totalMinutes));
    const hours = Math.floor(minutes / 60);
    const rest = minutes % 60;
    if (hours === 0) return `${minutes} ${t('unitMin')}`;
    return rest === 0
      ? `${hours} ${t('unitHour')}`
      : `${hours} ${t('unitHour')} ${rest} ${t('unitMin')}`;
  }

  document.getElementById('calc-btn').addEventListener('click', async () => {
    const errorEl = document.getElementById('calc-error');
    const resultEl = document.getElementById('calc-result');
    errorEl.hidden = true;
    resultEl.hidden = true;

    if (!points.pickup || !points.dropoff) {
      errorEl.textContent = t('calcFillFields');
      errorEl.hidden = false;
      return;
    }

    const cargoType = document.getElementById('cargo-type').value;
    const requiredFeatures = Array.from(
      document.querySelectorAll('#features input:checked')
    ).map((el) => el.dataset.feature);

    const query = new URLSearchParams({
      cargoType,
      pickupLat: String(points.pickup.lat),
      pickupLng: String(points.pickup.lng),
      dropoffLat: String(points.dropoff.lat),
      dropoffLng: String(points.dropoff.lng),
    });
    for (const key of requiredFeatures) query.set(key, 'true');

    const btn = document.getElementById('calc-btn');
    btn.disabled = true;
    try {
      const res = await fetch(`${API_BASE}/api/cargo/public-estimate?${query.toString()}`, {
        headers: { 'X-App-Locale': LANG },
      });
      const body = await res.json().catch(() => ({}));
      if (!res.ok) throw new Error(body.error || t('calcGenericError'));

      document.getElementById('calc-distance').textContent =
        `${body.distanceKm.toFixed(1)} ${t('unitKm')}`;
      document.getElementById('calc-duration').textContent = formatDuration(body.durationMin);
      document.getElementById('calc-price').textContent =
        `${Math.round(body.suggestedPrice).toLocaleString('uz-UZ')} ${t('currency')}`;
      resultEl.hidden = false;
    } catch (err) {
      errorEl.textContent = err.message || t('calcGenericError');
      errorEl.hidden = false;
    } finally {
      btn.disabled = false;
    }
  });

  // ---------- Hero tracking video ----------
  // Autoplay is opt-in via JS rather than the HTML attribute, so a
  // prefers-reduced-motion visitor gets the first frame as a static
  // image instead of a looping video they never asked to see move.
  const heroVideo = document.getElementById('hero-video');
  if (heroVideo && !(window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches)) {
    heroVideo.play().catch(() => {
      // Autoplay can be blocked by the browser (e.g. low-power mode) —
      // the gradient background behind the video still reads fine as
      // a static placeholder either way, so there's nothing to recover.
    });
  }

  // ---------- Scroll reveal ----------
  // Subtle fade/slide-in the first time each .reveal element enters the
  // viewport — CSS handles the actual transition (and disables itself
  // under prefers-reduced-motion), this just toggles the class once.

  if ('IntersectionObserver' in window) {
    const observer = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          if (entry.isIntersecting) {
            entry.target.classList.add('is-visible');
            observer.unobserve(entry.target);
          }
        });
      },
      { threshold: 0.15 }
    );
    document.querySelectorAll('.reveal').forEach((el) => observer.observe(el));
  } else {
    document.querySelectorAll('.reveal').forEach((el) => el.classList.add('is-visible'));
  }

  // ---------- Boot ----------

  document.getElementById('footer-year').textContent = String(new Date().getFullYear());
  applyTranslations();
})();
