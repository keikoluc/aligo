import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('uz'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Aligo'**
  String get appTitle;

  /// No description provided for @couldNotReachServer.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the Aligo server. Check your connection.'**
  String get couldNotReachServer;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get somethingWentWrong;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @doneButton.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneButton;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryButton;

  /// No description provided for @languagePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languagePickerTitle;

  /// No description provided for @languagePickerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can change this later from the menu.'**
  String get languagePickerSubtitle;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @languageUzbek.
  ///
  /// In en, this message translates to:
  /// **'O\'zbekcha'**
  String get languageUzbek;

  /// No description provided for @languageRussian.
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get languageRussian;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @loginWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginWelcomeTitle;

  /// No description provided for @loginWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in with your phone number and password.'**
  String get loginWelcomeSubtitle;

  /// No description provided for @loginSidePanelHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your cargo, tracked end to end'**
  String get loginSidePanelHeadline;

  /// No description provided for @loginSidePanelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'ALIGO automatically matches drivers and shipments, then tracks the delivery all the way through.'**
  String get loginSidePanelSubtitle;

  /// No description provided for @registerStepBasicInfo.
  ///
  /// In en, this message translates to:
  /// **'Basic details'**
  String get registerStepBasicInfo;

  /// No description provided for @registerStepVerifyEmail.
  ///
  /// In en, this message translates to:
  /// **'Verify email'**
  String get registerStepVerifyEmail;

  /// No description provided for @registerStepCompleteProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete profile'**
  String get registerStepCompleteProfile;

  /// No description provided for @emailAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddressLabel;

  /// No description provided for @emailAddressHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get emailAddressHint;

  /// No description provided for @continueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with email'**
  String get continueWithEmail;

  /// No description provided for @orContinueWith.
  ///
  /// In en, this message translates to:
  /// **'or continue with'**
  String get orContinueWith;

  /// No description provided for @google.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get google;

  /// No description provided for @apple.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get apple;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get invalidEmail;

  /// No description provided for @googleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed: {error}'**
  String googleSignInFailed(String error);

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Jasur Karimov'**
  String get fullNameHint;

  /// No description provided for @enterFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterFullName;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyEmailTitle;

  /// No description provided for @enterCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code we sent'**
  String get enterCodeTitle;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'We emailed a 6-digit verification code to {email}.'**
  String otpSentTo(String email);

  /// No description provided for @enterSixDigitCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from your email'**
  String get enterSixDigitCode;

  /// No description provided for @verifyAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify & continue'**
  String get verifyAndContinue;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get sending;

  /// No description provided for @resendPrompt.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t get a code? Resend'**
  String get resendPrompt;

  /// No description provided for @newCodeSent.
  ///
  /// In en, this message translates to:
  /// **'A new code has been sent.'**
  String get newCodeSent;

  /// No description provided for @changeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get changeEmail;

  /// No description provided for @themeToggleLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeToggleLabel;

  /// No description provided for @verifyingLabel.
  ///
  /// In en, this message translates to:
  /// **'Verifying...'**
  String get verifyingLabel;

  /// No description provided for @creatingAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Creating account...'**
  String get creatingAccountLabel;

  /// No description provided for @roleSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'How will you use Aligo?'**
  String get roleSelectTitle;

  /// No description provided for @roleSelectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the option that fits you — you\'ll set up the matching details next.'**
  String get roleSelectSubtitle;

  /// No description provided for @driverRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'I drive cargo'**
  String get driverRoleTitle;

  /// No description provided for @driverRoleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register your vehicle and receive matching cargo requests.'**
  String get driverRoleSubtitle;

  /// No description provided for @shipperRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'I send cargo'**
  String get shipperRoleTitle;

  /// No description provided for @shipperRoleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Post shipments and find a driver nearby.'**
  String get shipperRoleSubtitle;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your details to get started.'**
  String get registerSubtitle;

  /// No description provided for @createAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccountButton;

  /// No description provided for @selectRoleRequired.
  ///
  /// In en, this message translates to:
  /// **'Select a role'**
  String get selectRoleRequired;

  /// No description provided for @registrationExpired.
  ///
  /// In en, this message translates to:
  /// **'This session expired. Please verify your email again.'**
  String get registrationExpired;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordHint;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPassword;

  /// No description provided for @passwordConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get passwordConfirmLabel;

  /// No description provided for @enterPasswordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get enterPasswordConfirm;

  /// No description provided for @passwordsDoNotMatchClient.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatchClient;

  /// No description provided for @passwordTooShortClient.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get passwordTooShortClient;

  /// No description provided for @forgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordLink;

  /// No description provided for @noAccountYet.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccountYet;

  /// No description provided for @createAccountLink.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccountLink;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginButton;

  /// No description provided for @loggingInLabel.
  ///
  /// In en, this message translates to:
  /// **'Logging in...'**
  String get loggingInLabel;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @logInLink.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logInLink;

  /// No description provided for @phoneNumberHint.
  ///
  /// In en, this message translates to:
  /// **'+998 90 123 45 67'**
  String get phoneNumberHint;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number and we\'ll send a verification code to the email on your account.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @sendCodeButton.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCodeButton;

  /// No description provided for @sendingCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get sendingCodeLabel;

  /// No description provided for @newPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new password'**
  String get newPasswordTitle;

  /// No description provided for @newPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password for your account.'**
  String get newPasswordSubtitle;

  /// No description provided for @resetPasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPasswordButton;

  /// No description provided for @resettingPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Resetting...'**
  String get resettingPasswordLabel;

  /// No description provided for @backToLoginLink.
  ///
  /// In en, this message translates to:
  /// **'Back to login'**
  String get backToLoginLink;

  /// No description provided for @otpSentToEmailOnFile.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to the email on your account.'**
  String get otpSentToEmailOnFile;

  /// No description provided for @changePhoneLink.
  ///
  /// In en, this message translates to:
  /// **'Change phone number'**
  String get changePhoneLink;

  /// No description provided for @retryAfterSecondsMessage.
  ///
  /// In en, this message translates to:
  /// **'Please wait {seconds}s before requesting another code.'**
  String retryAfterSecondsMessage(int seconds);

  /// No description provided for @changePasswordMenuLabel.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordMenuLabel;

  /// No description provided for @setPasswordMenuLabel.
  ///
  /// In en, this message translates to:
  /// **'Set a password'**
  String get setPasswordMenuLabel;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordTitle;

  /// No description provided for @setPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a password'**
  String get setPasswordTitle;

  /// No description provided for @setPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a password so you can log in with your phone number.'**
  String get setPasswordSubtitle;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPasswordLabel;

  /// No description provided for @enterCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get enterCurrentPassword;

  /// No description provided for @passwordChangedMessage.
  ///
  /// In en, this message translates to:
  /// **'Password updated.'**
  String get passwordChangedMessage;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @savingLabel.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get savingLabel;

  /// No description provided for @driverProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver profile'**
  String get driverProfileTitle;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileTitle;

  /// No description provided for @shipperProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Shipper profile'**
  String get shipperProfileTitle;

  /// No description provided for @tellUsAboutYourself.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself'**
  String get tellUsAboutYourself;

  /// No description provided for @phoneNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumberLabel;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get enterPhoneNumber;

  /// No description provided for @homeAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Home address'**
  String get homeAddressLabel;

  /// No description provided for @enterAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter your address'**
  String get enterAddress;

  /// No description provided for @ageLabel.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get ageLabel;

  /// No description provided for @enterValidAge.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid age'**
  String get enterValidAge;

  /// No description provided for @vehicleInfo.
  ///
  /// In en, this message translates to:
  /// **'Vehicle info'**
  String get vehicleInfo;

  /// No description provided for @brandModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Brand & model'**
  String get brandModelLabel;

  /// No description provided for @enterBrandModel.
  ///
  /// In en, this message translates to:
  /// **'Enter the vehicle brand/model'**
  String get enterBrandModel;

  /// No description provided for @colorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get colorLabel;

  /// No description provided for @colorHintExample.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get colorHintExample;

  /// No description provided for @enterColor.
  ///
  /// In en, this message translates to:
  /// **'Enter the vehicle color'**
  String get enterColor;

  /// No description provided for @plateNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Plate number'**
  String get plateNumberLabel;

  /// No description provided for @enterPlateNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter the plate number'**
  String get enterPlateNumber;

  /// No description provided for @sizeCapacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Body type / size'**
  String get sizeCapacityLabel;

  /// No description provided for @sizeCapacityHintExample.
  ///
  /// In en, this message translates to:
  /// **'Enclosed van, medium size'**
  String get sizeCapacityHintExample;

  /// No description provided for @enterVehicleSize.
  ///
  /// In en, this message translates to:
  /// **'Enter the vehicle size'**
  String get enterVehicleSize;

  /// No description provided for @vehicleCapacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Load capacity (tons)'**
  String get vehicleCapacityLabel;

  /// No description provided for @vehicleCapacityHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 3.5'**
  String get vehicleCapacityHint;

  /// No description provided for @enterValidCapacity.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid capacity (up to 200 tons)'**
  String get enterValidCapacity;

  /// No description provided for @additionalAmenities.
  ///
  /// In en, this message translates to:
  /// **'Additional amenities'**
  String get additionalAmenities;

  /// No description provided for @saveAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get saveAndContinue;

  /// No description provided for @whereToSendCargo.
  ///
  /// In en, this message translates to:
  /// **'Where to send your cargo?'**
  String get whereToSendCargo;

  /// No description provided for @findNearbyLoads.
  ///
  /// In en, this message translates to:
  /// **'Find nearby loads'**
  String get findNearbyLoads;

  /// No description provided for @premiumLogisticsAccount.
  ///
  /// In en, this message translates to:
  /// **'Premium logistics account'**
  String get premiumLogisticsAccount;

  /// No description provided for @aligoCargo.
  ///
  /// In en, this message translates to:
  /// **'Aligo Cargo'**
  String get aligoCargo;

  /// No description provided for @myShipments.
  ///
  /// In en, this message translates to:
  /// **'My Shipments'**
  String get myShipments;

  /// No description provided for @myDeliveries.
  ///
  /// In en, this message translates to:
  /// **'My Deliveries'**
  String get myDeliveries;

  /// No description provided for @paymentsInvoices.
  ///
  /// In en, this message translates to:
  /// **'Payments & Invoices'**
  String get paymentsInvoices;

  /// No description provided for @noPaymentHistory.
  ///
  /// In en, this message translates to:
  /// **'No completed transactions yet.'**
  String get noPaymentHistory;

  /// No description provided for @totalSpentAllTime.
  ///
  /// In en, this message translates to:
  /// **'Total spent'**
  String get totalSpentAllTime;

  /// No description provided for @totalEarnedAllTime.
  ///
  /// In en, this message translates to:
  /// **'Total earned'**
  String get totalEarnedAllTime;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @supportIntro.
  ///
  /// In en, this message translates to:
  /// **'Have a question about Aligo? Ask it here.'**
  String get supportIntro;

  /// No description provided for @supportInputHint.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get supportInputHint;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @appearanceSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceSectionTitle;

  /// No description provided for @themeSystemLabel.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystemLabel;

  /// No description provided for @themeLightLabel.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLightLabel;

  /// No description provided for @themeDarkLabel.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDarkLabel;

  /// No description provided for @postShipmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Post a shipment'**
  String get postShipmentTitle;

  /// No description provided for @whatAreYouSending.
  ///
  /// In en, this message translates to:
  /// **'What are you sending?'**
  String get whatAreYouSending;

  /// No description provided for @cargoTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Cargo type'**
  String get cargoTypeLabel;

  /// No description provided for @chooseCargoType.
  ///
  /// In en, this message translates to:
  /// **'Choose a cargo type'**
  String get chooseCargoType;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Extra details for the driver'**
  String get descriptionHint;

  /// No description provided for @pickupLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup location'**
  String get pickupLocationLabel;

  /// No description provided for @dropoffLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Dropoff location'**
  String get dropoffLocationLabel;

  /// No description provided for @tapToSearchAddress.
  ///
  /// In en, this message translates to:
  /// **'Tap to search an address'**
  String get tapToSearchAddress;

  /// No description provided for @specialRequirements.
  ///
  /// In en, this message translates to:
  /// **'Special requirements (optional)'**
  String get specialRequirements;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price you\'ll pay'**
  String get priceLabel;

  /// No description provided for @priceHint.
  ///
  /// In en, this message translates to:
  /// **'500000'**
  String get priceHint;

  /// No description provided for @enterValidPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid price'**
  String get enterValidPrice;

  /// No description provided for @estimatingPrice.
  ///
  /// In en, this message translates to:
  /// **'Calculating suggested price...'**
  String get estimatingPrice;

  /// No description provided for @priceEstimateSummary.
  ///
  /// In en, this message translates to:
  /// **'{distance} km • suggested: {price} {currency}'**
  String priceEstimateSummary(String distance, String price, String currency);

  /// No description provided for @currencyUzs.
  ///
  /// In en, this message translates to:
  /// **'UZS'**
  String get currencyUzs;

  /// No description provided for @postShipmentButton.
  ///
  /// In en, this message translates to:
  /// **'Post shipment'**
  String get postShipmentButton;

  /// No description provided for @choosePickupDropoff.
  ///
  /// In en, this message translates to:
  /// **'Choose a pickup and dropoff location'**
  String get choosePickupDropoff;

  /// No description provided for @searchAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Search for an address'**
  String get searchAddressHint;

  /// No description provided for @pickupAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup address'**
  String get pickupAddressTitle;

  /// No description provided for @dropoffAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Dropoff address'**
  String get dropoffAddressTitle;

  /// No description provided for @surchargeAmount.
  ///
  /// In en, this message translates to:
  /// **'+{amount} {currency}'**
  String surchargeAmount(String amount, String currency);

  /// No description provided for @surchargePerKmAmount.
  ///
  /// In en, this message translates to:
  /// **'+{amount} {currency}/km'**
  String surchargePerKmAmount(String amount, String currency);

  /// No description provided for @selectedExtrasTotalPerKm.
  ///
  /// In en, this message translates to:
  /// **'Selected extras total: +{amount} {currency}/km'**
  String selectedExtrasTotalPerKm(String amount, String currency);

  /// No description provided for @selectedExtrasTotalForRoute.
  ///
  /// In en, this message translates to:
  /// **'Selected extras total: +{amount} {currency}/km — +{total} {currency} for this route'**
  String selectedExtrasTotalForRoute(
    String amount,
    String currency,
    String total,
  );

  /// No description provided for @weightOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight (optional, tons)'**
  String get weightOptionalLabel;

  /// No description provided for @weightHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 3.5'**
  String get weightHint;

  /// No description provided for @enterValidWeight.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid weight (up to 200 tons)'**
  String get enterValidWeight;

  /// No description provided for @pickupDeadlineLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup deadline (optional)'**
  String get pickupDeadlineLabel;

  /// No description provided for @choosePickupDeadlineHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose a date & time'**
  String get choosePickupDeadlineHint;

  /// No description provided for @clearPickupDeadline.
  ///
  /// In en, this message translates to:
  /// **'Clear deadline'**
  String get clearPickupDeadline;

  /// No description provided for @contactPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact phone (optional)'**
  String get contactPhoneLabel;

  /// No description provided for @contactPhone2Label.
  ///
  /// In en, this message translates to:
  /// **'Additional phone (optional)'**
  String get contactPhone2Label;

  /// No description provided for @contactPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'+998 90 123 45 67'**
  String get contactPhoneHint;

  /// No description provided for @cargoGeneral.
  ///
  /// In en, this message translates to:
  /// **'General cargo'**
  String get cargoGeneral;

  /// No description provided for @cargoFurniture.
  ///
  /// In en, this message translates to:
  /// **'Furniture'**
  String get cargoFurniture;

  /// No description provided for @cargoConstruction.
  ///
  /// In en, this message translates to:
  /// **'Construction materials'**
  String get cargoConstruction;

  /// No description provided for @cargoPerishable.
  ///
  /// In en, this message translates to:
  /// **'Food / perishable'**
  String get cargoPerishable;

  /// No description provided for @cargoEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment / machinery'**
  String get cargoEquipment;

  /// No description provided for @amenityRefrigerated.
  ///
  /// In en, this message translates to:
  /// **'Refrigerated'**
  String get amenityRefrigerated;

  /// No description provided for @amenitySideRearTent.
  ///
  /// In en, this message translates to:
  /// **'Side/rear opening tent'**
  String get amenitySideRearTent;

  /// No description provided for @amenityLift.
  ///
  /// In en, this message translates to:
  /// **'Lift'**
  String get amenityLift;

  /// No description provided for @amenityTieDownStraps.
  ///
  /// In en, this message translates to:
  /// **'Tie-down straps included'**
  String get amenityTieDownStraps;

  /// No description provided for @nearbyLoadsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby loads'**
  String get nearbyLoadsTitle;

  /// No description provided for @returnTripLoadsTitle.
  ///
  /// In en, this message translates to:
  /// **'Loads near your drop-off'**
  String get returnTripLoadsTitle;

  /// No description provided for @returnLoadsTitle.
  ///
  /// In en, this message translates to:
  /// **'Don\'t drive back empty!'**
  String get returnLoadsTitle;

  /// No description provided for @returnLoadsBody.
  ///
  /// In en, this message translates to:
  /// **'{count} open load(s) near {location}.'**
  String returnLoadsBody(int count, String location);

  /// No description provided for @returnLoadsView.
  ///
  /// In en, this message translates to:
  /// **'View loads'**
  String get returnLoadsView;

  /// No description provided for @returnLoadsDismiss.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get returnLoadsDismiss;

  /// No description provided for @loadAccepted.
  ///
  /// In en, this message translates to:
  /// **'Load accepted!'**
  String get loadAccepted;

  /// No description provided for @alreadyTaken.
  ///
  /// In en, this message translates to:
  /// **'Already taken by another driver.'**
  String get alreadyTaken;

  /// No description provided for @noOpenLoads.
  ///
  /// In en, this message translates to:
  /// **'No open loads nearby right now.'**
  String get noOpenLoads;

  /// No description provided for @kmAway.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String kmAway(String km);

  /// No description provided for @acceptButton.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get acceptButton;

  /// No description provided for @myShipmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'My shipments'**
  String get myShipmentsTitle;

  /// No description provided for @postNewLoad.
  ///
  /// In en, this message translates to:
  /// **'Post new load'**
  String get postNewLoad;

  /// No description provided for @noShipmentsYet.
  ///
  /// In en, this message translates to:
  /// **'No shipments posted yet.'**
  String get noShipmentsYet;

  /// No description provided for @shipmentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Shipment cancelled.'**
  String get shipmentCancelled;

  /// No description provided for @thanksForRating.
  ///
  /// In en, this message translates to:
  /// **'Thanks for rating!'**
  String get thanksForRating;

  /// No description provided for @rateDriverTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate the driver'**
  String get rateDriverTitle;

  /// No description provided for @cancelShipment.
  ///
  /// In en, this message translates to:
  /// **'Cancel shipment'**
  String get cancelShipment;

  /// No description provided for @ratedDriverStars.
  ///
  /// In en, this message translates to:
  /// **'You rated the driver {stars}★'**
  String ratedDriverStars(int stars);

  /// No description provided for @rateDriverButton.
  ///
  /// In en, this message translates to:
  /// **'Rate driver'**
  String get rateDriverButton;

  /// No description provided for @driverFallback.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get driverFallback;

  /// No description provided for @shipmentDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shipment details'**
  String get shipmentDetailsTitle;

  /// No description provided for @editShipmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit shipment'**
  String get editShipmentTitle;

  /// No description provided for @editButton.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editButton;

  /// No description provided for @saveChangesButton.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChangesButton;

  /// No description provided for @shipmentUpdated.
  ///
  /// In en, this message translates to:
  /// **'Shipment updated.'**
  String get shipmentUpdated;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @noDescriptionProvided.
  ///
  /// In en, this message translates to:
  /// **'No description provided.'**
  String get noDescriptionProvided;

  /// No description provided for @priceOnlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceOnlyLabel;

  /// No description provided for @postedOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Posted on {date}'**
  String postedOnLabel(String date);

  /// No description provided for @trackShipmentButton.
  ///
  /// In en, this message translates to:
  /// **'Track shipment'**
  String get trackShipmentButton;

  /// No description provided for @editLockedNotice.
  ///
  /// In en, this message translates to:
  /// **'This shipment can no longer be edited — a driver has already accepted it.'**
  String get editLockedNotice;

  /// No description provided for @cancelAcceptedListingTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this shipment?'**
  String get cancelAcceptedListingTitle;

  /// No description provided for @cancelAcceptedListingBody.
  ///
  /// In en, this message translates to:
  /// **'A driver has already accepted this load. Cancelling will notify them and unassign it from them.'**
  String get cancelAcceptedListingBody;

  /// No description provided for @confirmCancelListing.
  ///
  /// In en, this message translates to:
  /// **'Yes, cancel it'**
  String get confirmCancelListing;

  /// No description provided for @myDeliveriesTitle.
  ///
  /// In en, this message translates to:
  /// **'My deliveries'**
  String get myDeliveriesTitle;

  /// No description provided for @noDeliveriesYet.
  ///
  /// In en, this message translates to:
  /// **'No accepted deliveries yet.'**
  String get noDeliveriesYet;

  /// No description provided for @locationPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Location permission is required to share.'**
  String get locationPermissionRequired;

  /// No description provided for @markedPickedUp.
  ///
  /// In en, this message translates to:
  /// **'Marked as picked up.'**
  String get markedPickedUp;

  /// No description provided for @markedDelivered.
  ///
  /// In en, this message translates to:
  /// **'Marked as delivered!'**
  String get markedDelivered;

  /// No description provided for @deliveryReleased.
  ///
  /// In en, this message translates to:
  /// **'Delivery released back to the pool.'**
  String get deliveryReleased;

  /// No description provided for @rateShipperTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate the shipper'**
  String get rateShipperTitle;

  /// No description provided for @sharingLiveLocation.
  ///
  /// In en, this message translates to:
  /// **'Sharing live location'**
  String get sharingLiveLocation;

  /// No description provided for @shareMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Share my location'**
  String get shareMyLocation;

  /// No description provided for @sharingStopsIfLeave.
  ///
  /// In en, this message translates to:
  /// **'Sharing stops if you leave this screen.'**
  String get sharingStopsIfLeave;

  /// No description provided for @pickedUpCargo.
  ///
  /// In en, this message translates to:
  /// **'Picked up cargo'**
  String get pickedUpCargo;

  /// No description provided for @markAsDelivered.
  ///
  /// In en, this message translates to:
  /// **'Mark as delivered'**
  String get markAsDelivered;

  /// No description provided for @releaseThisDelivery.
  ///
  /// In en, this message translates to:
  /// **'Release this delivery'**
  String get releaseThisDelivery;

  /// No description provided for @ratedShipperStars.
  ///
  /// In en, this message translates to:
  /// **'You rated the shipper {stars}★'**
  String ratedShipperStars(int stars);

  /// No description provided for @rateShipperButton.
  ///
  /// In en, this message translates to:
  /// **'Rate shipper'**
  String get rateShipperButton;

  /// No description provided for @shipperFallback.
  ///
  /// In en, this message translates to:
  /// **'Shipper'**
  String get shipperFallback;

  /// No description provided for @waitingForDriverLocation.
  ///
  /// In en, this message translates to:
  /// **'Waiting for driver\'s location...'**
  String get waitingForDriverLocation;

  /// No description provided for @driverLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Driver last seen {seconds}s ago'**
  String driverLastSeen(int seconds);

  /// No description provided for @driverLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get driverLabel;

  /// No description provided for @statusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get statusOpen;

  /// No description provided for @statusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get statusAccepted;

  /// No description provided for @statusInTransit.
  ///
  /// In en, this message translates to:
  /// **'In transit'**
  String get statusInTransit;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @commentOptional.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get commentOptional;

  /// No description provided for @telegramTitle.
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get telegramTitle;

  /// No description provided for @telegramIntro.
  ///
  /// In en, this message translates to:
  /// **'Connect our Telegram bot to get instant notifications when your shipments change status, and to manage loads right from Telegram.'**
  String get telegramIntro;

  /// No description provided for @telegramLinked.
  ///
  /// In en, this message translates to:
  /// **'✅ Telegram is connected'**
  String get telegramLinked;

  /// No description provided for @telegramNotLinked.
  ///
  /// In en, this message translates to:
  /// **'Telegram is not connected yet'**
  String get telegramNotLinked;

  /// No description provided for @telegramConnectButton.
  ///
  /// In en, this message translates to:
  /// **'Connect Telegram'**
  String get telegramConnectButton;

  /// No description provided for @telegramUnlinkButton.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get telegramUnlinkButton;

  /// No description provided for @telegramOpenBotButton.
  ///
  /// In en, this message translates to:
  /// **'Open the bot'**
  String get telegramOpenBotButton;

  /// No description provided for @telegramCodeInstructions.
  ///
  /// In en, this message translates to:
  /// **'Or send this code to the bot manually:'**
  String get telegramCodeInstructions;

  /// No description provided for @telegramCodeExpiry.
  ///
  /// In en, this message translates to:
  /// **'This code expires in {minutes} minutes.'**
  String telegramCodeExpiry(int minutes);

  /// No description provided for @telegramUnlinkedMessage.
  ///
  /// In en, this message translates to:
  /// **'Telegram disconnected.'**
  String get telegramUnlinkedMessage;

  /// No description provided for @telegramCouldNotOpenBot.
  ///
  /// In en, this message translates to:
  /// **'Could not open the bot. Send the code manually instead.'**
  String get telegramCouldNotOpenBot;

  /// No description provided for @telegramBotNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'The Telegram bot isn\'t set up yet — ask the team to add a bot token.'**
  String get telegramBotNotConfigured;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'A new version is available'**
  String get updateAvailableTitle;

  /// No description provided for @updateAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'Aligo {version} is out. Download it to get the latest fixes.'**
  String updateAvailableBody(String version);

  /// No description provided for @updateDownloadButton.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get updateDownloadButton;

  /// No description provided for @getAndroidApp.
  ///
  /// In en, this message translates to:
  /// **'Get the Android app'**
  String get getAndroidApp;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @logoutConfirmText.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logoutConfirmText;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navLoads.
  ///
  /// In en, this message translates to:
  /// **'Loads'**
  String get navLoads;

  /// No description provided for @navMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navMovePosition.
  ///
  /// In en, this message translates to:
  /// **'Move menu'**
  String get navMovePosition;

  /// No description provided for @navPositionLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get navPositionLeft;

  /// No description provided for @navPositionRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get navPositionRight;

  /// No description provided for @navPositionTop.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get navPositionTop;

  /// No description provided for @navPositionBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get navPositionBottom;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find the best driver for your cargo'**
  String get welcomeSubtitle;

  /// No description provided for @greetingTitle.
  ///
  /// In en, this message translates to:
  /// **'Hello!'**
  String get greetingTitle;

  /// No description provided for @greetingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We found loads matching you'**
  String get greetingSubtitle;

  /// No description provided for @nearbyDriversTitle.
  ///
  /// In en, this message translates to:
  /// **'Drivers near you today'**
  String get nearbyDriversTitle;

  /// No description provided for @nearbyCargoTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby loads'**
  String get nearbyCargoTitle;

  /// No description provided for @matchedCargoTitle.
  ///
  /// In en, this message translates to:
  /// **'Loads matching you'**
  String get matchedCargoTitle;

  /// No description provided for @urgentCargoTitle.
  ///
  /// In en, this message translates to:
  /// **'Urgent cargo'**
  String get urgentCargoTitle;

  /// No description provided for @trendingRoutesTitle.
  ///
  /// In en, this message translates to:
  /// **'Trending routes'**
  String get trendingRoutesTitle;

  /// No description provided for @priceAnalyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Market prices'**
  String get priceAnalyticsTitle;

  /// No description provided for @myRouteTitle.
  ///
  /// In en, this message translates to:
  /// **'Your route'**
  String get myRouteTitle;

  /// No description provided for @availableCapacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Available capacity'**
  String get availableCapacityLabel;

  /// No description provided for @distanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distanceLabel;

  /// No description provided for @contactButton.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactButton;

  /// No description provided for @avgPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Average price'**
  String get avgPriceLabel;

  /// No description provided for @lowestPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Lowest'**
  String get lowestPriceLabel;

  /// No description provided for @highestPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get highestPriceLabel;

  /// No description provided for @tonsValue.
  ///
  /// In en, this message translates to:
  /// **'{tons} t'**
  String tonsValue(String tons);

  /// No description provided for @kmValue.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String kmValue(String km);

  /// No description provided for @priceValue.
  ///
  /// In en, this message translates to:
  /// **'{price} UZS'**
  String priceValue(String price);

  /// No description provided for @cargoCountValue.
  ///
  /// In en, this message translates to:
  /// **'{count} loads'**
  String cargoCountValue(int count);

  /// No description provided for @driverCountValue.
  ///
  /// In en, this message translates to:
  /// **'{count} drivers'**
  String driverCountValue(int count);

  /// No description provided for @availabilityOnlineTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re online'**
  String get availabilityOnlineTitle;

  /// No description provided for @availabilityOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Go online to appear to nearby shippers'**
  String get availabilityOfflineTitle;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get noNotifications;

  /// No description provided for @todayAroundYouLabel.
  ///
  /// In en, this message translates to:
  /// **'Today around you'**
  String get todayAroundYouLabel;

  /// No description provided for @summaryDriversLabel.
  ///
  /// In en, this message translates to:
  /// **'drivers'**
  String get summaryDriversLabel;

  /// No description provided for @summaryCargoLabel.
  ///
  /// In en, this message translates to:
  /// **'cargo requests'**
  String get summaryCargoLabel;

  /// No description provided for @summaryUrgentLabel.
  ///
  /// In en, this message translates to:
  /// **'urgent'**
  String get summaryUrgentLabel;

  /// No description provided for @greetingMorningValue.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String greetingMorningValue(String name);

  /// No description provided for @greetingAfternoonValue.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String greetingAfternoonValue(String name);

  /// No description provided for @greetingEveningValue.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String greetingEveningValue(String name);

  /// No description provided for @smartSearchShipperHint.
  ///
  /// In en, this message translates to:
  /// **'Where do you want to send cargo?'**
  String get smartSearchShipperHint;

  /// No description provided for @smartSearchDriverHint.
  ///
  /// In en, this message translates to:
  /// **'Find your next load'**
  String get smartSearchDriverHint;

  /// No description provided for @aiMatchLabel.
  ///
  /// In en, this message translates to:
  /// **'AI Match'**
  String get aiMatchLabel;

  /// No description provided for @aiMatchPercentValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}% match'**
  String aiMatchPercentValue(int percent);

  /// No description provided for @aiMatchNearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get aiMatchNearby;

  /// No description provided for @aiMatchHighRating.
  ///
  /// In en, this message translates to:
  /// **'High rating'**
  String get aiMatchHighRating;

  /// No description provided for @aiMatchRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get aiMatchRecommended;

  /// No description provided for @onlineStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineStatusLabel;

  /// No description provided for @reviewsCountValue.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String reviewsCountValue(int count);

  /// No description provided for @etaLabel.
  ///
  /// In en, this message translates to:
  /// **'ETA'**
  String get etaLabel;

  /// No description provided for @etaHoursMinutesValue.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String etaHoursMinutesValue(int hours, int minutes);

  /// No description provided for @etaMinutesOnlyValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String etaMinutesOnlyValue(int minutes);

  /// No description provided for @countdownOverdue.
  ///
  /// In en, this message translates to:
  /// **'Deadline passed'**
  String get countdownOverdue;

  /// No description provided for @countdownHoursMinutesValue.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m left'**
  String countdownHoursMinutesValue(int hours, int minutes);

  /// No description provided for @countdownMinutesOnlyValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m left'**
  String countdownMinutesOnlyValue(int minutes);

  /// No description provided for @priceChangePercentValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}% vs last week'**
  String priceChangePercentValue(String percent);

  /// No description provided for @trendingRoutesMapHint.
  ///
  /// In en, this message translates to:
  /// **'Route activity'**
  String get trendingRoutesMapHint;

  /// No description provided for @marketOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Market'**
  String get marketOverviewTitle;

  /// No description provided for @monthlyStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get monthlyStatsTitle;

  /// No description provided for @monthlyEarningsLabel.
  ///
  /// In en, this message translates to:
  /// **'You earned'**
  String get monthlyEarningsLabel;

  /// No description provided for @monthlySpendingLabel.
  ///
  /// In en, this message translates to:
  /// **'You spent'**
  String get monthlySpendingLabel;

  /// No description provided for @monthlyDeliveriesCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get monthlyDeliveriesCountLabel;

  /// No description provided for @monthlyShipmentsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Shipments'**
  String get monthlyShipmentsCountLabel;

  /// No description provided for @activeCargoLabel.
  ///
  /// In en, this message translates to:
  /// **'Active Cargo'**
  String get activeCargoLabel;

  /// No description provided for @activeDriversLabel.
  ///
  /// In en, this message translates to:
  /// **'Active Drivers'**
  String get activeDriversLabel;

  /// No description provided for @mostPopularRouteLabel.
  ///
  /// In en, this message translates to:
  /// **'Most Popular Route'**
  String get mostPopularRouteLabel;

  /// No description provided for @emptyNearbyDrivers.
  ///
  /// In en, this message translates to:
  /// **'No drivers online near you yet. Check back shortly.'**
  String get emptyNearbyDrivers;

  /// No description provided for @emptyNearbyCargo.
  ///
  /// In en, this message translates to:
  /// **'No open loads near you right now.'**
  String get emptyNearbyCargo;

  /// No description provided for @emptyMatchedCargo.
  ///
  /// In en, this message translates to:
  /// **'No matching loads right now — we\'ll notify you when one appears.'**
  String get emptyMatchedCargo;

  /// No description provided for @emptyUrgentCargo.
  ///
  /// In en, this message translates to:
  /// **'No urgent pickups right now.'**
  String get emptyUrgentCargo;

  /// No description provided for @relativeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get relativeJustNow;

  /// No description provided for @relativeMinutesAgoValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min ago'**
  String relativeMinutesAgoValue(int minutes);

  /// No description provided for @relativeHoursAgoValue.
  ///
  /// In en, this message translates to:
  /// **'{hours}h ago'**
  String relativeHoursAgoValue(int hours);

  /// No description provided for @relativeDaysAgoValue.
  ///
  /// In en, this message translates to:
  /// **'{days}d ago'**
  String relativeDaysAgoValue(int days);

  /// No description provided for @fabPostCargoLabel.
  ///
  /// In en, this message translates to:
  /// **'Post Cargo'**
  String get fabPostCargoLabel;

  /// No description provided for @fabPublishRouteLabel.
  ///
  /// In en, this message translates to:
  /// **'Publish Route'**
  String get fabPublishRouteLabel;

  /// No description provided for @availabilitySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Go online'**
  String get availabilitySheetTitle;

  /// No description provided for @availabilityOriginLabel.
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get availabilityOriginLabel;

  /// No description provided for @availabilityOriginKnown.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get availabilityOriginKnown;

  /// No description provided for @availabilityOriginUnknown.
  ///
  /// In en, this message translates to:
  /// **'Location unavailable'**
  String get availabilityOriginUnknown;

  /// No description provided for @availabilityDepartsAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Departure time'**
  String get availabilityDepartsAtLabel;

  /// No description provided for @availabilityDepartsAtHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get availabilityDepartsAtHint;

  /// No description provided for @availabilityPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get availabilityPriceLabel;

  /// No description provided for @availabilityNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Additional notes'**
  String get availabilityNotesLabel;

  /// No description provided for @comingSoonLabel.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonLabel;

  /// No description provided for @availabilityGoOnlineButton.
  ///
  /// In en, this message translates to:
  /// **'Go online'**
  String get availabilityGoOnlineButton;

  /// No description provided for @detailsButton.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailsButton;

  /// No description provided for @searchHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Where are you sending your cargo?'**
  String get searchHeroTitle;

  /// No description provided for @destinationLabel.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destinationLabel;

  /// No description provided for @weightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weightLabel;

  /// No description provided for @searchButton.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchButton;

  /// No description provided for @aligoTagline.
  ///
  /// In en, this message translates to:
  /// **'You don\'t search. ALIGO finds.'**
  String get aligoTagline;

  /// No description provided for @aligoTaglineSub.
  ///
  /// In en, this message translates to:
  /// **'You don\'t manage logistics. ALIGO manages it.'**
  String get aligoTaglineSub;

  /// No description provided for @dispatchStatusSearchingTitle.
  ///
  /// In en, this message translates to:
  /// **'ALIGO is searching...'**
  String get dispatchStatusSearchingTitle;

  /// No description provided for @dispatchStatusSearchingBody.
  ///
  /// In en, this message translates to:
  /// **'Looking for the best driver for your cargo.'**
  String get dispatchStatusSearchingBody;

  /// No description provided for @dispatchStatusOfferSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Offer sent'**
  String get dispatchStatusOfferSentTitle;

  /// No description provided for @dispatchStatusOfferSentBody.
  ///
  /// In en, this message translates to:
  /// **'{count} drivers analyzed — waiting for a response.'**
  String dispatchStatusOfferSentBody(int count);

  /// No description provided for @dispatchStatusMatchedTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver found!'**
  String get dispatchStatusMatchedTitle;

  /// No description provided for @dispatchStatusExhaustedTitle.
  ///
  /// In en, this message translates to:
  /// **'No auto-match yet'**
  String get dispatchStatusExhaustedTitle;

  /// No description provided for @dispatchStatusExhaustedBody.
  ///
  /// In en, this message translates to:
  /// **'Browse manually to find a driver yourself.'**
  String get dispatchStatusExhaustedBody;

  /// No description provided for @dispatchDriversAnalyzedLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} drivers analyzed'**
  String dispatchDriversAnalyzedLabel(int count);

  /// No description provided for @browseManuallyLabel.
  ///
  /// In en, this message translates to:
  /// **'Browse manually'**
  String get browseManuallyLabel;

  /// No description provided for @autoDispatchToggleLabel.
  ///
  /// In en, this message translates to:
  /// **'Let ALIGO find a driver automatically'**
  String get autoDispatchToggleLabel;

  /// No description provided for @autoDispatchExplainer.
  ///
  /// In en, this message translates to:
  /// **'ALIGO will rank eligible drivers and send offers on your behalf.'**
  String get autoDispatchExplainer;

  /// No description provided for @maxPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Maximum price'**
  String get maxPriceLabel;

  /// No description provided for @minDriverRatingLabel.
  ///
  /// In en, this message translates to:
  /// **'Minimum driver rating'**
  String get minDriverRatingLabel;

  /// No description provided for @dispatchBatchSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Offers per round'**
  String get dispatchBatchSizeLabel;

  /// No description provided for @driverPreferencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Dispatch preferences'**
  String get driverPreferencesTitle;

  /// No description provided for @autoOffersEnabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Receive automatic offers'**
  String get autoOffersEnabledLabel;

  /// No description provided for @minPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Minimum acceptable price'**
  String get minPriceLabel;

  /// No description provided for @maxDistanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Maximum pickup distance (km)'**
  String get maxDistanceLabel;

  /// No description provided for @preferredRegionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Preferred regions/routes'**
  String get preferredRegionsLabel;

  /// No description provided for @preferredRegionsHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Samarkand, Bukhara'**
  String get preferredRegionsHint;

  /// No description provided for @workingHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Working hours'**
  String get workingHoursLabel;

  /// No description provided for @savePreferencesButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get savePreferencesButton;

  /// No description provided for @preferencesSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Preferences saved.'**
  String get preferencesSavedMessage;

  /// No description provided for @newOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'New offer from ALIGO'**
  String get newOfferTitle;

  /// No description provided for @offerMatchLabel.
  ///
  /// In en, this message translates to:
  /// **'Match'**
  String get offerMatchLabel;

  /// No description provided for @offerAcceptButton.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get offerAcceptButton;

  /// No description provided for @offerDeclineButton.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get offerDeclineButton;

  /// No description provided for @offerExpiresInLabel.
  ///
  /// In en, this message translates to:
  /// **'Expires in {minutes} min'**
  String offerExpiresInLabel(int minutes);

  /// No description provided for @offerNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This offer is no longer available.'**
  String get offerNoLongerAvailable;

  /// No description provided for @offerAcceptedMessage.
  ///
  /// In en, this message translates to:
  /// **'Offer accepted!'**
  String get offerAcceptedMessage;

  /// No description provided for @offerDeclinedMessage.
  ///
  /// In en, this message translates to:
  /// **'Offer declined.'**
  String get offerDeclinedMessage;

  /// No description provided for @pendingOffersLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending offers'**
  String get pendingOffersLabel;

  /// No description provided for @noPendingOffers.
  ///
  /// In en, this message translates to:
  /// **'No pending offers right now.'**
  String get noPendingOffers;

  /// No description provided for @onboardingStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingStepOf(int current, int total);

  /// No description provided for @profileFormSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We use these details to match you with the right partners. You can change them anytime from your profile.'**
  String get profileFormSubtitle;

  /// No description provided for @personalInfoSection.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get personalInfoSection;

  /// No description provided for @personalInfoSectionHint.
  ///
  /// In en, this message translates to:
  /// **'How others see you and get in touch'**
  String get personalInfoSectionHint;

  /// No description provided for @vehicleInfoHint.
  ///
  /// In en, this message translates to:
  /// **'Used to match you with loads that fit your vehicle'**
  String get vehicleInfoHint;

  /// No description provided for @amenitiesHint.
  ///
  /// In en, this message translates to:
  /// **'Select everything your vehicle has'**
  String get amenitiesHint;

  /// No description provided for @previewCaption.
  ///
  /// In en, this message translates to:
  /// **'This is how partners will see you'**
  String get previewCaption;

  /// No description provided for @newMemberBadge.
  ///
  /// In en, this message translates to:
  /// **'New member'**
  String get newMemberBadge;

  /// No description provided for @ageYears.
  ///
  /// In en, this message translates to:
  /// **'{age} y.o.'**
  String ageYears(String age);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
