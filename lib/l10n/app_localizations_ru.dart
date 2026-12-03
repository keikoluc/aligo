// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Aligo';

  @override
  String get couldNotReachServer =>
      'Не удалось подключиться к серверу Aligo. Проверьте соединение.';

  @override
  String get somethingWentWrong => 'Что-то пошло не так.';

  @override
  String get cancel => 'Отмена';

  @override
  String get doneButton => 'Готово';

  @override
  String get submit => 'Отправить';

  @override
  String get retryButton => 'Повторить';

  @override
  String get languagePickerTitle => 'Выберите язык';

  @override
  String get languagePickerSubtitle => 'Вы можете изменить это позже в меню.';

  @override
  String get continueButton => 'Продолжить';

  @override
  String get languageUzbek => 'O\'zbekcha';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'English';

  @override
  String get loginWelcomeTitle => 'С возвращением';

  @override
  String get loginWelcomeSubtitle =>
      'Войдите с помощью номера телефона и пароля.';

  @override
  String get loginSidePanelHeadline =>
      'Ваш груз под контролем от начала до конца';

  @override
  String get loginSidePanelSubtitle =>
      'ALIGO автоматически подбирает водителя и груз, а затем отслеживает доставку до самого конца.';

  @override
  String get registerStepBasicInfo => 'Основные данные';

  @override
  String get registerStepVerifyEmail => 'Подтверждение email';

  @override
  String get registerStepCompleteProfile => 'Заполнение профиля';

  @override
  String get emailAddressLabel => 'Электронная почта';

  @override
  String get emailAddressHint => 'you@example.com';

  @override
  String get continueWithEmail => 'Продолжить с почтой';

  @override
  String get orContinueWith => 'или продолжить с';

  @override
  String get google => 'Google';

  @override
  String get apple => 'Apple';

  @override
  String get invalidEmail => 'Пожалуйста, введите корректный email-адрес.';

  @override
  String googleSignInFailed(String error) {
    return 'Не удалось войти через Google: $error';
  }

  @override
  String get fullNameLabel => 'Полное имя';

  @override
  String get fullNameHint => 'Jasur Karimov';

  @override
  String get enterFullName => 'Введите ваше полное имя';

  @override
  String get verifyEmailTitle => 'Подтвердите email';

  @override
  String get enterCodeTitle => 'Введите полученный код';

  @override
  String otpSentTo(String email) {
    return 'Мы отправили 6-значный код подтверждения на $email.';
  }

  @override
  String get enterSixDigitCode => 'Введите 6-значный код из письма';

  @override
  String get verifyAndContinue => 'Подтвердить и продолжить';

  @override
  String get sending => 'Отправка...';

  @override
  String get resendPrompt => 'Не пришёл код? Отправить снова';

  @override
  String get newCodeSent => 'Новый код отправлен.';

  @override
  String get changeEmail => 'Изменить email';

  @override
  String get themeToggleLabel => 'Режим темы';

  @override
  String get verifyingLabel => 'Проверка...';

  @override
  String get creatingAccountLabel => 'Создание...';

  @override
  String get roleSelectTitle => 'Как вы будете использовать Aligo?';

  @override
  String get roleSelectSubtitle =>
      'Выберите подходящий вариант — далее укажете детали.';

  @override
  String get driverRoleTitle => 'Я перевожу грузы';

  @override
  String get driverRoleSubtitle =>
      'Зарегистрируйте свой транспорт и получайте подходящие заявки.';

  @override
  String get shipperRoleTitle => 'Я отправляю грузы';

  @override
  String get shipperRoleSubtitle =>
      'Разместите заявку и найдите водителя поблизости.';

  @override
  String get registerTitle => 'Создайте аккаунт';

  @override
  String get registerSubtitle => 'Введите свои данные, чтобы начать.';

  @override
  String get createAccountButton => 'Создать аккаунт';

  @override
  String get selectRoleRequired => 'Выберите роль';

  @override
  String get registrationExpired =>
      'Сессия истекла. Подтвердите email ещё раз.';

  @override
  String get passwordLabel => 'Пароль';

  @override
  String get passwordHint => 'Минимум 8 символов';

  @override
  String get enterPassword => 'Введите пароль';

  @override
  String get passwordConfirmLabel => 'Подтвердите пароль';

  @override
  String get enterPasswordConfirm => 'Подтвердите свой пароль';

  @override
  String get passwordsDoNotMatchClient => 'Пароли не совпадают.';

  @override
  String get passwordTooShortClient =>
      'Пароль должен содержать не менее 8 символов.';

  @override
  String get forgotPasswordLink => 'Забыли пароль?';

  @override
  String get noAccountYet => 'Нет аккаунта?';

  @override
  String get createAccountLink => 'Создать аккаунт';

  @override
  String get loginButton => 'Войти';

  @override
  String get loggingInLabel => 'Вход...';

  @override
  String get alreadyHaveAccount => 'Уже есть аккаунт?';

  @override
  String get logInLink => 'Войти';

  @override
  String get phoneNumberHint => '+998 90 123 45 67';

  @override
  String get forgotPasswordTitle => 'Забыли пароль';

  @override
  String get forgotPasswordSubtitle =>
      'Введите номер телефона, и мы отправим код подтверждения на email вашего аккаунта.';

  @override
  String get sendCodeButton => 'Отправить код';

  @override
  String get sendingCodeLabel => 'Отправка...';

  @override
  String get newPasswordTitle => 'Создайте новый пароль';

  @override
  String get newPasswordSubtitle =>
      'Выберите новый пароль для своего аккаунта.';

  @override
  String get resetPasswordButton => 'Сбросить пароль';

  @override
  String get resettingPasswordLabel => 'Сброс...';

  @override
  String get backToLoginLink => 'Вернуться ко входу';

  @override
  String get otpSentToEmailOnFile =>
      'Мы отправили 6-значный код на email вашего аккаунта.';

  @override
  String get changePhoneLink => 'Изменить номер телефона';

  @override
  String retryAfterSecondsMessage(int seconds) {
    return 'Подождите $seconds с, прежде чем запросить новый код.';
  }

  @override
  String get changePasswordMenuLabel => 'Изменить пароль';

  @override
  String get setPasswordMenuLabel => 'Задать пароль';

  @override
  String get changePasswordTitle => 'Изменить пароль';

  @override
  String get setPasswordTitle => 'Задать пароль';

  @override
  String get setPasswordSubtitle =>
      'Создайте пароль, чтобы входить по номеру телефона.';

  @override
  String get currentPasswordLabel => 'Текущий пароль';

  @override
  String get enterCurrentPassword => 'Введите текущий пароль';

  @override
  String get passwordChangedMessage => 'Пароль обновлён.';

  @override
  String get saveButton => 'Сохранить';

  @override
  String get savingLabel => 'Сохранение...';

  @override
  String get driverProfileTitle => 'Профиль водителя';

  @override
  String get editProfileTitle => 'Редактировать профиль';

  @override
  String get shipperProfileTitle => 'Профиль отправителя';

  @override
  String get tellUsAboutYourself => 'Расскажите о себе';

  @override
  String get phoneNumberLabel => 'Номер телефона';

  @override
  String get enterPhoneNumber => 'Введите номер телефона';

  @override
  String get homeAddressLabel => 'Домашний адрес';

  @override
  String get enterAddress => 'Введите ваш адрес';

  @override
  String get ageLabel => 'Возраст';

  @override
  String get enterValidAge => 'Введите корректный возраст';

  @override
  String get vehicleInfo => 'Информация о транспорте';

  @override
  String get brandModelLabel => 'Марка и модель';

  @override
  String get enterBrandModel => 'Введите марку/модель транспорта';

  @override
  String get colorLabel => 'Цвет';

  @override
  String get colorHintExample => 'Белый';

  @override
  String get enterColor => 'Введите цвет транспорта';

  @override
  String get plateNumberLabel => 'Госномер';

  @override
  String get enterPlateNumber => 'Введите госномер';

  @override
  String get sizeCapacityLabel => 'Тип кузова / размер';

  @override
  String get sizeCapacityHintExample => 'Закрытый фургон, средний размер';

  @override
  String get enterVehicleSize => 'Введите размер транспорта';

  @override
  String get vehicleCapacityLabel => 'Грузоподъёмность (тонн)';

  @override
  String get vehicleCapacityHint => 'например: 3.5';

  @override
  String get enterValidCapacity =>
      'Введите корректную грузоподъёмность (до 200 тонн)';

  @override
  String get additionalAmenities => 'Дополнительные возможности';

  @override
  String get saveAndContinue => 'Сохранить и продолжить';

  @override
  String get whereToSendCargo => 'Куда отправить груз?';

  @override
  String get findNearbyLoads => 'Найти грузы поблизости';

  @override
  String get premiumLogisticsAccount => 'Премиум логистический аккаунт';

  @override
  String get aligoCargo => 'Aligo Cargo';

  @override
  String get myShipments => 'Мои отправления';

  @override
  String get myDeliveries => 'Мои доставки';

  @override
  String get paymentsInvoices => 'Платежи и счета';

  @override
  String get noPaymentHistory => 'Завершённых операций пока нет.';

  @override
  String get totalSpentAllTime => 'Всего потрачено';

  @override
  String get totalEarnedAllTime => 'Всего заработано';

  @override
  String get support => 'Поддержка';

  @override
  String get supportIntro => 'Есть вопрос об Aligo? Напишите его здесь.';

  @override
  String get supportInputHint => 'Напишите сообщение...';

  @override
  String get settings => 'Настройки';

  @override
  String get language => 'Язык';

  @override
  String get appearanceSectionTitle => 'Оформление';

  @override
  String get themeSystemLabel => 'Как в системе';

  @override
  String get themeLightLabel => 'Светлая';

  @override
  String get themeDarkLabel => 'Тёмная';

  @override
  String get postShipmentTitle => 'Разместить груз';

  @override
  String get whatAreYouSending => 'Что вы отправляете?';

  @override
  String get cargoTypeLabel => 'Тип груза';

  @override
  String get chooseCargoType => 'Выберите тип груза';

  @override
  String get descriptionOptional => 'Описание (необязательно)';

  @override
  String get descriptionHint => 'Дополнительные детали для водителя';

  @override
  String get pickupLocationLabel => 'Место погрузки';

  @override
  String get dropoffLocationLabel => 'Место доставки';

  @override
  String get tapToSearchAddress => 'Нажмите, чтобы найти адрес';

  @override
  String get specialRequirements => 'Особые требования (необязательно)';

  @override
  String get priceLabel => 'Цена, которую вы заплатите';

  @override
  String get priceHint => '500000';

  @override
  String get enterValidPrice => 'Введите корректную цену';

  @override
  String get estimatingPrice => 'Рассчитываем предлагаемую цену...';

  @override
  String priceEstimateSummary(String distance, String price, String currency) {
    return '$distance км • предложение: $price $currency';
  }

  @override
  String get currencyUzs => 'сум';

  @override
  String get postShipmentButton => 'Разместить груз';

  @override
  String get choosePickupDropoff => 'Выберите место погрузки и доставки';

  @override
  String get searchAddressHint => 'Поиск адреса';

  @override
  String get pickupAddressTitle => 'Адрес погрузки';

  @override
  String get dropoffAddressTitle => 'Адрес доставки';

  @override
  String surchargeAmount(String amount, String currency) {
    return '+$amount $currency';
  }

  @override
  String surchargePerKmAmount(String amount, String currency) {
    return '+$amount $currency/км';
  }

  @override
  String selectedExtrasTotalPerKm(String amount, String currency) {
    return 'Итого за выбранные опции: +$amount $currency/км';
  }

  @override
  String selectedExtrasTotalForRoute(
    String amount,
    String currency,
    String total,
  ) {
    return 'Итого за выбранные опции: +$amount $currency/км — +$total $currency за этот маршрут';
  }

  @override
  String get weightOptionalLabel => 'Вес (необязательно, тонн)';

  @override
  String get weightHint => 'например: 3.5';

  @override
  String get enterValidWeight => 'Введите корректный вес (до 200 тонн)';

  @override
  String get pickupDeadlineLabel => 'Срок забора груза (необязательно)';

  @override
  String get choosePickupDeadlineHint => 'Нажмите, чтобы выбрать дату и время';

  @override
  String get clearPickupDeadline => 'Убрать срок';

  @override
  String get contactPhoneLabel => 'Контактный номер (необязательно)';

  @override
  String get contactPhone2Label => 'Доп. номер (необязательно)';

  @override
  String get contactPhoneHint => '+998 90 123 45 67';

  @override
  String get cargoGeneral => 'Обычный груз';

  @override
  String get cargoFurniture => 'Мебель';

  @override
  String get cargoConstruction => 'Строительные материалы';

  @override
  String get cargoPerishable => 'Еда / скоропортящееся';

  @override
  String get cargoEquipment => 'Техника / оборудование';

  @override
  String get amenityRefrigerated => 'С холодильником';

  @override
  String get amenitySideRearTent => 'Боковой/задний тент';

  @override
  String get amenityLift => 'Гидроборт';

  @override
  String get amenityTieDownStraps => 'Есть стяжные ремни';

  @override
  String get nearbyLoadsTitle => 'Грузы поблизости';

  @override
  String get returnTripLoadsTitle => 'Грузы рядом с местом выгрузки';

  @override
  String get returnLoadsTitle => 'Не возвращайтесь пустым!';

  @override
  String returnLoadsBody(int count, String location) {
    return 'Рядом с $location есть $count открытых грузов.';
  }

  @override
  String get returnLoadsView => 'Посмотреть грузы';

  @override
  String get returnLoadsDismiss => 'Нет, спасибо';

  @override
  String get loadAccepted => 'Груз принят!';

  @override
  String get alreadyTaken => 'Уже принят другим водителем.';

  @override
  String get noOpenLoads => 'Поблизости пока нет доступных грузов.';

  @override
  String kmAway(String km) {
    return '$km км';
  }

  @override
  String get acceptButton => 'Принять';

  @override
  String get myShipmentsTitle => 'Мои отправления';

  @override
  String get postNewLoad => 'Разместить новый груз';

  @override
  String get noShipmentsYet => 'Пока нет размещённых грузов.';

  @override
  String get shipmentCancelled => 'Отправление отменено.';

  @override
  String get thanksForRating => 'Спасибо за оценку!';

  @override
  String get rateDriverTitle => 'Оценить водителя';

  @override
  String get cancelShipment => 'Отменить отправление';

  @override
  String ratedDriverStars(int stars) {
    return 'Вы оценили водителя на $stars★';
  }

  @override
  String get rateDriverButton => 'Оценить водителя';

  @override
  String get driverFallback => 'Водитель';

  @override
  String get shipmentDetailsTitle => 'Детали отправления';

  @override
  String get editShipmentTitle => 'Редактировать отправление';

  @override
  String get editButton => 'Редактировать';

  @override
  String get saveChangesButton => 'Сохранить изменения';

  @override
  String get shipmentUpdated => 'Отправление обновлено.';

  @override
  String get descriptionLabel => 'Описание';

  @override
  String get noDescriptionProvided => 'Описание не указано.';

  @override
  String get priceOnlyLabel => 'Цена';

  @override
  String postedOnLabel(String date) {
    return 'Размещено $date';
  }

  @override
  String get trackShipmentButton => 'Отследить отправление';

  @override
  String get editLockedNotice =>
      'Это отправление больше нельзя редактировать — его уже принял водитель.';

  @override
  String get cancelAcceptedListingTitle => 'Отменить этот груз?';

  @override
  String get cancelAcceptedListingBody =>
      'Этот груз уже принят водителем. Отмена уведомит его и снимет с него назначение.';

  @override
  String get confirmCancelListing => 'Да, отменить';

  @override
  String get myDeliveriesTitle => 'Мои доставки';

  @override
  String get noDeliveriesYet => 'Пока нет принятых доставок.';

  @override
  String get locationPermissionRequired =>
      'Для трансляции нужен доступ к геолокации.';

  @override
  String get markedPickedUp => 'Отмечено как забрано.';

  @override
  String get markedDelivered => 'Отмечено как доставлено!';

  @override
  String get deliveryReleased => 'Доставка возвращена в список доступных.';

  @override
  String get rateShipperTitle => 'Оценить отправителя';

  @override
  String get sharingLiveLocation => 'Трансляция геолокации включена';

  @override
  String get shareMyLocation => 'Транслировать геолокацию';

  @override
  String get sharingStopsIfLeave =>
      'Трансляция остановится, если вы покинете экран.';

  @override
  String get pickedUpCargo => 'Груз забран';

  @override
  String get markAsDelivered => 'Отметить как доставлено';

  @override
  String get releaseThisDelivery => 'Отказаться от доставки';

  @override
  String ratedShipperStars(int stars) {
    return 'Вы оценили отправителя на $stars★';
  }

  @override
  String get rateShipperButton => 'Оценить отправителя';

  @override
  String get shipperFallback => 'Отправитель';

  @override
  String get waitingForDriverLocation => 'Ожидание геолокации водителя...';

  @override
  String driverLastSeen(int seconds) {
    return 'Водитель был на связи $seconds с назад';
  }

  @override
  String get driverLabel => 'Водитель';

  @override
  String get statusOpen => 'Открыт';

  @override
  String get statusAccepted => 'Принят';

  @override
  String get statusInTransit => 'В пути';

  @override
  String get statusCompleted => 'Доставлен';

  @override
  String get statusCancelled => 'Отменён';

  @override
  String get commentOptional => 'Комментарий (необязательно)';

  @override
  String get telegramTitle => 'Telegram';

  @override
  String get telegramIntro =>
      'Подключите нашего Telegram-бота, чтобы мгновенно получать уведомления об изменении статуса груза и управлять грузами прямо в Telegram.';

  @override
  String get telegramLinked => '✅ Telegram подключён';

  @override
  String get telegramNotLinked => 'Telegram ещё не подключён';

  @override
  String get telegramConnectButton => 'Подключить Telegram';

  @override
  String get telegramUnlinkButton => 'Отключить';

  @override
  String get telegramOpenBotButton => 'Открыть бота';

  @override
  String get telegramCodeInstructions => 'Или отправьте боту этот код вручную:';

  @override
  String telegramCodeExpiry(int minutes) {
    return 'Код действителен $minutes минут.';
  }

  @override
  String get telegramUnlinkedMessage => 'Telegram отключён.';

  @override
  String get telegramCouldNotOpenBot =>
      'Не удалось открыть бота. Отправьте код вручную.';

  @override
  String get telegramBotNotConfigured =>
      'Telegram-бот ещё не настроен — попросите команду добавить токен бота.';

  @override
  String get updateAvailableTitle => 'Доступна новая версия';

  @override
  String updateAvailableBody(String version) {
    return 'Вышла версия Aligo $version. Скачайте, чтобы получить последние исправления.';
  }

  @override
  String get updateDownloadButton => 'Скачать';

  @override
  String get getAndroidApp => 'Скачать приложение для Android';

  @override
  String get logout => 'Выйти';

  @override
  String get logoutConfirmText => 'Выйти из аккаунта?';

  @override
  String get navHome => 'Главная';

  @override
  String get navLoads => 'Грузы';

  @override
  String get navMessages => 'Сообщения';

  @override
  String get navProfile => 'Профиль';

  @override
  String get navMovePosition => 'Переместить меню';

  @override
  String get navPositionLeft => 'Влево';

  @override
  String get navPositionRight => 'Вправо';

  @override
  String get navPositionTop => 'Вверх';

  @override
  String get navPositionBottom => 'Вниз';

  @override
  String get welcomeTitle => 'Добро пожаловать!';

  @override
  String get welcomeSubtitle => 'Найдите лучшего водителя для вашего груза';

  @override
  String get greetingTitle => 'Здравствуйте!';

  @override
  String get greetingSubtitle => 'Мы нашли подходящие грузы';

  @override
  String get nearbyDriversTitle => 'Водители поблизости сегодня';

  @override
  String get nearbyCargoTitle => 'Грузы поблизости';

  @override
  String get matchedCargoTitle => 'Подходящие грузы';

  @override
  String get urgentCargoTitle => 'Срочные грузы';

  @override
  String get trendingRoutesTitle => 'Популярные маршруты';

  @override
  String get priceAnalyticsTitle => 'Рыночные цены';

  @override
  String get myRouteTitle => 'Ваш маршрут';

  @override
  String get availableCapacityLabel => 'Свободно';

  @override
  String get distanceLabel => 'Расстояние';

  @override
  String get contactButton => 'Связаться';

  @override
  String get avgPriceLabel => 'Средняя цена';

  @override
  String get lowestPriceLabel => 'Мин';

  @override
  String get highestPriceLabel => 'Макс';

  @override
  String tonsValue(String tons) {
    return '$tons т';
  }

  @override
  String kmValue(String km) {
    return '$km км';
  }

  @override
  String priceValue(String price) {
    return '$price сум';
  }

  @override
  String cargoCountValue(int count) {
    return '$count грузов';
  }

  @override
  String driverCountValue(int count) {
    return '$count водителей';
  }

  @override
  String get availabilityOnlineTitle => 'Вы на линии';

  @override
  String get availabilityOfflineTitle =>
      'Выйдите на линию, чтобы вас видели отправители';

  @override
  String get notificationsTitle => 'Уведомления';

  @override
  String get noNotifications => 'Пока нет уведомлений.';

  @override
  String get todayAroundYouLabel => 'Сегодня рядом с вами';

  @override
  String get summaryDriversLabel => 'водителей';

  @override
  String get summaryCargoLabel => 'заявок на груз';

  @override
  String get summaryUrgentLabel => 'срочных';

  @override
  String greetingMorningValue(String name) {
    return 'Доброе утро, $name';
  }

  @override
  String greetingAfternoonValue(String name) {
    return 'Добрый день, $name';
  }

  @override
  String greetingEveningValue(String name) {
    return 'Добрый вечер, $name';
  }

  @override
  String get smartSearchShipperHint => 'Куда хотите отправить груз?';

  @override
  String get smartSearchDriverHint => 'Найдите свой следующий груз';

  @override
  String get aiMatchLabel => 'AI-совпадение';

  @override
  String aiMatchPercentValue(int percent) {
    return '$percent% совпадение';
  }

  @override
  String get aiMatchNearby => 'Рядом';

  @override
  String get aiMatchHighRating => 'Высокий рейтинг';

  @override
  String get aiMatchRecommended => 'Рекомендовано';

  @override
  String get onlineStatusLabel => 'На линии';

  @override
  String reviewsCountValue(int count) {
    return '$count отзывов';
  }

  @override
  String get etaLabel => 'Время в пути';

  @override
  String etaHoursMinutesValue(int hours, int minutes) {
    return '$hoursч $minutesм';
  }

  @override
  String etaMinutesOnlyValue(int minutes) {
    return '$minutesм';
  }

  @override
  String get countdownOverdue => 'Срок истёк';

  @override
  String countdownHoursMinutesValue(int hours, int minutes) {
    return 'осталось $hoursч $minutesм';
  }

  @override
  String countdownMinutesOnlyValue(int minutes) {
    return 'осталось $minutesм';
  }

  @override
  String priceChangePercentValue(String percent) {
    return '$percent% за неделю';
  }

  @override
  String get trendingRoutesMapHint => 'Активность маршрутов';

  @override
  String get marketOverviewTitle => 'Рынок сегодня';

  @override
  String get monthlyStatsTitle => 'В этом месяце';

  @override
  String get monthlyEarningsLabel => 'Вы заработали';

  @override
  String get monthlySpendingLabel => 'Вы потратили';

  @override
  String get monthlyDeliveriesCountLabel => 'Доставок';

  @override
  String get monthlyShipmentsCountLabel => 'Грузов';

  @override
  String get activeCargoLabel => 'Активные грузы';

  @override
  String get activeDriversLabel => 'Активные водители';

  @override
  String get mostPopularRouteLabel => 'Популярный маршрут';

  @override
  String get emptyNearbyDrivers =>
      'Пока нет водителей на линии рядом с вами. Загляните позже.';

  @override
  String get emptyNearbyCargo => 'Сейчас нет открытых грузов рядом с вами.';

  @override
  String get emptyMatchedCargo =>
      'Пока нет подходящих грузов — сообщим, как только появятся.';

  @override
  String get emptyUrgentCargo => 'Сейчас нет срочных грузов.';

  @override
  String get relativeJustNow => 'Только что';

  @override
  String relativeMinutesAgoValue(int minutes) {
    return '$minutes мин назад';
  }

  @override
  String relativeHoursAgoValue(int hours) {
    return '$hoursч назад';
  }

  @override
  String relativeDaysAgoValue(int days) {
    return '$daysд назад';
  }

  @override
  String get fabPostCargoLabel => 'Разместить груз';

  @override
  String get fabPublishRouteLabel => 'Опубликовать маршрут';

  @override
  String get availabilitySheetTitle => 'Выйти на линию';

  @override
  String get availabilityOriginLabel => 'Откуда';

  @override
  String get availabilityOriginKnown => 'Текущее местоположение';

  @override
  String get availabilityOriginUnknown => 'Местоположение недоступно';

  @override
  String get availabilityDepartsAtLabel => 'Время отправления';

  @override
  String get availabilityDepartsAtHint => 'Выберите время';

  @override
  String get availabilityPriceLabel => 'Цена';

  @override
  String get availabilityNotesLabel => 'Дополнительные заметки';

  @override
  String get comingSoonLabel => 'Скоро';

  @override
  String get availabilityGoOnlineButton => 'Выйти на линию';

  @override
  String get detailsButton => 'Подробнее';

  @override
  String get searchHeroTitle => 'Куда вы отправляете груз?';

  @override
  String get destinationLabel => 'Куда';

  @override
  String get weightLabel => 'Вес';

  @override
  String get searchButton => 'Искать';

  @override
  String get aligoTagline => 'Вы не ищете. ALIGO находит.';

  @override
  String get aligoTaglineSub =>
      'Вы не занимаетесь логистикой. ALIGO делает это за вас.';

  @override
  String get dispatchStatusSearchingTitle => 'ALIGO ищет...';

  @override
  String get dispatchStatusSearchingBody =>
      'Ищем лучшего водителя для вашего груза.';

  @override
  String get dispatchStatusOfferSentTitle => 'Предложение отправлено';

  @override
  String dispatchStatusOfferSentBody(int count) {
    return 'Проанализировано водителей: $count — ждём ответа.';
  }

  @override
  String get dispatchStatusMatchedTitle => 'Водитель найден!';

  @override
  String get dispatchStatusExhaustedTitle => 'Автосовпадение не найдено';

  @override
  String get dispatchStatusExhaustedBody =>
      'Просмотрите вручную, чтобы выбрать водителя самостоятельно.';

  @override
  String dispatchDriversAnalyzedLabel(int count) {
    return 'Проанализировано водителей: $count';
  }

  @override
  String get browseManuallyLabel => 'Смотреть вручную';

  @override
  String get autoDispatchToggleLabel => 'Пусть ALIGO сам найдёт водителя';

  @override
  String get autoDispatchExplainer =>
      'ALIGO ранжирует подходящих водителей и отправит им предложения от вашего имени.';

  @override
  String get maxPriceLabel => 'Максимальная цена';

  @override
  String get minDriverRatingLabel => 'Минимальный рейтинг водителя';

  @override
  String get dispatchBatchSizeLabel => 'Предложений за раз';

  @override
  String get driverPreferencesTitle => 'Настройки автодиспетчеризации';

  @override
  String get autoOffersEnabledLabel => 'Получать автоматические предложения';

  @override
  String get minPriceLabel => 'Минимальная приемлемая цена';

  @override
  String get maxDistanceLabel => 'Максимальное расстояние до загрузки (км)';

  @override
  String get preferredRegionsLabel => 'Предпочтительные регионы/маршруты';

  @override
  String get preferredRegionsHint => 'например: Самарканд, Бухара';

  @override
  String get workingHoursLabel => 'Рабочее время';

  @override
  String get savePreferencesButton => 'Сохранить';

  @override
  String get preferencesSavedMessage => 'Настройки сохранены.';

  @override
  String get newOfferTitle => 'Новое предложение от ALIGO';

  @override
  String get offerMatchLabel => 'Соответствие';

  @override
  String get offerAcceptButton => 'Принять';

  @override
  String get offerDeclineButton => 'Отклонить';

  @override
  String offerExpiresInLabel(int minutes) {
    return 'Истекает через $minutes мин';
  }

  @override
  String get offerNoLongerAvailable => 'Это предложение больше недоступно.';

  @override
  String get offerAcceptedMessage => 'Предложение принято!';

  @override
  String get offerDeclinedMessage => 'Предложение отклонено.';

  @override
  String get pendingOffersLabel => 'Ожидающие предложения';

  @override
  String get noPendingOffers => 'Сейчас нет ожидающих предложений.';

  @override
  String onboardingStepOf(int current, int total) {
    return 'Шаг $current из $total';
  }

  @override
  String get profileFormSubtitle =>
      'Эти данные помогают подобрать вам подходящих партнёров. Их можно изменить в профиле в любое время.';

  @override
  String get personalInfoSection => 'Личные данные';

  @override
  String get personalInfoSectionHint => 'Как вас увидят и как с вами связаться';

  @override
  String get vehicleInfoHint => 'Нужны для подбора грузов под ваш транспорт';

  @override
  String get amenitiesHint => 'Отметьте всё, что есть у вашего транспорта';

  @override
  String get previewCaption => 'Так вас увидят партнёры';

  @override
  String get newMemberBadge => 'Новый участник';

  @override
  String ageYears(String age) {
    return '$age лет';
  }
}
