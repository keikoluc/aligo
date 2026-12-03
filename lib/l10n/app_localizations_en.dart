// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Aligo';

  @override
  String get couldNotReachServer =>
      'Could not reach the Aligo server. Check your connection.';

  @override
  String get somethingWentWrong => 'Something went wrong.';

  @override
  String get cancel => 'Cancel';

  @override
  String get doneButton => 'Done';

  @override
  String get submit => 'Submit';

  @override
  String get retryButton => 'Retry';

  @override
  String get languagePickerTitle => 'Choose your language';

  @override
  String get languagePickerSubtitle =>
      'You can change this later from the menu.';

  @override
  String get continueButton => 'Continue';

  @override
  String get languageUzbek => 'O\'zbekcha';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'English';

  @override
  String get loginWelcomeTitle => 'Welcome back';

  @override
  String get loginWelcomeSubtitle =>
      'Log in with your phone number and password.';

  @override
  String get loginSidePanelHeadline => 'Your cargo, tracked end to end';

  @override
  String get loginSidePanelSubtitle =>
      'ALIGO automatically matches drivers and shipments, then tracks the delivery all the way through.';

  @override
  String get registerStepBasicInfo => 'Basic details';

  @override
  String get registerStepVerifyEmail => 'Verify email';

  @override
  String get registerStepCompleteProfile => 'Complete profile';

  @override
  String get emailAddressLabel => 'Email address';

  @override
  String get emailAddressHint => 'you@example.com';

  @override
  String get continueWithEmail => 'Continue with email';

  @override
  String get orContinueWith => 'or continue with';

  @override
  String get google => 'Google';

  @override
  String get apple => 'Apple';

  @override
  String get invalidEmail => 'Please enter a valid email address.';

  @override
  String googleSignInFailed(String error) {
    return 'Google sign-in failed: $error';
  }

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get fullNameHint => 'Jasur Karimov';

  @override
  String get enterFullName => 'Enter your full name';

  @override
  String get verifyEmailTitle => 'Verify your email';

  @override
  String get enterCodeTitle => 'Enter the code we sent';

  @override
  String otpSentTo(String email) {
    return 'We emailed a 6-digit verification code to $email.';
  }

  @override
  String get enterSixDigitCode => 'Enter the 6-digit code from your email';

  @override
  String get verifyAndContinue => 'Verify & continue';

  @override
  String get sending => 'Sending...';

  @override
  String get resendPrompt => 'Didn\'t get a code? Resend';

  @override
  String get newCodeSent => 'A new code has been sent.';

  @override
  String get changeEmail => 'Change email';

  @override
  String get themeToggleLabel => 'Theme';

  @override
  String get verifyingLabel => 'Verifying...';

  @override
  String get creatingAccountLabel => 'Creating account...';

  @override
  String get roleSelectTitle => 'How will you use Aligo?';

  @override
  String get roleSelectSubtitle =>
      'Choose the option that fits you — you\'ll set up the matching details next.';

  @override
  String get driverRoleTitle => 'I drive cargo';

  @override
  String get driverRoleSubtitle =>
      'Register your vehicle and receive matching cargo requests.';

  @override
  String get shipperRoleTitle => 'I send cargo';

  @override
  String get shipperRoleSubtitle => 'Post shipments and find a driver nearby.';

  @override
  String get registerTitle => 'Create your account';

  @override
  String get registerSubtitle => 'Enter your details to get started.';

  @override
  String get createAccountButton => 'Create account';

  @override
  String get selectRoleRequired => 'Select a role';

  @override
  String get registrationExpired =>
      'This session expired. Please verify your email again.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'At least 8 characters';

  @override
  String get enterPassword => 'Enter your password';

  @override
  String get passwordConfirmLabel => 'Confirm password';

  @override
  String get enterPasswordConfirm => 'Confirm your password';

  @override
  String get passwordsDoNotMatchClient => 'Passwords do not match.';

  @override
  String get passwordTooShortClient =>
      'Password must be at least 8 characters.';

  @override
  String get forgotPasswordLink => 'Forgot password?';

  @override
  String get noAccountYet => 'Don\'t have an account?';

  @override
  String get createAccountLink => 'Create account';

  @override
  String get loginButton => 'Log in';

  @override
  String get loggingInLabel => 'Logging in...';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get logInLink => 'Log in';

  @override
  String get phoneNumberHint => '+998 90 123 45 67';

  @override
  String get forgotPasswordTitle => 'Forgot password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your phone number and we\'ll send a verification code to the email on your account.';

  @override
  String get sendCodeButton => 'Send code';

  @override
  String get sendingCodeLabel => 'Sending...';

  @override
  String get newPasswordTitle => 'Create a new password';

  @override
  String get newPasswordSubtitle => 'Choose a new password for your account.';

  @override
  String get resetPasswordButton => 'Reset password';

  @override
  String get resettingPasswordLabel => 'Resetting...';

  @override
  String get backToLoginLink => 'Back to login';

  @override
  String get otpSentToEmailOnFile =>
      'We sent a 6-digit code to the email on your account.';

  @override
  String get changePhoneLink => 'Change phone number';

  @override
  String retryAfterSecondsMessage(int seconds) {
    return 'Please wait ${seconds}s before requesting another code.';
  }

  @override
  String get changePasswordMenuLabel => 'Change password';

  @override
  String get setPasswordMenuLabel => 'Set a password';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get setPasswordTitle => 'Set a password';

  @override
  String get setPasswordSubtitle =>
      'Create a password so you can log in with your phone number.';

  @override
  String get currentPasswordLabel => 'Current password';

  @override
  String get enterCurrentPassword => 'Enter your current password';

  @override
  String get passwordChangedMessage => 'Password updated.';

  @override
  String get saveButton => 'Save';

  @override
  String get savingLabel => 'Saving...';

  @override
  String get driverProfileTitle => 'Driver profile';

  @override
  String get editProfileTitle => 'Edit profile';

  @override
  String get shipperProfileTitle => 'Shipper profile';

  @override
  String get tellUsAboutYourself => 'Tell us about yourself';

  @override
  String get phoneNumberLabel => 'Phone number';

  @override
  String get enterPhoneNumber => 'Enter your phone number';

  @override
  String get homeAddressLabel => 'Home address';

  @override
  String get enterAddress => 'Enter your address';

  @override
  String get ageLabel => 'Age';

  @override
  String get enterValidAge => 'Enter a valid age';

  @override
  String get vehicleInfo => 'Vehicle info';

  @override
  String get brandModelLabel => 'Brand & model';

  @override
  String get enterBrandModel => 'Enter the vehicle brand/model';

  @override
  String get colorLabel => 'Color';

  @override
  String get colorHintExample => 'White';

  @override
  String get enterColor => 'Enter the vehicle color';

  @override
  String get plateNumberLabel => 'Plate number';

  @override
  String get enterPlateNumber => 'Enter the plate number';

  @override
  String get sizeCapacityLabel => 'Body type / size';

  @override
  String get sizeCapacityHintExample => 'Enclosed van, medium size';

  @override
  String get enterVehicleSize => 'Enter the vehicle size';

  @override
  String get vehicleCapacityLabel => 'Load capacity (tons)';

  @override
  String get vehicleCapacityHint => 'e.g. 3.5';

  @override
  String get enterValidCapacity => 'Enter a valid capacity (up to 200 tons)';

  @override
  String get additionalAmenities => 'Additional amenities';

  @override
  String get saveAndContinue => 'Save and continue';

  @override
  String get whereToSendCargo => 'Where to send your cargo?';

  @override
  String get findNearbyLoads => 'Find nearby loads';

  @override
  String get premiumLogisticsAccount => 'Premium logistics account';

  @override
  String get aligoCargo => 'Aligo Cargo';

  @override
  String get myShipments => 'My Shipments';

  @override
  String get myDeliveries => 'My Deliveries';

  @override
  String get paymentsInvoices => 'Payments & Invoices';

  @override
  String get noPaymentHistory => 'No completed transactions yet.';

  @override
  String get totalSpentAllTime => 'Total spent';

  @override
  String get totalEarnedAllTime => 'Total earned';

  @override
  String get support => 'Support';

  @override
  String get supportIntro => 'Have a question about Aligo? Ask it here.';

  @override
  String get supportInputHint => 'Type a message...';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get appearanceSectionTitle => 'Appearance';

  @override
  String get themeSystemLabel => 'System default';

  @override
  String get themeLightLabel => 'Light';

  @override
  String get themeDarkLabel => 'Dark';

  @override
  String get postShipmentTitle => 'Post a shipment';

  @override
  String get whatAreYouSending => 'What are you sending?';

  @override
  String get cargoTypeLabel => 'Cargo type';

  @override
  String get chooseCargoType => 'Choose a cargo type';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get descriptionHint => 'Extra details for the driver';

  @override
  String get pickupLocationLabel => 'Pickup location';

  @override
  String get dropoffLocationLabel => 'Dropoff location';

  @override
  String get tapToSearchAddress => 'Tap to search an address';

  @override
  String get specialRequirements => 'Special requirements (optional)';

  @override
  String get priceLabel => 'Price you\'ll pay';

  @override
  String get priceHint => '500000';

  @override
  String get enterValidPrice => 'Enter a valid price';

  @override
  String get estimatingPrice => 'Calculating suggested price...';

  @override
  String priceEstimateSummary(String distance, String price, String currency) {
    return '$distance km • suggested: $price $currency';
  }

  @override
  String get currencyUzs => 'UZS';

  @override
  String get postShipmentButton => 'Post shipment';

  @override
  String get choosePickupDropoff => 'Choose a pickup and dropoff location';

  @override
  String get searchAddressHint => 'Search for an address';

  @override
  String get pickupAddressTitle => 'Pickup address';

  @override
  String get dropoffAddressTitle => 'Dropoff address';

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
    return 'Selected extras total: +$amount $currency/km';
  }

  @override
  String selectedExtrasTotalForRoute(
    String amount,
    String currency,
    String total,
  ) {
    return 'Selected extras total: +$amount $currency/km — +$total $currency for this route';
  }

  @override
  String get weightOptionalLabel => 'Weight (optional, tons)';

  @override
  String get weightHint => 'e.g. 3.5';

  @override
  String get enterValidWeight => 'Enter a valid weight (up to 200 tons)';

  @override
  String get pickupDeadlineLabel => 'Pickup deadline (optional)';

  @override
  String get choosePickupDeadlineHint => 'Tap to choose a date & time';

  @override
  String get clearPickupDeadline => 'Clear deadline';

  @override
  String get contactPhoneLabel => 'Contact phone (optional)';

  @override
  String get contactPhone2Label => 'Additional phone (optional)';

  @override
  String get contactPhoneHint => '+998 90 123 45 67';

  @override
  String get cargoGeneral => 'General cargo';

  @override
  String get cargoFurniture => 'Furniture';

  @override
  String get cargoConstruction => 'Construction materials';

  @override
  String get cargoPerishable => 'Food / perishable';

  @override
  String get cargoEquipment => 'Equipment / machinery';

  @override
  String get amenityRefrigerated => 'Refrigerated';

  @override
  String get amenitySideRearTent => 'Side/rear opening tent';

  @override
  String get amenityLift => 'Lift';

  @override
  String get amenityTieDownStraps => 'Tie-down straps included';

  @override
  String get nearbyLoadsTitle => 'Nearby loads';

  @override
  String get returnTripLoadsTitle => 'Loads near your drop-off';

  @override
  String get returnLoadsTitle => 'Don\'t drive back empty!';

  @override
  String returnLoadsBody(int count, String location) {
    return '$count open load(s) near $location.';
  }

  @override
  String get returnLoadsView => 'View loads';

  @override
  String get returnLoadsDismiss => 'No thanks';

  @override
  String get loadAccepted => 'Load accepted!';

  @override
  String get alreadyTaken => 'Already taken by another driver.';

  @override
  String get noOpenLoads => 'No open loads nearby right now.';

  @override
  String kmAway(String km) {
    return '$km km away';
  }

  @override
  String get acceptButton => 'Accept';

  @override
  String get myShipmentsTitle => 'My shipments';

  @override
  String get postNewLoad => 'Post new load';

  @override
  String get noShipmentsYet => 'No shipments posted yet.';

  @override
  String get shipmentCancelled => 'Shipment cancelled.';

  @override
  String get thanksForRating => 'Thanks for rating!';

  @override
  String get rateDriverTitle => 'Rate the driver';

  @override
  String get cancelShipment => 'Cancel shipment';

  @override
  String ratedDriverStars(int stars) {
    return 'You rated the driver $stars★';
  }

  @override
  String get rateDriverButton => 'Rate driver';

  @override
  String get driverFallback => 'Driver';

  @override
  String get shipmentDetailsTitle => 'Shipment details';

  @override
  String get editShipmentTitle => 'Edit shipment';

  @override
  String get editButton => 'Edit';

  @override
  String get saveChangesButton => 'Save changes';

  @override
  String get shipmentUpdated => 'Shipment updated.';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get noDescriptionProvided => 'No description provided.';

  @override
  String get priceOnlyLabel => 'Price';

  @override
  String postedOnLabel(String date) {
    return 'Posted on $date';
  }

  @override
  String get trackShipmentButton => 'Track shipment';

  @override
  String get editLockedNotice =>
      'This shipment can no longer be edited — a driver has already accepted it.';

  @override
  String get cancelAcceptedListingTitle => 'Cancel this shipment?';

  @override
  String get cancelAcceptedListingBody =>
      'A driver has already accepted this load. Cancelling will notify them and unassign it from them.';

  @override
  String get confirmCancelListing => 'Yes, cancel it';

  @override
  String get myDeliveriesTitle => 'My deliveries';

  @override
  String get noDeliveriesYet => 'No accepted deliveries yet.';

  @override
  String get locationPermissionRequired =>
      'Location permission is required to share.';

  @override
  String get markedPickedUp => 'Marked as picked up.';

  @override
  String get markedDelivered => 'Marked as delivered!';

  @override
  String get deliveryReleased => 'Delivery released back to the pool.';

  @override
  String get rateShipperTitle => 'Rate the shipper';

  @override
  String get sharingLiveLocation => 'Sharing live location';

  @override
  String get shareMyLocation => 'Share my location';

  @override
  String get sharingStopsIfLeave => 'Sharing stops if you leave this screen.';

  @override
  String get pickedUpCargo => 'Picked up cargo';

  @override
  String get markAsDelivered => 'Mark as delivered';

  @override
  String get releaseThisDelivery => 'Release this delivery';

  @override
  String ratedShipperStars(int stars) {
    return 'You rated the shipper $stars★';
  }

  @override
  String get rateShipperButton => 'Rate shipper';

  @override
  String get shipperFallback => 'Shipper';

  @override
  String get waitingForDriverLocation => 'Waiting for driver\'s location...';

  @override
  String driverLastSeen(int seconds) {
    return 'Driver last seen ${seconds}s ago';
  }

  @override
  String get driverLabel => 'Driver';

  @override
  String get statusOpen => 'Open';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusInTransit => 'In transit';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get commentOptional => 'Comment (optional)';

  @override
  String get telegramTitle => 'Telegram';

  @override
  String get telegramIntro =>
      'Connect our Telegram bot to get instant notifications when your shipments change status, and to manage loads right from Telegram.';

  @override
  String get telegramLinked => '✅ Telegram is connected';

  @override
  String get telegramNotLinked => 'Telegram is not connected yet';

  @override
  String get telegramConnectButton => 'Connect Telegram';

  @override
  String get telegramUnlinkButton => 'Disconnect';

  @override
  String get telegramOpenBotButton => 'Open the bot';

  @override
  String get telegramCodeInstructions =>
      'Or send this code to the bot manually:';

  @override
  String telegramCodeExpiry(int minutes) {
    return 'This code expires in $minutes minutes.';
  }

  @override
  String get telegramUnlinkedMessage => 'Telegram disconnected.';

  @override
  String get telegramCouldNotOpenBot =>
      'Could not open the bot. Send the code manually instead.';

  @override
  String get telegramBotNotConfigured =>
      'The Telegram bot isn\'t set up yet — ask the team to add a bot token.';

  @override
  String get updateAvailableTitle => 'A new version is available';

  @override
  String updateAvailableBody(String version) {
    return 'Aligo $version is out. Download it to get the latest fixes.';
  }

  @override
  String get updateDownloadButton => 'Download';

  @override
  String get getAndroidApp => 'Get the Android app';

  @override
  String get logout => 'Log out';

  @override
  String get logoutConfirmText => 'Are you sure you want to log out?';

  @override
  String get navHome => 'Home';

  @override
  String get navLoads => 'Loads';

  @override
  String get navMessages => 'Messages';

  @override
  String get navProfile => 'Profile';

  @override
  String get navMovePosition => 'Move menu';

  @override
  String get navPositionLeft => 'Left';

  @override
  String get navPositionRight => 'Right';

  @override
  String get navPositionTop => 'Top';

  @override
  String get navPositionBottom => 'Bottom';

  @override
  String get welcomeTitle => 'Welcome!';

  @override
  String get welcomeSubtitle => 'Find the best driver for your cargo';

  @override
  String get greetingTitle => 'Hello!';

  @override
  String get greetingSubtitle => 'We found loads matching you';

  @override
  String get nearbyDriversTitle => 'Drivers near you today';

  @override
  String get nearbyCargoTitle => 'Nearby loads';

  @override
  String get matchedCargoTitle => 'Loads matching you';

  @override
  String get urgentCargoTitle => 'Urgent cargo';

  @override
  String get trendingRoutesTitle => 'Trending routes';

  @override
  String get priceAnalyticsTitle => 'Market prices';

  @override
  String get myRouteTitle => 'Your route';

  @override
  String get availableCapacityLabel => 'Available capacity';

  @override
  String get distanceLabel => 'Distance';

  @override
  String get contactButton => 'Contact';

  @override
  String get avgPriceLabel => 'Average price';

  @override
  String get lowestPriceLabel => 'Lowest';

  @override
  String get highestPriceLabel => 'Highest';

  @override
  String tonsValue(String tons) {
    return '$tons t';
  }

  @override
  String kmValue(String km) {
    return '$km km';
  }

  @override
  String priceValue(String price) {
    return '$price UZS';
  }

  @override
  String cargoCountValue(int count) {
    return '$count loads';
  }

  @override
  String driverCountValue(int count) {
    return '$count drivers';
  }

  @override
  String get availabilityOnlineTitle => 'You\'re online';

  @override
  String get availabilityOfflineTitle =>
      'Go online to appear to nearby shippers';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get noNotifications => 'No notifications yet.';

  @override
  String get todayAroundYouLabel => 'Today around you';

  @override
  String get summaryDriversLabel => 'drivers';

  @override
  String get summaryCargoLabel => 'cargo requests';

  @override
  String get summaryUrgentLabel => 'urgent';

  @override
  String greetingMorningValue(String name) {
    return 'Good morning, $name';
  }

  @override
  String greetingAfternoonValue(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String greetingEveningValue(String name) {
    return 'Good evening, $name';
  }

  @override
  String get smartSearchShipperHint => 'Where do you want to send cargo?';

  @override
  String get smartSearchDriverHint => 'Find your next load';

  @override
  String get aiMatchLabel => 'AI Match';

  @override
  String aiMatchPercentValue(int percent) {
    return '$percent% match';
  }

  @override
  String get aiMatchNearby => 'Nearby';

  @override
  String get aiMatchHighRating => 'High rating';

  @override
  String get aiMatchRecommended => 'Recommended';

  @override
  String get onlineStatusLabel => 'Online';

  @override
  String reviewsCountValue(int count) {
    return '$count reviews';
  }

  @override
  String get etaLabel => 'ETA';

  @override
  String etaHoursMinutesValue(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String etaMinutesOnlyValue(int minutes) {
    return '${minutes}m';
  }

  @override
  String get countdownOverdue => 'Deadline passed';

  @override
  String countdownHoursMinutesValue(int hours, int minutes) {
    return '${hours}h ${minutes}m left';
  }

  @override
  String countdownMinutesOnlyValue(int minutes) {
    return '${minutes}m left';
  }

  @override
  String priceChangePercentValue(String percent) {
    return '$percent% vs last week';
  }

  @override
  String get trendingRoutesMapHint => 'Route activity';

  @override
  String get marketOverviewTitle => 'Today\'s Market';

  @override
  String get monthlyStatsTitle => 'This month';

  @override
  String get monthlyEarningsLabel => 'You earned';

  @override
  String get monthlySpendingLabel => 'You spent';

  @override
  String get monthlyDeliveriesCountLabel => 'Deliveries';

  @override
  String get monthlyShipmentsCountLabel => 'Shipments';

  @override
  String get activeCargoLabel => 'Active Cargo';

  @override
  String get activeDriversLabel => 'Active Drivers';

  @override
  String get mostPopularRouteLabel => 'Most Popular Route';

  @override
  String get emptyNearbyDrivers =>
      'No drivers online near you yet. Check back shortly.';

  @override
  String get emptyNearbyCargo => 'No open loads near you right now.';

  @override
  String get emptyMatchedCargo =>
      'No matching loads right now — we\'ll notify you when one appears.';

  @override
  String get emptyUrgentCargo => 'No urgent pickups right now.';

  @override
  String get relativeJustNow => 'Just now';

  @override
  String relativeMinutesAgoValue(int minutes) {
    return '$minutes min ago';
  }

  @override
  String relativeHoursAgoValue(int hours) {
    return '${hours}h ago';
  }

  @override
  String relativeDaysAgoValue(int days) {
    return '${days}d ago';
  }

  @override
  String get fabPostCargoLabel => 'Post Cargo';

  @override
  String get fabPublishRouteLabel => 'Publish Route';

  @override
  String get availabilitySheetTitle => 'Go online';

  @override
  String get availabilityOriginLabel => 'Origin';

  @override
  String get availabilityOriginKnown => 'Current location';

  @override
  String get availabilityOriginUnknown => 'Location unavailable';

  @override
  String get availabilityDepartsAtLabel => 'Departure time';

  @override
  String get availabilityDepartsAtHint => 'Choose a time';

  @override
  String get availabilityPriceLabel => 'Price';

  @override
  String get availabilityNotesLabel => 'Additional notes';

  @override
  String get comingSoonLabel => 'Coming soon';

  @override
  String get availabilityGoOnlineButton => 'Go online';

  @override
  String get detailsButton => 'Details';

  @override
  String get searchHeroTitle => 'Where are you sending your cargo?';

  @override
  String get destinationLabel => 'Destination';

  @override
  String get weightLabel => 'Weight';

  @override
  String get searchButton => 'Search';

  @override
  String get aligoTagline => 'You don\'t search. ALIGO finds.';

  @override
  String get aligoTaglineSub =>
      'You don\'t manage logistics. ALIGO manages it.';

  @override
  String get dispatchStatusSearchingTitle => 'ALIGO is searching...';

  @override
  String get dispatchStatusSearchingBody =>
      'Looking for the best driver for your cargo.';

  @override
  String get dispatchStatusOfferSentTitle => 'Offer sent';

  @override
  String dispatchStatusOfferSentBody(int count) {
    return '$count drivers analyzed — waiting for a response.';
  }

  @override
  String get dispatchStatusMatchedTitle => 'Driver found!';

  @override
  String get dispatchStatusExhaustedTitle => 'No auto-match yet';

  @override
  String get dispatchStatusExhaustedBody =>
      'Browse manually to find a driver yourself.';

  @override
  String dispatchDriversAnalyzedLabel(int count) {
    return '$count drivers analyzed';
  }

  @override
  String get browseManuallyLabel => 'Browse manually';

  @override
  String get autoDispatchToggleLabel => 'Let ALIGO find a driver automatically';

  @override
  String get autoDispatchExplainer =>
      'ALIGO will rank eligible drivers and send offers on your behalf.';

  @override
  String get maxPriceLabel => 'Maximum price';

  @override
  String get minDriverRatingLabel => 'Minimum driver rating';

  @override
  String get dispatchBatchSizeLabel => 'Offers per round';

  @override
  String get driverPreferencesTitle => 'Dispatch preferences';

  @override
  String get autoOffersEnabledLabel => 'Receive automatic offers';

  @override
  String get minPriceLabel => 'Minimum acceptable price';

  @override
  String get maxDistanceLabel => 'Maximum pickup distance (km)';

  @override
  String get preferredRegionsLabel => 'Preferred regions/routes';

  @override
  String get preferredRegionsHint => 'e.g. Samarkand, Bukhara';

  @override
  String get workingHoursLabel => 'Working hours';

  @override
  String get savePreferencesButton => 'Save';

  @override
  String get preferencesSavedMessage => 'Preferences saved.';

  @override
  String get newOfferTitle => 'New offer from ALIGO';

  @override
  String get offerMatchLabel => 'Match';

  @override
  String get offerAcceptButton => 'Accept';

  @override
  String get offerDeclineButton => 'Decline';

  @override
  String offerExpiresInLabel(int minutes) {
    return 'Expires in $minutes min';
  }

  @override
  String get offerNoLongerAvailable => 'This offer is no longer available.';

  @override
  String get offerAcceptedMessage => 'Offer accepted!';

  @override
  String get offerDeclinedMessage => 'Offer declined.';

  @override
  String get pendingOffersLabel => 'Pending offers';

  @override
  String get noPendingOffers => 'No pending offers right now.';

  @override
  String onboardingStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get profileFormSubtitle =>
      'We use these details to match you with the right partners. You can change them anytime from your profile.';

  @override
  String get personalInfoSection => 'Personal details';

  @override
  String get personalInfoSectionHint => 'How others see you and get in touch';

  @override
  String get vehicleInfoHint =>
      'Used to match you with loads that fit your vehicle';

  @override
  String get amenitiesHint => 'Select everything your vehicle has';

  @override
  String get previewCaption => 'This is how partners will see you';

  @override
  String get newMemberBadge => 'New member';

  @override
  String ageYears(String age) {
    return '$age y.o.';
  }
}
