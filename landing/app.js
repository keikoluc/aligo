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
  let LANG = localStorage.getItem(LANG_STORAGE_KEY) || detectLocale();

  const STR = {
    navAbout: { uz: 'Biz haqimizda', ru: 'О нас', en: 'About us' },
    navFeatures: { uz: 'Imkoniyatlar', ru: 'Возможности', en: 'Features' },
    navHow: { uz: 'Qanday ishlaydi', ru: 'Как это работает', en: 'How it works' },
    navCalculator: { uz: 'Narxni hisoblash', ru: 'Расчёт стоимости', en: 'Calculate price' },
    navContact: { uz: 'Aloqa', ru: 'Контакты', en: 'Contact' },
    downloadApk: { uz: 'APK yuklab olish', ru: 'Скачать APK', en: 'Download APK' },
    loginBtn: { uz: 'Kirish', ru: 'Войти', en: 'Sign in' },
    heroEyebrow: {
      uz: 'Yuk tashish platformasi',
      ru: 'Платформа грузоперевозок',
      en: 'Freight platform',
    },
    heroTitle: {
      uz: 'Aligoo – yangi davr logistikasi',
      ru: 'Aligoo — логистика нового поколения',
      en: 'Aligoo — logistics for a new era',
    },
    heroSubtitle: {
      uz: "Komissiyasiz, bepul yuk beruvchi va haydovchilarni bog'laydigan onlayn platforma.",
      ru: 'Бесплатная онлайн-платформа без комиссии, объединяющая грузоотправителей и водителей.',
      en: 'A free, commission-free online platform connecting shippers and drivers.',
    },
    heroCtaSecondary: { uz: 'Hisobga kirish', ru: 'Войти в аккаунт', en: 'Sign in' },
    heroStat1Value: { uz: "0%", ru: '0%', en: '0%' },
    heroStat1Label: { uz: 'Komissiya', ru: 'Комиссия', en: 'Commission' },
    heroStat2Value: { uz: '24/7', ru: '24/7', en: '24/7' },
    heroStat2Label: { uz: 'Jonli kuzatuv', ru: 'Отслеживание', en: 'Live tracking' },
    heroStat3Value: { uz: '100%', ru: '100%', en: '100%' },
    heroStat3Label: { uz: 'Shaffof narx', ru: 'Прозрачная цена', en: 'Transparent pricing' },
    heroFloatingBadge: { uz: 'Jonli kuzatuv', ru: 'В реальном времени', en: 'Live tracking' },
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
    downloadTitle: { uz: 'Aligo ilovasini yuklab oling', ru: 'Скачайте приложение Aligo', en: 'Download the Aligo app' },
    downloadBody: {
      uz: 'Android uchun (arm64 qurilmalar, 2018-yildan keyingi deyarli barcha telefonlar).',
      ru: 'Для Android (устройства arm64 — почти все телефоны после 2018 года).',
      en: 'For Android (arm64 devices — nearly every phone since 2018).',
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
    // Login modal — mirrors lib/screens/auth/{login,otp}_screen.dart's
    // copy/tone so it feels consistent with the app.
    loginWelcomeTitle: { uz: "Kirish yoki ro'yxatdan o'tish", ru: 'Войти или зарегистрироваться', en: 'Log in or sign up' },
    loginWelcomeSubtitle: {
      uz: "Email manzilingizni kiriting — davomini o'zimiz hal qilamiz.",
      ru: 'Введите email — остальное сделаем мы.',
      en: "Enter your email — we'll handle the rest.",
    },
    loginEmailHint: {
      uz: "Hisobingiz mavjud bo'lsa, tizimga kirasiz.\nMavjud bo'lmasa, yangi hisob yaratish jarayoni boshlanadi.",
      ru: 'Если аккаунт уже есть — вы войдёте в систему.\nЕсли нет — начнётся процесс создания нового аккаунта.',
      en: "If you already have an account, you'll be signed in.\nIf not, we'll start creating a new one.",
    },
    loginFootnote: {
      uz: 'Yangi foydalanuvchimisiz? Xavotir olmang — hisobingiz shu email orqali avtomatik yaratiladi.',
      ru: 'Впервые здесь? Не волнуйтесь — аккаунт будет создан автоматически через этот же email.',
      en: "First time here? No worries — your account is created automatically with the same email.",
    },
    emailLabel: { uz: 'Email manzil', ru: 'Email адрес', en: 'Email address' },
    fullNameLabel: { uz: "To'liq ism", ru: 'Полное имя', en: 'Full name' },
    fullNamePlaceholder: { uz: 'Jasur Karimov', ru: 'Жасур Каримов', en: 'Jasur Karimov' },
    continueWithEmail: { uz: 'Email orqali davom etish', ru: 'Продолжить через email', en: 'Continue with email' },
    otpTitle: { uz: 'Emailingizni tasdiqlang', ru: 'Подтвердите email', en: 'Verify your email' },
    otpSubtitle: {
      uz: '{email} manziliga 6 xonali tasdiqlash kodi yuborildi.',
      ru: 'На {email} отправлен 6-значный код подтверждения.',
      en: 'We emailed a 6-digit verification code to {email}.',
    },
    codeLabel: { uz: 'Kod', ru: 'Код', en: 'Code' },
    verifyAndContinue: { uz: 'Tasdiqlash va davom etish', ru: 'Подтвердить и продолжить', en: 'Verify & continue' },
    resendCode: { uz: 'Kod kelmadimi? Qayta yuborish', ru: 'Не пришёл код? Отправить снова', en: "Didn't get a code? Resend" },
    resendSending: { uz: 'Yuborilmoqda...', ru: 'Отправка...', en: 'Sending...' },
    resendSent: { uz: 'Yangi kod yuborildi.', ru: 'Новый код отправлен.', en: 'A new code has been sent.' },
    loginSuccessTitle: { uz: 'Kirdingiz!', ru: 'Вы вошли!', en: "You're in!" },
    loginSuccessBody: {
      uz: 'Endi Aligo ilovasida davom eting.',
      ru: 'Теперь продолжите в приложении Aligo.',
      en: 'Now continue in the Aligo app.',
    },
    openAppButton: { uz: 'Ilovaga o\'tish', ru: 'Перейти в приложение', en: 'Open the app' },
    loginEmailRequired: {
      uz: "To'g'ri email manzil kiriting.",
      ru: 'Введите корректный email.',
      en: 'Enter a valid email address.',
    },
    registerTitle: { uz: 'Deyarli tayyor', ru: 'Почти готово', en: 'Almost there' },
    registerSubtitle: {
      uz: "Hisobingizni yaratish uchun ma'lumotlaringizni to'ldiring.",
      ru: 'Заполните данные, чтобы создать аккаунт.',
      en: 'Fill in your details to create your account.',
    },
    roleLabel: { uz: 'Siz kimsiz?', ru: 'Кто вы?', en: 'Who are you?' },
    roleShipperTitle: { uz: "Yuk jo'natuvchi", ru: 'Отправитель груза', en: 'Shipper' },
    roleShipperSubtitle: { uz: 'Yuk yuboraman', ru: 'Отправляю грузы', en: 'I send cargo' },
    roleDriverTitle: { uz: 'Yuk tashuvchi', ru: 'Перевозчик', en: 'Carrier' },
    roleDriverSubtitle: { uz: 'Yuk tashiyman', ru: 'Перевожу грузы', en: 'I carry cargo' },
    createAccount: { uz: 'Hisob yaratish', ru: 'Создать аккаунт', en: 'Create account' },
    registerNameRequired: {
      uz: "To'liq ismingizni kiriting.",
      ru: 'Введите ваше полное имя.',
      en: 'Enter your full name.',
    },
    registerRoleRequired: {
      uz: 'Rolni tanlang.',
      ru: 'Выберите роль.',
      en: 'Select a role.',
    },
  };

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
    // otpSubtitle has a {email} placeholder the generic data-i18n loop
    // above can't fill in — re-render it with the email already in
    // progress, if the login modal is mid-flow when the language changes.
    if (typeof loginEmail !== 'undefined' && loginEmail) updateOtpSubtitle();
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
          <span class="surcharge">+${surcharge.toLocaleString('uz-UZ')} so'm</span>
        </label>
      `
    ).join('');
  }

  // ---------- Language toggle ----------

  const LANG_CYCLE = ['uz', 'ru', 'en'];
  document.getElementById('lang-toggle').addEventListener('click', () => {
    const next = LANG_CYCLE[(LANG_CYCLE.indexOf(LANG) + 1) % LANG_CYCLE.length];
    LANG = next;
    localStorage.setItem(LANG_STORAGE_KEY, next);
    applyTranslations();
  });

  // ---------- Mobile nav ----------

  document.getElementById('nav-burger').addEventListener('click', () => {
    document.getElementById('site-nav').classList.toggle('open');
  });
  document.getElementById('site-nav').addEventListener('click', (e) => {
    if (e.target.tagName === 'A') document.getElementById('site-nav').classList.remove('open');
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
            .map((f, i) => `<div class="suggestion-item" data-index="${i}">${f.place_name}</div>`)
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

      document.getElementById('calc-distance').textContent = `${body.distanceKm.toFixed(1)} km`;
      document.getElementById('calc-duration').textContent = `${Math.round(body.durationMin)} min`;
      document.getElementById('calc-price').textContent =
        `${Math.round(body.suggestedPrice).toLocaleString('uz-UZ')} so'm`;
      resultEl.hidden = false;
    } catch (err) {
      errorEl.textContent = err.message || t('calcGenericError');
      errorEl.hidden = false;
    } finally {
      btn.disabled = false;
    }
  });

  // ---------- Login / register modal ----------
  // Email → code → (new accounts only) registration, same as
  // POST /api/auth/otp/send + /otp/verify + /auth/register used by the
  // Flutter app and the Telegram Mini App — this modal is just a third
  // client for the same backend endpoints, not a separate auth system.
  // otp/verify never creates an account by itself: it returns
  // needsRegistration:true + a short-lived registrationToken for emails
  // with no account yet, so a returning user is never asked for a name.

  const overlay = document.getElementById('login-overlay');
  const stepEmail = document.getElementById('step-email');
  const stepOtp = document.getElementById('step-otp');
  const stepRegister = document.getElementById('step-register');
  const stepSuccess = document.getElementById('step-success');
  let loginEmail = '';
  let registrationToken = '';
  let selectedRole = '';

  function showStep(step) {
    stepEmail.hidden = step !== 'email';
    stepOtp.hidden = step !== 'otp';
    stepRegister.hidden = step !== 'register';
    stepSuccess.hidden = step !== 'success';
  }

  function updateOtpSubtitle() {
    document.getElementById('otp-subtitle').textContent = t('otpSubtitle').replace('{email}', loginEmail);
  }

  function openLoginModal() {
    overlay.hidden = false;
    showStep('email');
    document.getElementById('login-email-error').hidden = true;
    document.getElementById('login-otp-error').hidden = true;
    document.getElementById('register-error').hidden = true;
    document.getElementById('register-fullname').value = '';
    registrationToken = '';
    selectedRole = '';
    document.querySelectorAll('.role-option').forEach((el) => el.classList.remove('selected'));
  }
  function closeLoginModal() {
    overlay.hidden = true;
  }

  document.querySelectorAll('.js-login-trigger').forEach((btn) => {
    btn.addEventListener('click', openLoginModal);
  });
  document.getElementById('login-close').addEventListener('click', closeLoginModal);
  overlay.addEventListener('click', (e) => {
    if (e.target === overlay) closeLoginModal();
  });
  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && !overlay.hidden) closeLoginModal();
  });

  async function sendOtp(email) {
    const res = await fetch(`${API_BASE}/api/auth/otp/send`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'X-App-Locale': LANG },
      body: JSON.stringify({ email }),
    });
    const body = await res.json().catch(() => ({}));
    if (!res.ok) throw new Error(body.error || t('calcGenericError'));
  }

  async function submitEmailStep() {
    const email = document.getElementById('login-email').value.trim();
    const errorEl = document.getElementById('login-email-error');
    errorEl.hidden = true;
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      errorEl.textContent = t('loginEmailRequired');
      errorEl.hidden = false;
      return;
    }
    const btn = document.getElementById('login-send-otp');
    btn.disabled = true;
    try {
      await sendOtp(email);
      loginEmail = email;
      updateOtpSubtitle();
      document.getElementById('login-code').value = '';
      showStep('otp');
    } catch (err) {
      errorEl.textContent = err.message;
      errorEl.hidden = false;
    } finally {
      btn.disabled = false;
    }
  }
  document.getElementById('login-send-otp').addEventListener('click', submitEmailStep);
  document.getElementById('login-email').addEventListener('keydown', (e) => {
    if (e.key === 'Enter') submitEmailStep();
  });

  function finishLogin(body) {
    const name = body.user && (body.user.fullName || body.user.email);
    document.getElementById('login-success-body').textContent = name
      ? `${t('loginSuccessBody')} (${name})`
      : t('loginSuccessBody');
    // Hand the session off to the app instead of making it sign in
    // again — it reads this token on launch and resumes the session.
    document.getElementById('login-open-app').href =
      `/app/?token=${encodeURIComponent(body.token)}`;
    showStep('success');
  }

  async function submitOtpStep() {
    const code = document.getElementById('login-code').value.trim();
    const errorEl = document.getElementById('login-otp-error');
    errorEl.hidden = true;
    const btn = document.getElementById('login-verify-otp');
    btn.disabled = true;
    try {
      const res = await fetch(`${API_BASE}/api/auth/otp/verify`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', 'X-App-Locale': LANG },
        body: JSON.stringify({ email: loginEmail, code }),
      });
      const body = await res.json().catch(() => ({}));
      if (!res.ok) throw new Error(body.error || t('calcGenericError'));

      if (body.needsRegistration) {
        // Email is verified but no account exists yet — the only path
        // that ever shows the full-name + role step.
        registrationToken = body.registrationToken;
        showStep('register');
        document.getElementById('register-fullname').focus();
        return;
      }
      finishLogin(body);
    } catch (err) {
      errorEl.textContent = err.message;
      errorEl.hidden = false;
    } finally {
      btn.disabled = false;
    }
  }
  document.getElementById('login-verify-otp').addEventListener('click', submitOtpStep);
  document.getElementById('login-code').addEventListener('keydown', (e) => {
    if (e.key === 'Enter') submitOtpStep();
  });

  document.querySelectorAll('.role-option').forEach((el) => {
    el.addEventListener('click', () => {
      selectedRole = el.dataset.role;
      document.querySelectorAll('.role-option').forEach((opt) => opt.classList.toggle('selected', opt === el));
    });
  });

  async function submitRegisterStep() {
    const fullName = document.getElementById('register-fullname').value.trim();
    const errorEl = document.getElementById('register-error');
    errorEl.hidden = true;
    if (!fullName) {
      errorEl.textContent = t('registerNameRequired');
      errorEl.hidden = false;
      return;
    }
    if (!selectedRole) {
      errorEl.textContent = t('registerRoleRequired');
      errorEl.hidden = false;
      return;
    }
    const btn = document.getElementById('register-submit');
    btn.disabled = true;
    try {
      const res = await fetch(`${API_BASE}/api/auth/register`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', 'X-App-Locale': LANG },
        body: JSON.stringify({ registrationToken, fullName, role: selectedRole }),
      });
      const body = await res.json().catch(() => ({}));
      if (!res.ok) throw new Error(body.error || t('calcGenericError'));
      finishLogin(body);
    } catch (err) {
      errorEl.textContent = err.message;
      errorEl.hidden = false;
    } finally {
      btn.disabled = false;
    }
  }
  document.getElementById('register-submit').addEventListener('click', submitRegisterStep);
  document.getElementById('register-fullname').addEventListener('keydown', (e) => {
    if (e.key === 'Enter') submitRegisterStep();
  });

  document.getElementById('login-resend').addEventListener('click', async (e) => {
    const link = e.currentTarget;
    link.disabled = true;
    link.textContent = t('resendSending');
    try {
      await sendOtp(loginEmail);
      link.textContent = t('resendSent');
    } catch {
      link.textContent = t('resendCode');
    } finally {
      link.disabled = false;
      setTimeout(() => {
        if (!overlay.hidden) link.textContent = t('resendCode');
      }, 2500);
    }
  });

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
