// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get appTitle => 'Aligo';

  @override
  String get couldNotReachServer =>
      'Aligo serveriga ulanib bo\'lmadi. Internet aloqasini tekshiring.';

  @override
  String get somethingWentWrong => 'Xatolik yuz berdi.';

  @override
  String get cancel => 'Bekor qilish';

  @override
  String get doneButton => 'Tayyor';

  @override
  String get submit => 'Yuborish';

  @override
  String get retryButton => 'Qayta urinish';

  @override
  String get languagePickerTitle => 'Tilni tanlang';

  @override
  String get languagePickerSubtitle =>
      'Buni keyinroq menyudan o\'zgartirishingiz mumkin.';

  @override
  String get continueButton => 'Davom etish';

  @override
  String get languageUzbek => 'O\'zbekcha';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'English';

  @override
  String get loginWelcomeTitle => 'Xush kelibsiz';

  @override
  String get loginWelcomeSubtitle =>
      'Telefon raqami va parol bilan tizimga kiring.';

  @override
  String get loginSidePanelHeadline => 'Yukingiz boshidan oxirigacha nazoratda';

  @override
  String get loginSidePanelSubtitle =>
      'ALIGO haydovchi va yukni avtomatik moslashtiradi, so\'ng yetkazib berishni oxirigacha kuzatadi.';

  @override
  String get registerStepBasicInfo => 'Asosiy ma\'lumotlar';

  @override
  String get registerStepVerifyEmail => 'Email tasdiqlash';

  @override
  String get registerStepCompleteProfile => 'Profilni to\'ldirish';

  @override
  String get emailAddressLabel => 'Email manzil';

  @override
  String get emailAddressHint => 'siz@example.com';

  @override
  String get continueWithEmail => 'Email orqali davom etish';

  @override
  String get orContinueWith => 'yoki davom eting';

  @override
  String get google => 'Google';

  @override
  String get apple => 'Apple';

  @override
  String get invalidEmail => 'Iltimos, to\'g\'ri email manzilini kiriting.';

  @override
  String googleSignInFailed(String error) {
    return 'Google orqali kirish muvaffaqiyatsiz: $error';
  }

  @override
  String get fullNameLabel => 'To\'liq ism';

  @override
  String get fullNameHint => 'Jasur Karimov';

  @override
  String get enterFullName => 'To\'liq ismingizni kiriting';

  @override
  String get verifyEmailTitle => 'Emailingizni tasdiqlang';

  @override
  String get enterCodeTitle => 'Yuborilgan kodni kiriting';

  @override
  String otpSentTo(String email) {
    return '$email manziliga 6 xonali tasdiqlash kodi yuborildi.';
  }

  @override
  String get enterSixDigitCode => 'Emailingizga kelgan 6 xonali kodni kiriting';

  @override
  String get verifyAndContinue => 'Tasdiqlash va davom etish';

  @override
  String get sending => 'Yuborilmoqda...';

  @override
  String get resendPrompt => 'Kod kelmadimi? Qayta yuborish';

  @override
  String get newCodeSent => 'Yangi kod yuborildi.';

  @override
  String get changeEmail => 'Emailni o\'zgartirish';

  @override
  String get themeToggleLabel => 'Ko\'rinish rejimi';

  @override
  String get verifyingLabel => 'Tekshirilmoqda...';

  @override
  String get creatingAccountLabel => 'Yaratilmoqda...';

  @override
  String get roleSelectTitle => 'Aligo\'dan qanday foydalanasiz?';

  @override
  String get roleSelectSubtitle =>
      'O\'zingizga mos variantni tanlang — keyingi qadamda tafsilotlarni to\'ldirasiz.';

  @override
  String get driverRoleTitle => 'Men yuk tashiyman';

  @override
  String get driverRoleSubtitle =>
      'Transport vositangizni ro\'yxatdan o\'tkazing va mos yuk so\'rovlarini oling.';

  @override
  String get shipperRoleTitle => 'Men yuk jo\'nataman';

  @override
  String get shipperRoleSubtitle =>
      'Yuk e\'lonini joylashtiring va yaqin atrofdan haydovchi toping.';

  @override
  String get registerTitle => 'Hisob yarating';

  @override
  String get registerSubtitle => 'Boshlash uchun ma\'lumotlaringizni kiriting.';

  @override
  String get createAccountButton => 'Hisob yaratish';

  @override
  String get selectRoleRequired => 'Rolni tanlang';

  @override
  String get registrationExpired =>
      'Sessiya muddati tugadi. Emailingizni qayta tasdiqlang.';

  @override
  String get passwordLabel => 'Parol';

  @override
  String get passwordHint => 'Kamida 8 ta belgi';

  @override
  String get enterPassword => 'Parolingizni kiriting';

  @override
  String get passwordConfirmLabel => 'Parolni tasdiqlang';

  @override
  String get enterPasswordConfirm => 'Parolingizni tasdiqlang';

  @override
  String get passwordsDoNotMatchClient => 'Parollar mos kelmadi.';

  @override
  String get passwordTooShortClient =>
      'Parol kamida 8 ta belgidan iborat bo\'lishi kerak.';

  @override
  String get forgotPasswordLink => 'Parolni unutdingizmi?';

  @override
  String get noAccountYet => 'Hisobingiz yo\'qmi?';

  @override
  String get createAccountLink => 'Ro\'yxatdan o\'tish';

  @override
  String get loginButton => 'Kirish';

  @override
  String get loggingInLabel => 'Kirilmoqda...';

  @override
  String get alreadyHaveAccount => 'Hisobingiz bormi?';

  @override
  String get logInLink => 'Kirish';

  @override
  String get phoneNumberHint => '+998 90 123 45 67';

  @override
  String get forgotPasswordTitle => 'Parolni unutdingizmi';

  @override
  String get forgotPasswordSubtitle =>
      'Telefon raqamingizni kiriting — hisobingizdagi emailga tasdiqlash kodi yuboramiz.';

  @override
  String get sendCodeButton => 'Kod yuborish';

  @override
  String get sendingCodeLabel => 'Yuborilmoqda...';

  @override
  String get newPasswordTitle => 'Yangi parol yarating';

  @override
  String get newPasswordSubtitle => 'Hisobingiz uchun yangi parol tanlang.';

  @override
  String get resetPasswordButton => 'Parolni tiklash';

  @override
  String get resettingPasswordLabel => 'Tiklanmoqda...';

  @override
  String get backToLoginLink => 'Kirishga qaytish';

  @override
  String get otpSentToEmailOnFile =>
      'Hisobingizdagi emailga 6 xonali kod yuborildi.';

  @override
  String get changePhoneLink => 'Telefon raqamini o\'zgartirish';

  @override
  String retryAfterSecondsMessage(int seconds) {
    return 'Yangi kod so\'rashdan oldin $seconds soniya kuting.';
  }

  @override
  String get changePasswordMenuLabel => 'Parolni o\'zgartirish';

  @override
  String get setPasswordMenuLabel => 'Parol o\'rnatish';

  @override
  String get changePasswordTitle => 'Parolni o\'zgartirish';

  @override
  String get setPasswordTitle => 'Parol o\'rnatish';

  @override
  String get setPasswordSubtitle =>
      'Telefon raqamingiz bilan kirish uchun parol yarating.';

  @override
  String get currentPasswordLabel => 'Joriy parol';

  @override
  String get enterCurrentPassword => 'Joriy parolingizni kiriting';

  @override
  String get passwordChangedMessage => 'Parol yangilandi.';

  @override
  String get saveButton => 'Saqlash';

  @override
  String get savingLabel => 'Saqlanmoqda...';

  @override
  String get driverProfileTitle => 'Haydovchi profili';

  @override
  String get editProfileTitle => 'Profilni tahrirlash';

  @override
  String get shipperProfileTitle => 'Jo\'natuvchi profili';

  @override
  String get tellUsAboutYourself => 'O\'zingiz haqingizda ma\'lumot bering';

  @override
  String get phoneNumberLabel => 'Telefon raqami';

  @override
  String get enterPhoneNumber => 'Telefon raqamingizni kiriting';

  @override
  String get homeAddressLabel => 'Uy manzili';

  @override
  String get enterAddress => 'Manzilingizni kiriting';

  @override
  String get ageLabel => 'Yosh';

  @override
  String get enterValidAge => 'To\'g\'ri yoshni kiriting';

  @override
  String get vehicleInfo => 'Transport ma\'lumotlari';

  @override
  String get brandModelLabel => 'Marka va model';

  @override
  String get enterBrandModel => 'Transport marka/modelini kiriting';

  @override
  String get colorLabel => 'Rangi';

  @override
  String get colorHintExample => 'Oq';

  @override
  String get enterColor => 'Transport rangini kiriting';

  @override
  String get plateNumberLabel => 'Davlat raqami';

  @override
  String get enterPlateNumber => 'Davlat raqamini kiriting';

  @override
  String get sizeCapacityLabel => 'Kuzov turi / o\'lchami';

  @override
  String get sizeCapacityHintExample => 'Yopiq furgon, o\'rta hajm';

  @override
  String get enterVehicleSize => 'Transport o\'lchamini kiriting';

  @override
  String get vehicleCapacityLabel => 'Yuk ko\'tarish sig\'imi (tonna)';

  @override
  String get vehicleCapacityHint => 'masalan: 3.5';

  @override
  String get enterValidCapacity =>
      'To\'g\'ri sig\'imni kiriting (200 tonnagacha)';

  @override
  String get additionalAmenities => 'Qo\'shimcha imkoniyatlar';

  @override
  String get saveAndContinue => 'Saqlash va davom etish';

  @override
  String get whereToSendCargo => 'Yukingizni qayerga yubormoqchisiz?';

  @override
  String get findNearbyLoads => 'Yaqin atrofdagi yuklarni toping';

  @override
  String get premiumLogisticsAccount => 'Premium logistika hisobi';

  @override
  String get aligoCargo => 'Aligo Cargo';

  @override
  String get myShipments => 'Mening jo\'natmalarim';

  @override
  String get myDeliveries => 'Mening yetkazib berishlarim';

  @override
  String get paymentsInvoices => 'To\'lovlar va hisob-fakturalar';

  @override
  String get noPaymentHistory => 'Hozircha yakunlangan tranzaksiyalar yo\'q.';

  @override
  String get totalSpentAllTime => 'Jami sarflangan';

  @override
  String get totalEarnedAllTime => 'Jami ishlangan';

  @override
  String get support => 'Yordam';

  @override
  String get supportIntro =>
      'Aligo bo\'yicha savolingiz bormi? Shu yerga yozing.';

  @override
  String get supportInputHint => 'Xabar yozing...';

  @override
  String get settings => 'Sozlamalar';

  @override
  String get language => 'Til';

  @override
  String get appearanceSectionTitle => 'Ko\'rinish';

  @override
  String get themeSystemLabel => 'Tizim standarti';

  @override
  String get themeLightLabel => 'Yorug\'';

  @override
  String get themeDarkLabel => 'Qorong\'u';

  @override
  String get postShipmentTitle => 'Yuk joylash';

  @override
  String get whatAreYouSending => 'Nima yubormoqchisiz?';

  @override
  String get cargoTypeLabel => 'Yuk turi';

  @override
  String get chooseCargoType => 'Yuk turini tanlang';

  @override
  String get descriptionOptional => 'Tavsif (ixtiyoriy)';

  @override
  String get descriptionHint => 'Haydovchi uchun qo\'shimcha ma\'lumot';

  @override
  String get pickupLocationLabel => 'Olib ketish manzili';

  @override
  String get dropoffLocationLabel => 'Yetkazish manzili';

  @override
  String get tapToSearchAddress => 'Manzil qidirish uchun bosing';

  @override
  String get specialRequirements => 'Maxsus talablar (ixtiyoriy)';

  @override
  String get priceLabel => 'To\'laydigan narxingiz';

  @override
  String get priceHint => '500000';

  @override
  String get enterValidPrice => 'To\'g\'ri narxni kiriting';

  @override
  String get estimatingPrice => 'Taklif qilingan narx hisoblanmoqda...';

  @override
  String priceEstimateSummary(String distance, String price, String currency) {
    return '$distance km • taklif: $price $currency';
  }

  @override
  String get currencyUzs => 'so\'m';

  @override
  String get postShipmentButton => 'Yukni joylash';

  @override
  String get choosePickupDropoff =>
      'Olib ketish va yetkazish manzilini tanlang';

  @override
  String get searchAddressHint => 'Manzilni qidiring';

  @override
  String get pickupAddressTitle => 'Olib ketish manzili';

  @override
  String get dropoffAddressTitle => 'Yetkazish manzili';

  @override
  String surchargeAmount(String amount, String currency) {
    return '+$amount $currency';
  }

  @override
  String surchargePerKmAmount(String amount, String currency) {
    return '+$amount $currency/km';
  }

  @override
  String selectedExtrasTotalPerKm(String amount, String currency) {
    return 'Tanlangan qo\'shimchalar jami: +$amount $currency/km';
  }

  @override
  String selectedExtrasTotalForRoute(
    String amount,
    String currency,
    String total,
  ) {
    return 'Tanlangan qo\'shimchalar jami: +$amount $currency/km — bu yo\'l uchun +$total $currency';
  }

  @override
  String get weightOptionalLabel => 'Og\'irligi (ixtiyoriy, tonna)';

  @override
  String get weightHint => 'masalan: 3.5';

  @override
  String get enterValidWeight =>
      'To\'g\'ri og\'irlikni kiriting (200 tonnagacha)';

  @override
  String get pickupDeadlineLabel => 'Olib ketish muddati (ixtiyoriy)';

  @override
  String get choosePickupDeadlineHint => 'Sana va vaqtni tanlash uchun bosing';

  @override
  String get clearPickupDeadline => 'Muddatni bekor qilish';

  @override
  String get contactPhoneLabel => 'Aloqa raqami (ixtiyoriy)';

  @override
  String get contactPhone2Label => 'Qo\'shimcha raqam (ixtiyoriy)';

  @override
  String get contactPhoneHint => '+998 90 123 45 67';

  @override
  String get cargoGeneral => 'Umumiy yuk';

  @override
  String get cargoFurniture => 'Mebel';

  @override
  String get cargoConstruction => 'Qurilish materiallari';

  @override
  String get cargoPerishable => 'Oziq-ovqat / tez buziluvchi';

  @override
  String get cargoEquipment => 'Texnika / uskuna';

  @override
  String get amenityRefrigerated => 'Muzlatkichli';

  @override
  String get amenitySideRearTent => 'Yon/orqa ochiluvchi tent';

  @override
  String get amenityLift => 'Gidrobort (lift)';

  @override
  String get amenityTieDownStraps => 'Bog\'lash tasmalari mavjud';

  @override
  String get nearbyLoadsTitle => 'Yaqin atrofdagi yuklar';

  @override
  String get returnTripLoadsTitle => 'Tushirilgan joy atrofidagi yuklar';

  @override
  String get returnLoadsTitle => 'Bo\'sh qaytmang!';

  @override
  String returnLoadsBody(int count, String location) {
    return '$location atrofida $count ta ochiq yuk bor.';
  }

  @override
  String get returnLoadsView => 'Yuklarni ko\'rish';

  @override
  String get returnLoadsDismiss => 'Yo\'q, rahmat';

  @override
  String get loadAccepted => 'Yuk qabul qilindi!';

  @override
  String get alreadyTaken =>
      'Boshqa haydovchi tomonidan allaqachon qabul qilingan.';

  @override
  String get noOpenLoads => 'Hozircha yaqin atrofda ochiq yuklar yo\'q.';

  @override
  String kmAway(String km) {
    return '$km km uzoqlikda';
  }

  @override
  String get acceptButton => 'Qabul qilish';

  @override
  String get myShipmentsTitle => 'Mening jo\'natmalarim';

  @override
  String get postNewLoad => 'Yangi yuk joylash';

  @override
  String get noShipmentsYet => 'Hali yuk joylanmagan.';

  @override
  String get shipmentCancelled => 'Jo\'natma bekor qilindi.';

  @override
  String get thanksForRating => 'Baho uchun rahmat!';

  @override
  String get rateDriverTitle => 'Haydovchini baholang';

  @override
  String get cancelShipment => 'Jo\'natmani bekor qilish';

  @override
  String ratedDriverStars(int stars) {
    return 'Siz haydovchini $stars★ baholadingiz';
  }

  @override
  String get rateDriverButton => 'Haydovchini baholash';

  @override
  String get driverFallback => 'Haydovchi';

  @override
  String get shipmentDetailsTitle => 'Jo\'natma tafsilotlari';

  @override
  String get editShipmentTitle => 'Jo\'natmani tahrirlash';

  @override
  String get editButton => 'Tahrirlash';

  @override
  String get saveChangesButton => 'O\'zgarishlarni saqlash';

  @override
  String get shipmentUpdated => 'Jo\'natma yangilandi.';

  @override
  String get descriptionLabel => 'Tavsif';

  @override
  String get noDescriptionProvided => 'Tavsif kiritilmagan.';

  @override
  String get priceOnlyLabel => 'Narx';

  @override
  String postedOnLabel(String date) {
    return '$date sanasida joylangan';
  }

  @override
  String get trackShipmentButton => 'Jo\'natmani kuzatish';

  @override
  String get editLockedNotice =>
      'Bu jo\'natmani endi tahrirlab bo\'lmaydi — haydovchi allaqachon qabul qilgan.';

  @override
  String get cancelAcceptedListingTitle => 'Yukni bekor qilasizmi?';

  @override
  String get cancelAcceptedListingBody =>
      'Bu yukni allaqachon haydovchi qabul qilgan. Bekor qilsangiz, haydovchiga xabar boradi va u sizga tayinlanmaydi.';

  @override
  String get confirmCancelListing => 'Ha, bekor qilish';

  @override
  String get myDeliveriesTitle => 'Mening yetkazib berishlarim';

  @override
  String get noDeliveriesYet => 'Hali qabul qilingan yetkazib berish yo\'q.';

  @override
  String get locationPermissionRequired =>
      'Ulashish uchun joylashuv ruxsati kerak.';

  @override
  String get markedPickedUp => 'Olib ketildi deb belgilandi.';

  @override
  String get markedDelivered => 'Yetkazildi deb belgilandi!';

  @override
  String get deliveryReleased =>
      'Yetkazib berish yana ochiq ro\'yxatga qaytdi.';

  @override
  String get rateShipperTitle => 'Jo\'natuvchini baholang';

  @override
  String get sharingLiveLocation => 'Jonli joylashuv ulashilmoqda';

  @override
  String get shareMyLocation => 'Joylashuvimni ulashish';

  @override
  String get sharingStopsIfLeave => 'Ekrandan chiqsangiz, ulashish to\'xtaydi.';

  @override
  String get pickedUpCargo => 'Yuk olib ketildi';

  @override
  String get markAsDelivered => 'Yetkazildi deb belgilash';

  @override
  String get releaseThisDelivery => 'Bu yetkazib berishdan voz kechish';

  @override
  String ratedShipperStars(int stars) {
    return 'Siz jo\'natuvchini $stars★ baholadingiz';
  }

  @override
  String get rateShipperButton => 'Jo\'natuvchini baholash';

  @override
  String get shipperFallback => 'Jo\'natuvchi';

  @override
  String get waitingForDriverLocation => 'Haydovchi joylashuvi kutilmoqda...';

  @override
  String driverLastSeen(int seconds) {
    return 'Haydovchi ${seconds}s oldin ko\'rindi';
  }

  @override
  String get driverLabel => 'Haydovchi';

  @override
  String get statusOpen => 'Ochiq';

  @override
  String get statusAccepted => 'Qabul qilindi';

  @override
  String get statusInTransit => 'Yo\'lda';

  @override
  String get statusCompleted => 'Yetkazildi';

  @override
  String get statusCancelled => 'Bekor qilindi';

  @override
  String get commentOptional => 'Izoh (ixtiyoriy)';

  @override
  String get telegramTitle => 'Telegram';

  @override
  String get telegramIntro =>
      'Telegram botimizga ulaning — yuklaringiz holati o\'zgarganda darhol xabar oling va yuklarni to\'g\'ridan-to\'g\'ri Telegram orqali boshqaring.';

  @override
  String get telegramLinked => '✅ Telegram ulangan';

  @override
  String get telegramNotLinked => 'Telegram hali ulanmagan';

  @override
  String get telegramConnectButton => 'Telegramga ulanish';

  @override
  String get telegramUnlinkButton => 'Uzish';

  @override
  String get telegramOpenBotButton => 'Botni ochish';

  @override
  String get telegramCodeInstructions =>
      'Yoki botga qo\'lda shu kodni yuboring:';

  @override
  String telegramCodeExpiry(int minutes) {
    return 'Bu kod $minutes daqiqa amal qiladi.';
  }

  @override
  String get telegramUnlinkedMessage => 'Telegram uzildi.';

  @override
  String get telegramCouldNotOpenBot =>
      'Botni ochib bo\'lmadi. Kodni qo\'lda yuboring.';

  @override
  String get telegramBotNotConfigured =>
      'Telegram bot hali sozlanmagan — jamoadan bot tokeni qo\'shishni so\'rang.';

  @override
  String get updateAvailableTitle => 'Yangi versiya mavjud';

  @override
  String updateAvailableBody(String version) {
    return 'Aligo $version chiqdi. Eng so\'nggi tuzatishlar uchun yuklab oling.';
  }

  @override
  String get updateDownloadButton => 'Yuklab olish';

  @override
  String get getAndroidApp => 'Android ilovasini yuklab olish';

  @override
  String get logout => 'Chiqish';

  @override
  String get logoutConfirmText => 'Hisobdan chiqishni xohlaysizmi?';

  @override
  String get navHome => 'Bosh sahifa';

  @override
  String get navLoads => 'Yuklar';

  @override
  String get navMessages => 'Xabarlar';

  @override
  String get navProfile => 'Profil';

  @override
  String get navMovePosition => 'Menyuni ko\'chirish';

  @override
  String get navPositionLeft => 'Chapga';

  @override
  String get navPositionRight => 'O\'ngga';

  @override
  String get navPositionTop => 'Yuqoriga';

  @override
  String get navPositionBottom => 'Pastga';

  @override
  String get welcomeTitle => 'Xush kelibsiz!';

  @override
  String get welcomeSubtitle => 'Yukingiz uchun eng yaxshi haydovchini toping';

  @override
  String get greetingTitle => 'Assalomu alaykum!';

  @override
  String get greetingSubtitle => 'Sizga mos yuklarni topdik';

  @override
  String get nearbyDriversTitle => 'Bugun ketayotgan haydovchilar';

  @override
  String get nearbyCargoTitle => 'Yaqindagi yuklar';

  @override
  String get matchedCargoTitle => 'Sizga mos yuklar';

  @override
  String get urgentCargoTitle => 'Shoshilinch yuklar';

  @override
  String get trendingRoutesTitle => 'Yo\'nalishlar statistikasi';

  @override
  String get priceAnalyticsTitle => 'Narxlar qanday?';

  @override
  String get myRouteTitle => 'Sizning marshrutingiz';

  @override
  String get availableCapacityLabel => 'Bo\'sh joy';

  @override
  String get distanceLabel => 'Masofa';

  @override
  String get contactButton => 'Bog\'lanish';

  @override
  String get avgPriceLabel => 'O\'rtacha narx';

  @override
  String get lowestPriceLabel => 'Eng past';

  @override
  String get highestPriceLabel => 'Eng yuqori';

  @override
  String tonsValue(String tons) {
    return '$tons tonna';
  }

  @override
  String kmValue(String km) {
    return '$km km';
  }

  @override
  String priceValue(String price) {
    return '$price so\'m';
  }

  @override
  String cargoCountValue(int count) {
    return '$count ta yuk';
  }

  @override
  String driverCountValue(int count) {
    return '$count ta haydovchi';
  }

  @override
  String get availabilityOnlineTitle => 'Siz onlaynsiz';

  @override
  String get availabilityOfflineTitle =>
      'Yaqin atrofdagi yuk jo\'natuvchilarga ko\'rinish uchun onlayn bo\'ling';

  @override
  String get notificationsTitle => 'Bildirishnomalar';

  @override
  String get noNotifications => 'Hozircha bildirishnoma yo\'q.';

  @override
  String get todayAroundYouLabel => 'Bugun atrofingizda';

  @override
  String get summaryDriversLabel => 'haydovchi';

  @override
  String get summaryCargoLabel => 'yuk so\'rovi';

  @override
  String get summaryUrgentLabel => 'shoshilinch';

  @override
  String greetingMorningValue(String name) {
    return 'Xayrli tong, $name';
  }

  @override
  String greetingAfternoonValue(String name) {
    return 'Assalomu alaykum, $name';
  }

  @override
  String greetingEveningValue(String name) {
    return 'Xayrli kech, $name';
  }

  @override
  String get smartSearchShipperHint => 'Yukingizni qayerga jo\'natmoqchisiz?';

  @override
  String get smartSearchDriverHint => 'Keyingi yukingizni toping';

  @override
  String get aiMatchLabel => 'AI moslik';

  @override
  String aiMatchPercentValue(int percent) {
    return '$percent% mos';
  }

  @override
  String get aiMatchNearby => 'Yaqin atrofda';

  @override
  String get aiMatchHighRating => 'Yuqori reyting';

  @override
  String get aiMatchRecommended => 'Tavsiya etilgan';

  @override
  String get onlineStatusLabel => 'Onlayn';

  @override
  String reviewsCountValue(int count) {
    return '$count ta baho';
  }

  @override
  String get etaLabel => 'Yetib borish vaqti';

  @override
  String etaHoursMinutesValue(int hours, int minutes) {
    return '${hours}s ${minutes}daq';
  }

  @override
  String etaMinutesOnlyValue(int minutes) {
    return '${minutes}daq';
  }

  @override
  String get countdownOverdue => 'Muddati o\'tdi';

  @override
  String countdownHoursMinutesValue(int hours, int minutes) {
    return '${hours}s ${minutes}daq qoldi';
  }

  @override
  String countdownMinutesOnlyValue(int minutes) {
    return '${minutes}daq qoldi';
  }

  @override
  String priceChangePercentValue(String percent) {
    return '$percent% (bir haftada)';
  }

  @override
  String get trendingRoutesMapHint => 'Yo\'nalishlar faolligi';

  @override
  String get marketOverviewTitle => 'Bugungi bozor';

  @override
  String get monthlyStatsTitle => 'Bu oy';

  @override
  String get monthlyEarningsLabel => 'Ishlab topdingiz';

  @override
  String get monthlySpendingLabel => 'Sarfladingiz';

  @override
  String get monthlyDeliveriesCountLabel => 'Yetkazib berish';

  @override
  String get monthlyShipmentsCountLabel => 'Jo\'natma';

  @override
  String get activeCargoLabel => 'Faol yuklar';

  @override
  String get activeDriversLabel => 'Faol haydovchilar';

  @override
  String get mostPopularRouteLabel => 'Eng ommabop yo\'nalish';

  @override
  String get emptyNearbyDrivers =>
      'Hozircha yaqin atrofda onlayn haydovchi yo\'q. Birozdan so\'ng qayta tekshiring.';

  @override
  String get emptyNearbyCargo => 'Hozircha yaqin atrofda ochiq yuk yo\'q.';

  @override
  String get emptyMatchedCargo =>
      'Hozircha sizga mos yuk yo\'q — paydo bo\'lganda xabar beramiz.';

  @override
  String get emptyUrgentCargo => 'Hozircha shoshilinch yuk yo\'q.';

  @override
  String get relativeJustNow => 'Hozirgina';

  @override
  String relativeMinutesAgoValue(int minutes) {
    return '$minutes daqiqa oldin';
  }

  @override
  String relativeHoursAgoValue(int hours) {
    return '$hours soat oldin';
  }

  @override
  String relativeDaysAgoValue(int days) {
    return '$days kun oldin';
  }

  @override
  String get fabPostCargoLabel => 'Yuk joylash';

  @override
  String get fabPublishRouteLabel => 'Marshrut e\'lon qilish';

  @override
  String get availabilitySheetTitle => 'Onlayn bo\'lish';

  @override
  String get availabilityOriginLabel => 'Qayerdan';

  @override
  String get availabilityOriginKnown => 'Joriy joylashuv';

  @override
  String get availabilityOriginUnknown => 'Joylashuv aniqlanmadi';

  @override
  String get availabilityDepartsAtLabel => 'Jo\'nash vaqti';

  @override
  String get availabilityDepartsAtHint => 'Vaqtni tanlang';

  @override
  String get availabilityPriceLabel => 'Narx';

  @override
  String get availabilityNotesLabel => 'Qo\'shimcha izoh';

  @override
  String get comingSoonLabel => 'Tez orada';

  @override
  String get availabilityGoOnlineButton => 'Onlayn bo\'lish';

  @override
  String get detailsButton => 'Batafsil';

  @override
  String get searchHeroTitle => 'Yukingizni qayerga yubormoqchisiz?';

  @override
  String get destinationLabel => 'Qayerga';

  @override
  String get weightLabel => 'Og\'irligi';

  @override
  String get searchButton => 'Qidirish';

  @override
  String get aligoTagline => 'Siz qidirmaysiz. ALIGO topadi.';

  @override
  String get aligoTaglineSub =>
      'Siz logistika bilan shug\'ullanmaysiz. ALIGO shug\'ullanadi.';

  @override
  String get dispatchStatusSearchingTitle => 'ALIGO qidiryapti...';

  @override
  String get dispatchStatusSearchingBody =>
      'Yukingiz uchun eng mos haydovchini qidiryapmiz.';

  @override
  String get dispatchStatusOfferSentTitle => 'Taklif yuborildi';

  @override
  String dispatchStatusOfferSentBody(int count) {
    return '$count ta haydovchi tahlil qilindi — javob kutilmoqda.';
  }

  @override
  String get dispatchStatusMatchedTitle => 'Haydovchi topildi!';

  @override
  String get dispatchStatusExhaustedTitle =>
      'Hozircha avtomatik moslik topilmadi';

  @override
  String get dispatchStatusExhaustedBody =>
      'Qo\'lda ko\'rib chiqib, haydovchini o\'zingiz tanlang.';

  @override
  String dispatchDriversAnalyzedLabel(int count) {
    return '$count ta haydovchi tahlil qilindi';
  }

  @override
  String get browseManuallyLabel => 'Qo\'lda ko\'rish';

  @override
  String get autoDispatchToggleLabel => 'ALIGO avtomatik haydovchi topsin';

  @override
  String get autoDispatchExplainer =>
      'ALIGO mos haydovchilarni saralab, ular nomidan taklif yuboradi.';

  @override
  String get maxPriceLabel => 'Maksimal narx';

  @override
  String get minDriverRatingLabel => 'Minimal haydovchi reytingi';

  @override
  String get dispatchBatchSizeLabel => 'Bir vaqtda nechta taklif';

  @override
  String get driverPreferencesTitle => 'Avtomatik yuborish sozlamalari';

  @override
  String get autoOffersEnabledLabel => 'Avtomatik takliflarni qabul qilish';

  @override
  String get minPriceLabel => 'Minimal maqbul narx';

  @override
  String get maxDistanceLabel => 'Yuk olish uchun maksimal masofa (km)';

  @override
  String get preferredRegionsLabel => 'Afzal ko\'rilgan hududlar/yo\'nalishlar';

  @override
  String get preferredRegionsHint => 'masalan: Samarqand, Buxoro';

  @override
  String get workingHoursLabel => 'Ish vaqti';

  @override
  String get savePreferencesButton => 'Saqlash';

  @override
  String get preferencesSavedMessage => 'Sozlamalar saqlandi.';

  @override
  String get newOfferTitle => 'ALIGO\'dan yangi taklif';

  @override
  String get offerMatchLabel => 'Moslik';

  @override
  String get offerAcceptButton => 'Qabul qilish';

  @override
  String get offerDeclineButton => 'Rad etish';

  @override
  String offerExpiresInLabel(int minutes) {
    return '$minutes daqiqada tugaydi';
  }

  @override
  String get offerNoLongerAvailable => 'Bu taklif endi mavjud emas.';

  @override
  String get offerAcceptedMessage => 'Taklif qabul qilindi!';

  @override
  String get offerDeclinedMessage => 'Taklif rad etildi.';

  @override
  String get pendingOffersLabel => 'Kutilayotgan takliflar';

  @override
  String get noPendingOffers => 'Hozircha kutilayotgan takliflar yo\'q.';

  @override
  String onboardingStepOf(int current, int total) {
    return '$current/$total-qadam';
  }

  @override
  String get profileFormSubtitle =>
      'Bu ma\'lumotlar sizni mos hamkorlar bilan bog\'lash uchun kerak. Ularni istalgan vaqtda profilingizdan o\'zgartirishingiz mumkin.';

  @override
  String get personalInfoSection => 'Shaxsiy ma\'lumotlar';

  @override
  String get personalInfoSectionHint =>
      'Boshqalar sizni qanday ko\'radi va qanday bog\'lanadi';

  @override
  String get vehicleInfoHint =>
      'Transportingizga mos yuklarni topish uchun kerak';

  @override
  String get amenitiesHint => 'Transportingizda bor bo\'lganlarini belgilang';

  @override
  String get previewCaption => 'Hamkorlaringiz sizni shunday ko\'radi';

  @override
  String get newMemberBadge => 'Yangi a\'zo';

  @override
  String ageYears(String age) {
    return '$age yosh';
  }
}
