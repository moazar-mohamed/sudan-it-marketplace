import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Sudan ICT Marketplace'**
  String get appName;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get commonSaveChanges;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get commonDeactivate;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get commonLoading;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @commonCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get commonCopy;

  /// No description provided for @commonQuantityIncrease.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get commonQuantityIncrease;

  /// No description provided for @commonQuantityDecrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get commonQuantityDecrease;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonOr.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get commonOr;

  /// No description provided for @commonOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get commonOptional;

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @commonSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get commonSignOut;

  /// No description provided for @commonNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get commonNotifications;

  /// No description provided for @commonShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get commonShowPassword;

  /// No description provided for @commonHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get commonHidePassword;

  /// No description provided for @commonLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get commonLanguage;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the language of the app'**
  String get settingsLanguageSubtitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @settingsLanguageSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'The language was changed on this device, but could not be saved to your account yet.'**
  String get settingsLanguageSyncFailed;

  /// No description provided for @settingsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferences;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsAppearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how the app looks'**
  String get settingsAppearanceSubtitle;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsPushTitle.
  ///
  /// In en, this message translates to:
  /// **'Phone notifications'**
  String get settingsPushTitle;

  /// No description provided for @settingsPushOn.
  ///
  /// In en, this message translates to:
  /// **'On for this phone'**
  String get settingsPushOn;

  /// No description provided for @settingsPushOff.
  ///
  /// In en, this message translates to:
  /// **'Off for this phone'**
  String get settingsPushOff;

  /// No description provided for @settingsPushBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked in your phone\'s settings. Allow notifications for this app there.'**
  String get settingsPushBlocked;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystem;

  /// No description provided for @themeSystemHint.
  ///
  /// In en, this message translates to:
  /// **'Follows your phone\'s setting'**
  String get themeSystemHint;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @authWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back. Sign in to continue.'**
  String get authWelcomeBack;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get authLogin;

  /// No description provided for @authRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get authRegister;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get authForgotPasswordTitle;

  /// No description provided for @authForgotPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the email you signed up with. We will send you a link to choose a new password.'**
  String get authForgotPasswordBody;

  /// No description provided for @authForgotPasswordSend.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get authForgotPasswordSend;

  /// No description provided for @authForgotPasswordSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get authForgotPasswordSentTitle;

  /// No description provided for @authForgotPasswordSentBody.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for {email}, we sent a link to reset its password. Check your spam folder too.'**
  String authForgotPasswordSentBody(String email);

  /// No description provided for @authForgotPasswordResend.
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get authForgotPasswordResend;

  /// No description provided for @authForgotPasswordResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String authForgotPasswordResendIn(int seconds);

  /// No description provided for @authForgotPasswordBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get authForgotPasswordBackToLogin;

  /// No description provided for @authForgotPasswordFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the reset email. Please try again.'**
  String get authForgotPasswordFailed;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authNoAccount;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccount;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join Sudan ICT Marketplace'**
  String get authJoinTitle;

  /// No description provided for @authCreateAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account to get started.'**
  String get authCreateAccountSubtitle;

  /// No description provided for @authFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get authFullName;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authConfirmPassword;

  /// No description provided for @authPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters.'**
  String get authPasswordHelper;

  /// No description provided for @authEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required.'**
  String get authEmailRequired;

  /// No description provided for @authEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authEmailInvalid;

  /// No description provided for @authPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get authPasswordRequired;

  /// No description provided for @authFullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name is required.'**
  String get authFullNameRequired;

  /// No description provided for @authFullNameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Full name may only contain letters and spaces.'**
  String get authFullNameInvalid;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get authPasswordTooShort;

  /// No description provided for @authConfirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Confirm password is required.'**
  String get authConfirmPasswordRequired;

  /// No description provided for @authPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get authPasswordsMismatch;

  /// No description provided for @authAccountDeactivatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Account deactivated'**
  String get authAccountDeactivatedTitle;

  /// No description provided for @authAccountDeactivatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deactivated. Please contact support to have it reactivated.'**
  String get authAccountDeactivatedMessage;

  /// No description provided for @authAccountDeletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get authAccountDeletedTitle;

  /// No description provided for @authAccountDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'This account was deleted and can no longer be used. If you think this is a mistake, please contact support.'**
  String get authAccountDeletedMessage;

  /// No description provided for @authCompanyNotLinkedTitle.
  ///
  /// In en, this message translates to:
  /// **'Company not linked'**
  String get authCompanyNotLinkedTitle;

  /// No description provided for @authCompanyAdminNotLinked.
  ///
  /// In en, this message translates to:
  /// **'Your company admin account is not linked to a company yet. Please contact the platform administrator.'**
  String get authCompanyAdminNotLinked;

  /// No description provided for @authTechnicianNotLinked.
  ///
  /// In en, this message translates to:
  /// **'Your technician account is not linked to a company yet. Please contact your company administrator.'**
  String get authTechnicianNotLinked;

  /// No description provided for @authPlatformAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Platform Admin'**
  String get authPlatformAdminTitle;

  /// No description provided for @authPlatformAdminMessage.
  ///
  /// In en, this message translates to:
  /// **'Platform administration is managed separately and is not available in this app.'**
  String get authPlatformAdminMessage;

  /// No description provided for @authTechnicianAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Technician account'**
  String get authTechnicianAccountTitle;

  /// No description provided for @authTechnicianNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Your technician account is not yet set up. Please contact your company administrator.'**
  String get authTechnicianNotSetUp;

  /// No description provided for @authTechnicianDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Your technician account has been deactivated. Please contact your company administrator.'**
  String get authTechnicianDeactivated;

  /// No description provided for @authTechnicianLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your technician record. Please try again or contact your company administrator.'**
  String get authTechnicianLoadFailed;

  /// No description provided for @authVerifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get authVerifyEmailTitle;

  /// No description provided for @authVerifyEmailGeneric.
  ///
  /// In en, this message translates to:
  /// **'Please verify your email address before continuing.'**
  String get authVerifyEmailGeneric;

  /// No description provided for @authVerifyEmailSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a verification link to {email}. Please verify your email before continuing.'**
  String authVerifyEmailSent(String email);

  /// No description provided for @authVerifyEmailResent.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent. Please check your inbox.'**
  String get authVerifyEmailResent;

  /// No description provided for @authVerifyEmailStillNot.
  ///
  /// In en, this message translates to:
  /// **'Still not verified. Please tap the link in the email, then try again.'**
  String get authVerifyEmailStillNot;

  /// No description provided for @authVerifiedMyEmail.
  ///
  /// In en, this message translates to:
  /// **'I\'ve verified my email'**
  String get authVerifiedMyEmail;

  /// No description provided for @authResendVerification.
  ///
  /// In en, this message translates to:
  /// **'Resend verification email'**
  String get authResendVerification;

  /// No description provided for @authSignedInTitle.
  ///
  /// In en, this message translates to:
  /// **'You are signed in'**
  String get authSignedInTitle;

  /// No description provided for @authDashboardLater.
  ///
  /// In en, this message translates to:
  /// **'Customer dashboard will be added later.'**
  String get authDashboardLater;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a stronger password.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get authErrorUserDisabled;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait and try again.'**
  String get authErrorTooManyRequests;

  /// No description provided for @authErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Check your connection and try again.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorOperationNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Email and password sign-in is not enabled.'**
  String get authErrorOperationNotAllowed;

  /// No description provided for @authErrorCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was cancelled.'**
  String get authErrorCancelled;

  /// No description provided for @authErrorDifferentCredential.
  ///
  /// In en, this message translates to:
  /// **'An account already exists with a different sign-in method for this email.'**
  String get authErrorDifferentCredential;

  /// No description provided for @authErrorGoogleFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed. Please try again.'**
  String get authErrorGoogleFailed;

  /// No description provided for @authErrorGoogleReauth.
  ///
  /// In en, this message translates to:
  /// **'Google couldn\'t confirm your account on this device. Tap \"Continue with Google\" again. If it keeps happening, open your Google account in the device settings and sign in to it again.'**
  String get authErrorGoogleReauth;

  /// No description provided for @authErrorGoogleConfig.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not set up for this version of the app. Please contact support.'**
  String get authErrorGoogleConfig;

  /// No description provided for @authErrorPopupBlocked.
  ///
  /// In en, this message translates to:
  /// **'Your browser blocked the Google sign-in window. Allow pop-ups for this site and try again.'**
  String get authErrorPopupBlocked;

  /// No description provided for @authErrorUnauthorizedDomain.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not enabled for this website address.'**
  String get authErrorUnauthorizedDomain;

  /// No description provided for @authErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Please try again.'**
  String get authErrorGeneric;

  /// No description provided for @authErrorSendVerification.
  ///
  /// In en, this message translates to:
  /// **'Could not send the verification email. Please try again.'**
  String get authErrorSendVerification;

  /// No description provided for @authErrorNotAuthenticated.
  ///
  /// In en, this message translates to:
  /// **'Not authenticated.'**
  String get authErrorNotAuthenticated;

  /// No description provided for @errorProfileSave.
  ///
  /// In en, this message translates to:
  /// **'Could not save your profile. Please try again.'**
  String get errorProfileSave;

  /// No description provided for @errorProfileLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile. Please try again.'**
  String get errorProfileLoad;

  /// No description provided for @errorProfileLoadDenied.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile: access was denied. Please try again later or contact support.'**
  String get errorProfileLoadDenied;

  /// No description provided for @errorProfileLoadOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile. Check your internet connection and try again.'**
  String get errorProfileLoadOffline;

  /// No description provided for @errorProfileUpdate.
  ///
  /// In en, this message translates to:
  /// **'Could not update your profile. Please try again.'**
  String get errorProfileUpdate;

  /// No description provided for @errorProfileNoEmail.
  ///
  /// In en, this message translates to:
  /// **'Your account has no email on file, so a profile could not be created. Please contact support.'**
  String get errorProfileNoEmail;

  /// No description provided for @errorProfileNotFound.
  ///
  /// In en, this message translates to:
  /// **'Your profile could not be found.'**
  String get errorProfileNotFound;

  /// No description provided for @errorSetupAccount.
  ///
  /// In en, this message translates to:
  /// **'Could not finish setting up your account. Please try again.'**
  String get errorSetupAccount;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do this.'**
  String get errorPermissionDenied;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get errorNetwork;

  /// No description provided for @passwordChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password'**
  String get passwordChangeTitle;

  /// No description provided for @passwordChangeIntro.
  ///
  /// In en, this message translates to:
  /// **'You signed in with a temporary password. Choose your own password to continue.'**
  String get passwordChangeIntro;

  /// No description provided for @passwordChangeTemporary.
  ///
  /// In en, this message translates to:
  /// **'Temporary password'**
  String get passwordChangeTemporary;

  /// No description provided for @passwordChangeNew.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get passwordChangeNew;

  /// No description provided for @passwordChangeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get passwordChangeConfirm;

  /// No description provided for @passwordChangeSubmit.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get passwordChangeSubmit;

  /// No description provided for @passwordChangeCurrentRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your temporary password.'**
  String get passwordChangeCurrentRequired;

  /// No description provided for @passwordChangeNewRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a new password.'**
  String get passwordChangeNewRequired;

  /// No description provided for @passwordChangeTooShort.
  ///
  /// In en, this message translates to:
  /// **'The password must be at least {min} characters.'**
  String passwordChangeTooShort(int min);

  /// No description provided for @passwordChangeMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get passwordChangeMismatch;

  /// No description provided for @passwordErrorCurrentWrong.
  ///
  /// In en, this message translates to:
  /// **'Current password is incorrect.'**
  String get passwordErrorCurrentWrong;

  /// No description provided for @passwordErrorNewWeak.
  ///
  /// In en, this message translates to:
  /// **'New password is too weak. Use at least 6 characters.'**
  String get passwordErrorNewWeak;

  /// No description provided for @passwordErrorRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'Please sign out and sign back in before changing your password.'**
  String get passwordErrorRecentLogin;

  /// No description provided for @passwordErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Could not change password. Please try again.'**
  String get passwordErrorGeneric;

  /// No description provided for @imageLabel.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get imageLabel;

  /// No description provided for @imageAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Image'**
  String get imageAdd;

  /// No description provided for @imageChange.
  ///
  /// In en, this message translates to:
  /// **'Change Image'**
  String get imageChange;

  /// No description provided for @imageChooseFromDevice.
  ///
  /// In en, this message translates to:
  /// **'Choose from device'**
  String get imageChooseFromDevice;

  /// No description provided for @imageTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get imageTakePhoto;

  /// No description provided for @imageUseUrl.
  ///
  /// In en, this message translates to:
  /// **'Use image URL'**
  String get imageUseUrl;

  /// No description provided for @imageUrl.
  ///
  /// In en, this message translates to:
  /// **'Image URL'**
  String get imageUrl;

  /// No description provided for @imageUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading image'**
  String get imageUploading;

  /// No description provided for @imageUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to upload image'**
  String get imageUploadFailed;

  /// No description provided for @imageEmptyUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter the image URL.'**
  String get imageEmptyUrl;

  /// No description provided for @imageInvalidUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid image link (http/https).'**
  String get imageInvalidUrl;

  /// No description provided for @imageUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Unsupported image. Use a JPG, PNG, WebP or GIF file.'**
  String get imageUnsupported;

  /// No description provided for @imageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This image is too large. The maximum size is 5 MB.'**
  String get imageTooLarge;

  /// No description provided for @imageCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission was denied. Allow camera access in settings to take a photo.'**
  String get imageCameraDenied;

  /// No description provided for @imageGalleryDenied.
  ///
  /// In en, this message translates to:
  /// **'Photo access was denied. Allow photo access in settings to choose an image.'**
  String get imageGalleryDenied;

  /// No description provided for @imageCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera is not available on this device.'**
  String get imageCameraUnavailable;

  /// No description provided for @imagePickFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the image. Please try again.'**
  String get imagePickFailed;

  /// No description provided for @locationTitle.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationTitle;

  /// No description provided for @locationEnterAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter address'**
  String get locationEnterAddress;

  /// No description provided for @locationSelectOnMap.
  ///
  /// In en, this message translates to:
  /// **'Select on Map'**
  String get locationSelectOnMap;

  /// No description provided for @locationUseCurrent.
  ///
  /// In en, this message translates to:
  /// **'Use My Current Location'**
  String get locationUseCurrent;

  /// No description provided for @locationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm Location'**
  String get locationConfirm;

  /// No description provided for @locationChange.
  ///
  /// In en, this message translates to:
  /// **'Change Location'**
  String get locationChange;

  /// No description provided for @locationRemoveMap.
  ///
  /// In en, this message translates to:
  /// **'Remove map location'**
  String get locationRemoveMap;

  /// No description provided for @locationViewOnMap.
  ///
  /// In en, this message translates to:
  /// **'View on Map'**
  String get locationViewOnMap;

  /// No description provided for @locationOpenOrder.
  ///
  /// In en, this message translates to:
  /// **'Open Order Location'**
  String get locationOpenOrder;

  /// No description provided for @locationOpenCompany.
  ///
  /// In en, this message translates to:
  /// **'Open Company Location'**
  String get locationOpenCompany;

  /// No description provided for @locationViewCompany.
  ///
  /// In en, this message translates to:
  /// **'View Company Location'**
  String get locationViewCompany;

  /// No description provided for @locationOpenDelivery.
  ///
  /// In en, this message translates to:
  /// **'Open Delivery Location'**
  String get locationOpenDelivery;

  /// No description provided for @locationSearchAddress.
  ///
  /// In en, this message translates to:
  /// **'Search Address on Map'**
  String get locationSearchAddress;

  /// No description provided for @locationOpenInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps app'**
  String get locationOpenInMaps;

  /// No description provided for @locationSelected.
  ///
  /// In en, this message translates to:
  /// **'Location selected'**
  String get locationSelected;

  /// No description provided for @locationLatShort.
  ///
  /// In en, this message translates to:
  /// **'Lat'**
  String get locationLatShort;

  /// No description provided for @locationLngShort.
  ///
  /// In en, this message translates to:
  /// **'Lng'**
  String get locationLngShort;

  /// No description provided for @locationTapToSelect.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to choose the exact point. Tap again to move it.'**
  String get locationTapToSelect;

  /// No description provided for @locationPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned on map'**
  String get locationPinned;

  /// No description provided for @locationAddressApproximate.
  ///
  /// In en, this message translates to:
  /// **'Written address only (no exact map point)'**
  String get locationAddressApproximate;

  /// No description provided for @locationRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an address or select a location on the map.'**
  String get locationRequired;

  /// No description provided for @locationCouldNotOpenMaps.
  ///
  /// In en, this message translates to:
  /// **'Could not open the maps app.'**
  String get locationCouldNotOpenMaps;

  /// No description provided for @locationServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Location services are turned off. You can still tap the map.'**
  String get locationServiceOff;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied. You can still tap the map or type an address.'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location permission is blocked in settings. You can still tap the map.'**
  String get locationPermissionDeniedForever;

  /// No description provided for @locationCurrentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not get your current location. You can still tap the map.'**
  String get locationCurrentUnavailable;

  /// No description provided for @productPriceOnRequest.
  ///
  /// In en, this message translates to:
  /// **'Price on request'**
  String get productPriceOnRequest;

  /// No description provided for @orderCreateDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to place this order. Please sign in again and try again.'**
  String get orderCreateDenied;

  /// No description provided for @orderCreateNetwork.
  ///
  /// In en, this message translates to:
  /// **'The order could not be confirmed. Check your internet connection and try again.'**
  String get orderCreateNetwork;

  /// No description provided for @orderCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create the order. Please try again.'**
  String get orderCreateFailed;

  /// No description provided for @orderNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Your order could not be confirmed. Check your connection and try again.'**
  String get orderNotConfirmed;

  /// No description provided for @orderProductNoPrice.
  ///
  /// In en, this message translates to:
  /// **'{productName} has no listed price yet. Please contact the company to order it.'**
  String orderProductNoPrice(String productName);

  /// No description provided for @orderPriceChanged.
  ///
  /// In en, this message translates to:
  /// **'The price of {productName} changed before your order was sent, so it was not placed. Go back to see the new price. If you already transferred money, please contact the company.'**
  String orderPriceChanged(String productName);

  /// No description provided for @orderAttachReceiptFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not attach the receipt. Please try again.'**
  String get orderAttachReceiptFailed;

  /// No description provided for @orderFetchFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the order. Please try again.'**
  String get orderFetchFailed;

  /// No description provided for @orderUpdateStatusDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to update the status of this order.'**
  String get orderUpdateStatusDenied;

  /// No description provided for @orderUpdateStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the order status. Please try again.'**
  String get orderUpdateStatusFailed;

  /// No description provided for @orderConfirmPaymentDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to confirm the payment for this order.'**
  String get orderConfirmPaymentDenied;

  /// No description provided for @orderConfirmPaymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm the payment. Please try again.'**
  String get orderConfirmPaymentFailed;

  /// No description provided for @orderCancelDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to cancel this order.'**
  String get orderCancelDenied;

  /// No description provided for @orderCancelFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not cancel the order. Please try again.'**
  String get orderCancelFailed;

  /// No description provided for @orderCancelNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This order cannot be cancelled now: it was already cancelled or has moved on, or this reason does not apply to a confirmed payment.'**
  String get orderCancelNotAllowed;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderStatusCancelled;

  /// No description provided for @orderCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'This order was cancelled'**
  String get orderCancelledTitle;

  /// No description provided for @orderCancelledByCompany.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by the company.'**
  String get orderCancelledByCompany;

  /// No description provided for @orderCancelledExpired.
  ///
  /// In en, this message translates to:
  /// **'Cancelled automatically: the payment was not verified within 24 hours.'**
  String get orderCancelledExpired;

  /// No description provided for @orderCancelledOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Cancelled because the product ran out of stock before the payment was confirmed. The company returns the transferred money outside the app.'**
  String get orderCancelledOutOfStock;

  /// No description provided for @orderCancelledRefundConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Your payment had been confirmed: the company returns the money to you outside the app.'**
  String get orderCancelledRefundConfirmed;

  /// No description provided for @orderCancelledRefundIfPaid.
  ///
  /// In en, this message translates to:
  /// **'If you transferred money for this order, the company returns it outside the app. You can reach them in the order\'s chat.'**
  String get orderCancelledRefundIfPaid;

  /// No description provided for @adminCancelledRefundConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Its payment had been confirmed: return the money to the customer outside the app.'**
  String get adminCancelledRefundConfirmed;

  /// No description provided for @adminCancelledRefundIfPaid.
  ///
  /// In en, this message translates to:
  /// **'If the customer transferred money, return it outside the app.'**
  String get adminCancelledRefundIfPaid;

  /// No description provided for @orderCancelNote.
  ///
  /// In en, this message translates to:
  /// **'Note from the company: {note}'**
  String orderCancelNote(String note);

  /// No description provided for @orderCancelledRefundDone.
  ///
  /// In en, this message translates to:
  /// **'The company returned your payment on {date}.'**
  String orderCancelledRefundDone(String date);

  /// No description provided for @adminCancelledRefundRecorded.
  ///
  /// In en, this message translates to:
  /// **'You recorded returning the payment to the customer on {date}.'**
  String adminCancelledRefundRecorded(String date);

  /// No description provided for @orderCancelledOn.
  ///
  /// In en, this message translates to:
  /// **'Cancelled on {date}'**
  String orderCancelledOn(String date);

  /// No description provided for @paymentStatusNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get paymentStatusNotVerified;

  /// No description provided for @adminCancelOrderButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get adminCancelOrderButton;

  /// No description provided for @adminCancelOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this order?'**
  String get adminCancelOrderTitle;

  /// No description provided for @adminCancelOrderBody.
  ///
  /// In en, this message translates to:
  /// **'Order #{orderId} will be cancelled and {count, plural, =1{its 1 unit goes} other{its {count} units go}} back to stock. This cannot be undone. If the customer already paid, arrange the refund with them.'**
  String adminCancelOrderBody(String orderId, int count);

  /// No description provided for @adminCancelOrderBodyNoStock.
  ///
  /// In en, this message translates to:
  /// **'Order #{orderId} will be cancelled. Its payment is not confirmed, so it took no stock and none goes back. This cannot be undone. If the customer already transferred money, return it outside the app.'**
  String adminCancelOrderBodyNoStock(String orderId);

  /// No description provided for @adminCancelConfirmedOrderBody.
  ///
  /// In en, this message translates to:
  /// **'Order #{orderId} will be cancelled and {count, plural, =1{its 1 unit goes} other{its {count} units go}} back to stock. Its payment was confirmed: return {amount} to the customer outside the app. This cannot be undone.'**
  String adminCancelConfirmedOrderBody(
    String orderId,
    int count,
    String amount,
  );

  /// No description provided for @adminCancelConfirmedOrderBodyNoStock.
  ///
  /// In en, this message translates to:
  /// **'Order #{orderId} will be cancelled. It was placed before orders recorded their stock, so no stock goes back automatically. Its payment was confirmed: return {amount} to the customer outside the app. This cannot be undone.'**
  String adminCancelConfirmedOrderBodyNoStock(String orderId, String amount);

  /// No description provided for @adminCancelOutOfStockButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel: out of stock'**
  String get adminCancelOutOfStockButton;

  /// No description provided for @adminCancelOutOfStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel as out of stock?'**
  String get adminCancelOutOfStockTitle;

  /// No description provided for @adminCancelOutOfStockBody.
  ///
  /// In en, this message translates to:
  /// **'Order #{orderId} will be cancelled because its product cannot cover it. No stock is taken or returned. The customer is told the product ran out; return {amount} to them outside the app if they transferred it. This cannot be undone.'**
  String adminCancelOutOfStockBody(String orderId, String amount);

  /// No description provided for @adminOrderCancelledOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled as out of stock.'**
  String get adminOrderCancelledOutOfStock;

  /// No description provided for @adminCancelOrderConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get adminCancelOrderConfirm;

  /// No description provided for @adminCancelOrderKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep order'**
  String get adminCancelOrderKeep;

  /// No description provided for @adminOrderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled.'**
  String get adminOrderCancelled;

  /// No description provided for @adminCancelStockReturned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unit went back to stock.} other{{count} units went back to stock.}}'**
  String adminCancelStockReturned(int count);

  /// No description provided for @adminCancelStockNotReturned.
  ///
  /// In en, this message translates to:
  /// **'No stock went back: the order had taken none (its payment was not confirmed), or its product was removed.'**
  String get adminCancelStockNotReturned;

  /// No description provided for @adminOrdersExpiryNote.
  ///
  /// In en, this message translates to:
  /// **'Orders whose payment is not confirmed within 24 hours are cancelled automatically; a confirmed order never expires. This happens when you open this page, so a cancellation can wait until then.'**
  String get adminOrdersExpiryNote;

  /// No description provided for @orderAssignTechnicianDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to assign a technician to this order.'**
  String get orderAssignTechnicianDenied;

  /// No description provided for @orderAssignTechnicianFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not assign the technician. Please try again.'**
  String get orderAssignTechnicianFailed;

  /// No description provided for @stockNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This product is no longer available.'**
  String get stockNoLongerAvailable;

  /// No description provided for @stockChooseAtLeastOne.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one unit to order.'**
  String get stockChooseAtLeastOne;

  /// No description provided for @stockOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'{productName} is out of stock.'**
  String stockOutOfStock(String productName);

  /// No description provided for @stockOnlyLeft.
  ///
  /// In en, this message translates to:
  /// **'Only {available} of {productName} left in stock. Please reduce the quantity.'**
  String stockOnlyLeft(int available, String productName);

  /// No description provided for @productSaveDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to save this product.'**
  String get productSaveDenied;

  /// No description provided for @productSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the product. Please try again.'**
  String get productSaveFailed;

  /// No description provided for @productUpdateDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to update this product.'**
  String get productUpdateDenied;

  /// No description provided for @productUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the product. Please try again.'**
  String get productUpdateFailed;

  /// No description provided for @productDeleteDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to delete this product.'**
  String get productDeleteDenied;

  /// No description provided for @productDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the product. Please try again.'**
  String get productDeleteFailed;

  /// No description provided for @technicianSaveDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to save this technician.'**
  String get technicianSaveDenied;

  /// No description provided for @technicianSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the technician. Please try again.'**
  String get technicianSaveFailed;

  /// No description provided for @technicianUpdateDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to update this technician.'**
  String get technicianUpdateDenied;

  /// No description provided for @technicianUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the technician. Please try again.'**
  String get technicianUpdateFailed;

  /// No description provided for @technicianDeactivateDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to deactivate this technician.'**
  String get technicianDeactivateDenied;

  /// No description provided for @technicianDeactivateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not deactivate the technician. Please try again.'**
  String get technicianDeactivateFailed;

  /// No description provided for @companyUpdateDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to edit this company.'**
  String get companyUpdateDenied;

  /// No description provided for @companyNameTaken.
  ///
  /// In en, this message translates to:
  /// **'Another company already has this name. Choose a different name.'**
  String get companyNameTaken;

  /// No description provided for @companyUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the company profile. Please try again.'**
  String get companyUpdateFailed;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get navProducts;

  /// No description provided for @navCompanies.
  ///
  /// In en, this message translates to:
  /// **'Companies'**
  String get navCompanies;

  /// No description provided for @navOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get navOrders;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navMyOrders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get navMyOrders;

  /// No description provided for @reviewsCount.
  ///
  /// In en, this message translates to:
  /// **'({count, plural, =0{no reviews} =1{1 review} other{{count} reviews}})'**
  String reviewsCount(int count);

  /// No description provided for @commonPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number.'**
  String get commonPhoneInvalid;

  /// No description provided for @commonViewOrderStatus.
  ///
  /// In en, this message translates to:
  /// **'View Order Status'**
  String get commonViewOrderStatus;

  /// No description provided for @homeNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get homeNoProducts;

  /// No description provided for @homeNoCompanies.
  ///
  /// In en, this message translates to:
  /// **'No companies found'**
  String get homeNoCompanies;

  /// No description provided for @productInStockCount.
  ///
  /// In en, this message translates to:
  /// **'In Stock ({count})'**
  String productInStockCount(int count);

  /// No description provided for @productOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get productOutOfStock;

  /// No description provided for @productVerifiedSeller.
  ///
  /// In en, this message translates to:
  /// **'Verified Seller'**
  String get productVerifiedSeller;

  /// No description provided for @productInstallationAvailable.
  ///
  /// In en, this message translates to:
  /// **'Professional Installation Available'**
  String get productInstallationAvailable;

  /// No description provided for @productInstallationNote.
  ///
  /// In en, this message translates to:
  /// **'Installation price: {price} {currency}. On-site setup option is selected during checkout.'**
  String productInstallationNote(String price, String currency);

  /// No description provided for @productDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get productDescription;

  /// No description provided for @productSpecifications.
  ///
  /// In en, this message translates to:
  /// **'Specifications'**
  String get productSpecifications;

  /// No description provided for @productBuyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy Now'**
  String get productBuyNow;

  /// No description provided for @companyAbout.
  ///
  /// In en, this message translates to:
  /// **'About Company'**
  String get companyAbout;

  /// No description provided for @companyProductsCount.
  ///
  /// In en, this message translates to:
  /// **'Products ({count})'**
  String companyProductsCount(int count);

  /// No description provided for @companyServicesCount.
  ///
  /// In en, this message translates to:
  /// **'Services ({count})'**
  String companyServicesCount(int count);

  /// No description provided for @companyNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products listed by this company yet.'**
  String get companyNoProducts;

  /// No description provided for @checkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkoutTitle;

  /// No description provided for @checkoutUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit: {price} {currency}'**
  String checkoutUnit(String price, String currency);

  /// No description provided for @checkoutQty.
  ///
  /// In en, this message translates to:
  /// **'Qty: {count}'**
  String checkoutQty(int count);

  /// No description provided for @checkoutSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal: {price} {currency}'**
  String checkoutSubtotal(String price, String currency);

  /// No description provided for @checkoutDeliveryContact.
  ///
  /// In en, this message translates to:
  /// **'Delivery & Contact'**
  String get checkoutDeliveryContact;

  /// No description provided for @checkoutPickupContact.
  ///
  /// In en, this message translates to:
  /// **'Pickup & Contact'**
  String get checkoutPickupContact;

  /// No description provided for @checkoutDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get checkoutDelivery;

  /// No description provided for @checkoutPickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get checkoutPickup;

  /// No description provided for @checkoutPickupLocation.
  ///
  /// In en, this message translates to:
  /// **'Pickup Location'**
  String get checkoutPickupLocation;

  /// No description provided for @checkoutPickupFallback.
  ///
  /// In en, this message translates to:
  /// **'Company pickup location (the company will confirm by phone)'**
  String get checkoutPickupFallback;

  /// No description provided for @checkoutAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Street name, building/house, neighborhood, city'**
  String get checkoutAddressHint;

  /// No description provided for @checkoutContactPhone.
  ///
  /// In en, this message translates to:
  /// **'Contact Phone Number'**
  String get checkoutContactPhone;

  /// No description provided for @checkoutContactPhoneHelper.
  ///
  /// In en, this message translates to:
  /// **'The company will call this number to coordinate delivery'**
  String get checkoutContactPhoneHelper;

  /// No description provided for @checkoutPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a contact phone number'**
  String get checkoutPhoneRequired;

  /// No description provided for @checkoutInstallationOption.
  ///
  /// In en, this message translates to:
  /// **'Installation Option'**
  String get checkoutInstallationOption;

  /// No description provided for @checkoutInstallationTitle.
  ///
  /// In en, this message translates to:
  /// **'On-site Professional Installation'**
  String get checkoutInstallationTitle;

  /// No description provided for @checkoutInstallationNote.
  ///
  /// In en, this message translates to:
  /// **'Certified technician setup available for {price} {currency}.'**
  String checkoutInstallationNote(String price, String currency);

  /// No description provided for @checkoutProductOnly.
  ///
  /// In en, this message translates to:
  /// **'Product Only'**
  String get checkoutProductOnly;

  /// No description provided for @checkoutProductInstallation.
  ///
  /// In en, this message translates to:
  /// **'Product + Installation'**
  String get checkoutProductInstallation;

  /// No description provided for @checkoutPriceSummary.
  ///
  /// In en, this message translates to:
  /// **'Price Summary'**
  String get checkoutPriceSummary;

  /// No description provided for @checkoutProductSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Product Subtotal ({count} items)'**
  String checkoutProductSubtotal(int count);

  /// No description provided for @checkoutInstallationService.
  ///
  /// In en, this message translates to:
  /// **'Installation Service'**
  String get checkoutInstallationService;

  /// No description provided for @checkoutNotIncluded.
  ///
  /// In en, this message translates to:
  /// **'Not included'**
  String get checkoutNotIncluded;

  /// No description provided for @checkoutDeliveryFee.
  ///
  /// In en, this message translates to:
  /// **'Delivery Fee'**
  String get checkoutDeliveryFee;

  /// No description provided for @checkoutFinalTotal.
  ///
  /// In en, this message translates to:
  /// **'Final Total'**
  String get checkoutFinalTotal;

  /// No description provided for @checkoutConfirmOrder.
  ///
  /// In en, this message translates to:
  /// **'Confirm Order • {price} {currency}'**
  String checkoutConfirmOrder(String price, String currency);

  /// No description provided for @paymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Manual Payment'**
  String get paymentTitle;

  /// No description provided for @paymentCopied.
  ///
  /// In en, this message translates to:
  /// **'{label} copied to clipboard'**
  String paymentCopied(String label);

  /// No description provided for @paymentAccountNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get paymentAccountNumberLabel;

  /// No description provided for @paymentPhoneNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get paymentPhoneNumberLabel;

  /// No description provided for @paymentReceiptRequired.
  ///
  /// In en, this message translates to:
  /// **'Please upload or select a transfer receipt image before submitting.'**
  String get paymentReceiptRequired;

  /// No description provided for @paymentSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not submit your receipt. Please try again.'**
  String get paymentSubmitFailed;

  /// No description provided for @paymentAmountToTransfer.
  ///
  /// In en, this message translates to:
  /// **'Amount to Transfer'**
  String get paymentAmountToTransfer;

  /// No description provided for @paymentOrderCreatedAfter.
  ///
  /// In en, this message translates to:
  /// **'Your order will be created after receipt submission.'**
  String get paymentOrderCreatedAfter;

  /// No description provided for @paymentInstructions.
  ///
  /// In en, this message translates to:
  /// **'Please transfer the exact amount externally using your mobile banking app (Bankak, Fawry, etc.) or cash transfer. After completing the payment, upload a screenshot of your transfer receipt below.'**
  String get paymentInstructions;

  /// No description provided for @paymentAccounts.
  ///
  /// In en, this message translates to:
  /// **'Payment Accounts'**
  String get paymentAccounts;

  /// No description provided for @paymentUploadReceipt.
  ///
  /// In en, this message translates to:
  /// **'Upload Transfer Receipt'**
  String get paymentUploadReceipt;

  /// No description provided for @paymentUploadHint.
  ///
  /// In en, this message translates to:
  /// **'Upload a clear screenshot or photo of your transfer notification slip.'**
  String get paymentUploadHint;

  /// No description provided for @paymentTapToUpload.
  ///
  /// In en, this message translates to:
  /// **'Tap to Upload Receipt / Screenshot'**
  String get paymentTapToUpload;

  /// No description provided for @paymentSupports.
  ///
  /// In en, this message translates to:
  /// **'Supports JPG, PNG, or screenshot from Bankak/Fawry'**
  String get paymentSupports;

  /// No description provided for @receiptPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing image…'**
  String get receiptPreparing;

  /// No description provided for @receiptTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This image is still too large after compression. Please choose a smaller one.'**
  String get receiptTooLarge;

  /// No description provided for @receiptUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This file could not be read as an image. Choose a photo or screenshot of your receipt.'**
  String get receiptUnreadable;

  /// No description provided for @receiptViewTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment receipt'**
  String get receiptViewTitle;

  /// No description provided for @receiptView.
  ///
  /// In en, this message translates to:
  /// **'View receipt'**
  String get receiptView;

  /// No description provided for @receiptNone.
  ///
  /// In en, this message translates to:
  /// **'No receipt image is available for this order.'**
  String get receiptNone;

  /// No description provided for @receiptLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the receipt. Check your connection and try again.'**
  String get receiptLoadFailed;

  /// No description provided for @paymentReceiptSelected.
  ///
  /// In en, this message translates to:
  /// **'Receipt Selected'**
  String get paymentReceiptSelected;

  /// No description provided for @paymentReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get paymentReplace;

  /// No description provided for @paymentPendingNote.
  ///
  /// In en, this message translates to:
  /// **'Your order is sent together with this receipt. A receipt is not a confirmed payment: the company checks the transfer and confirms it, and only then is the product reserved for you.'**
  String get paymentPendingNote;

  /// No description provided for @paymentSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting...'**
  String get paymentSubmitting;

  /// No description provided for @paymentSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit Receipt for Verification'**
  String get paymentSubmit;

  /// No description provided for @paymentAccountName.
  ///
  /// In en, this message translates to:
  /// **'Account Name'**
  String get paymentAccountName;

  /// No description provided for @paymentAccountMban.
  ///
  /// In en, this message translates to:
  /// **'Account / MBAN'**
  String get paymentAccountMban;

  /// No description provided for @paymentPhoneIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Phone Identifier'**
  String get paymentPhoneIdentifier;

  /// No description provided for @ordersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load orders'**
  String get ordersLoadFailed;

  /// No description provided for @ordersRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get ordersRetry;

  /// No description provided for @ordersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Orders Yet'**
  String get ordersEmptyTitle;

  /// No description provided for @ordersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When you purchase IT hardware or products from the marketplace, your orders and their live status will be tracked here.'**
  String get ordersEmptyBody;

  /// No description provided for @orderTitleNumber.
  ///
  /// In en, this message translates to:
  /// **'Order #{id}'**
  String orderTitleNumber(String id);

  /// No description provided for @orderTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get orderTotalAmount;

  /// No description provided for @orderDetailsButton.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get orderDetailsButton;

  /// No description provided for @orderItemOrdered.
  ///
  /// In en, this message translates to:
  /// **'Item Ordered'**
  String get orderItemOrdered;

  /// No description provided for @orderUnitLine.
  ///
  /// In en, this message translates to:
  /// **'Unit: {price} SDG'**
  String orderUnitLine(String price);

  /// No description provided for @orderQtyLine.
  ///
  /// In en, this message translates to:
  /// **'Qty: {count}'**
  String orderQtyLine(int count);

  /// No description provided for @orderSubtotalLine.
  ///
  /// In en, this message translates to:
  /// **'Subtotal: {price} SDG'**
  String orderSubtotalLine(String price);

  /// No description provided for @orderPickupDetails.
  ///
  /// In en, this message translates to:
  /// **'Pickup Details'**
  String get orderPickupDetails;

  /// No description provided for @orderDeliveryDetails.
  ///
  /// In en, this message translates to:
  /// **'Delivery Details'**
  String get orderDeliveryDetails;

  /// No description provided for @orderAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get orderAddress;

  /// No description provided for @orderContactPhone.
  ///
  /// In en, this message translates to:
  /// **'Contact Phone'**
  String get orderContactPhone;

  /// No description provided for @orderType.
  ///
  /// In en, this message translates to:
  /// **'Order Type'**
  String get orderType;

  /// No description provided for @orderTypeInstallation.
  ///
  /// In en, this message translates to:
  /// **'Product + Installation (+{fee})'**
  String orderTypeInstallation(String fee);

  /// No description provided for @orderDeliveryFee.
  ///
  /// In en, this message translates to:
  /// **'Delivery Fee'**
  String get orderDeliveryFee;

  /// No description provided for @orderOrderedAt.
  ///
  /// In en, this message translates to:
  /// **'Ordered At'**
  String get orderOrderedAt;

  /// No description provided for @orderPaymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment Status'**
  String get orderPaymentStatus;

  /// No description provided for @orderStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get orderStatusLabel;

  /// No description provided for @orderReceiptAttached.
  ///
  /// In en, this message translates to:
  /// **'Receipt Attached'**
  String get orderReceiptAttached;

  /// No description provided for @orderProductSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Product Subtotal'**
  String get orderProductSubtotal;

  /// No description provided for @orderInstallationFee.
  ///
  /// In en, this message translates to:
  /// **'Installation Fee'**
  String get orderInstallationFee;

  /// No description provided for @orderTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get orderTotal;

  /// No description provided for @orderOrderStatus.
  ///
  /// In en, this message translates to:
  /// **'Order Status'**
  String get orderOrderStatus;

  /// No description provided for @pendingBanner.
  ///
  /// In en, this message translates to:
  /// **'PENDING VERIFICATION'**
  String get pendingBanner;

  /// No description provided for @pendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Order sent: waiting for the company'**
  String get pendingTitle;

  /// No description provided for @pendingBody.
  ///
  /// In en, this message translates to:
  /// **'Your order and your transfer receipt were sent to the company. A receipt is not a confirmed payment: the company checks that the money arrived, then confirms it.'**
  String get pendingBody;

  /// No description provided for @orderNotReservedYet.
  ///
  /// In en, this message translates to:
  /// **'The product is not reserved for you yet: stock is taken only when the company confirms your payment. If it sells out first, the company may cancel the order and return your transfer outside the app.'**
  String get orderNotReservedYet;

  /// No description provided for @orderPaymentConfirmedNote.
  ///
  /// In en, this message translates to:
  /// **'The company confirmed your payment, and the product is reserved for your order.'**
  String get orderPaymentConfirmedNote;

  /// No description provided for @orderAwaitingConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the company to confirm your payment'**
  String get orderAwaitingConfirmation;

  /// No description provided for @checkoutReservationNote.
  ///
  /// In en, this message translates to:
  /// **'Next you transfer the amount and upload the receipt. The company then confirms the payment, and only then is the product reserved for you.'**
  String get checkoutReservationNote;

  /// No description provided for @orderQuotaReached.
  ///
  /// In en, this message translates to:
  /// **'You have placed {count} orders in the last 24 hours, the most allowed. You can order again after {time}.'**
  String orderQuotaReached(int count, String time);

  /// No description provided for @orderQuotaReachedNoTime.
  ///
  /// In en, this message translates to:
  /// **'You have placed {count} orders in the last 24 hours, the most allowed. Please try again later.'**
  String orderQuotaReachedNoTime(int count);

  /// No description provided for @pendingOrderReference.
  ///
  /// In en, this message translates to:
  /// **'Order Reference'**
  String get pendingOrderReference;

  /// No description provided for @pendingDeliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery Address'**
  String get pendingDeliveryAddress;

  /// No description provided for @pendingInstallation.
  ///
  /// In en, this message translates to:
  /// **'Installation'**
  String get pendingInstallation;

  /// No description provided for @pendingInstallationIncluded.
  ///
  /// In en, this message translates to:
  /// **'Included ({fee})'**
  String pendingInstallationIncluded(String fee);

  /// No description provided for @pendingUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get pendingUploaded;

  /// No description provided for @pendingTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get pendingTotalAmount;

  /// No description provided for @pendingBackToMarketplace.
  ///
  /// In en, this message translates to:
  /// **'Back to Marketplace'**
  String get pendingBackToMarketplace;

  /// No description provided for @pendingViewInMyOrders.
  ///
  /// In en, this message translates to:
  /// **'View in My Orders'**
  String get pendingViewInMyOrders;

  /// No description provided for @orderStatusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get orderStatusProcessing;

  /// No description provided for @orderStatusOutForDelivery.
  ///
  /// In en, this message translates to:
  /// **'Out for Delivery'**
  String get orderStatusOutForDelivery;

  /// No description provided for @orderStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get orderStatusCompleted;

  /// No description provided for @paymentStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending Verification'**
  String get paymentStatusPending;

  /// No description provided for @paymentStatusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get paymentStatusConfirmed;

  /// No description provided for @deliveryMethodDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get deliveryMethodDelivery;

  /// No description provided for @deliveryMethodPickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get deliveryMethodPickup;

  /// No description provided for @jobStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get jobStatusPending;

  /// No description provided for @jobStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get jobStatusInProgress;

  /// No description provided for @customerFallback.
  ///
  /// In en, this message translates to:
  /// **'Customer {id}'**
  String customerFallback(String id);

  /// No description provided for @profileMyProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get profileMyProfile;

  /// No description provided for @profileFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get profileFullName;

  /// No description provided for @profilePhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get profilePhoneNumber;

  /// No description provided for @profileFullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name.'**
  String get profileFullNameRequired;

  /// No description provided for @profileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEdit;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully.'**
  String get profileUpdated;

  /// No description provided for @profileChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get profileChangePassword;

  /// No description provided for @profileChangePasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update your account password'**
  String get profileChangePasswordSubtitle;

  /// No description provided for @profileCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get profileCurrentPassword;

  /// No description provided for @profileCurrentPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password.'**
  String get profileCurrentPasswordRequired;

  /// No description provided for @profilePasswordMin.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters.'**
  String get profilePasswordMin;

  /// No description provided for @profileConfirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Confirm your new password.'**
  String get profileConfirmPasswordRequired;

  /// No description provided for @profileUpdatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get profileUpdatePassword;

  /// No description provided for @profilePasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully.'**
  String get profilePasswordChanged;

  /// No description provided for @notificationsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications.'**
  String get notificationsLoadFailed;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get notificationsEmpty;

  /// No description provided for @notifGenericTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notifGenericTitle;

  /// No description provided for @notifGenericBody.
  ///
  /// In en, this message translates to:
  /// **'There is an update on one of your orders.'**
  String get notifGenericBody;

  /// No description provided for @notifDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this notification?'**
  String get notifDeleteTitle;

  /// No description provided for @notifDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It will be removed for good.'**
  String get notifDeleteBody;

  /// No description provided for @notifNewOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'New order received'**
  String get notifNewOrderTitle;

  /// No description provided for @notifNewOrderBody.
  ///
  /// In en, this message translates to:
  /// **'A new order for \"{product}\" was placed and is awaiting payment verification.'**
  String notifNewOrderBody(String product);

  /// No description provided for @notifPaymentConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed'**
  String get notifPaymentConfirmedTitle;

  /// No description provided for @notifPaymentConfirmedBody.
  ///
  /// In en, this message translates to:
  /// **'Your payment for \"{product}\" has been confirmed.'**
  String notifPaymentConfirmedBody(String product);

  /// No description provided for @notifOutForDeliveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Order out for delivery'**
  String get notifOutForDeliveryTitle;

  /// No description provided for @notifOutForDeliveryBody.
  ///
  /// In en, this message translates to:
  /// **'Your order \"{product}\" is out for delivery.'**
  String notifOutForDeliveryBody(String product);

  /// No description provided for @notifOrderCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Order completed'**
  String get notifOrderCompletedTitle;

  /// No description provided for @notifOrderCompletedBody.
  ///
  /// In en, this message translates to:
  /// **'Your order has been completed.'**
  String get notifOrderCompletedBody;

  /// No description provided for @notifTechnicianAssignedTitle.
  ///
  /// In en, this message translates to:
  /// **'New installation job assigned'**
  String get notifTechnicianAssignedTitle;

  /// No description provided for @notifTechnicianAssignedBody.
  ///
  /// In en, this message translates to:
  /// **'You have been assigned to install \"{product}\".'**
  String notifTechnicianAssignedBody(String product);

  /// No description provided for @navTechnicians.
  ///
  /// In en, this message translates to:
  /// **'Technicians'**
  String get navTechnicians;

  /// No description provided for @adminInstallationJobs.
  ///
  /// In en, this message translates to:
  /// **'Installation Jobs'**
  String get adminInstallationJobs;

  /// No description provided for @adminCompanyProfile.
  ///
  /// In en, this message translates to:
  /// **'Company Profile'**
  String get adminCompanyProfile;

  /// No description provided for @adminCompanyDashboard.
  ///
  /// In en, this message translates to:
  /// **'Company Dashboard'**
  String get adminCompanyDashboard;

  /// No description provided for @techShellDashboard.
  ///
  /// In en, this message translates to:
  /// **'Technician Dashboard'**
  String get techShellDashboard;

  /// No description provided for @techShellJobs.
  ///
  /// In en, this message translates to:
  /// **'My Jobs'**
  String get techShellJobs;

  /// No description provided for @techNavJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get techNavJobs;

  /// No description provided for @adminWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get adminWelcome;

  /// No description provided for @adminDashboardOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview of your products and orders'**
  String get adminDashboardOverview;

  /// No description provided for @adminTotalProducts.
  ///
  /// In en, this message translates to:
  /// **'Total Products'**
  String get adminTotalProducts;

  /// No description provided for @adminTotalOrders.
  ///
  /// In en, this message translates to:
  /// **'Total Orders'**
  String get adminTotalOrders;

  /// No description provided for @adminPendingOrders.
  ///
  /// In en, this message translates to:
  /// **'Pending Orders'**
  String get adminPendingOrders;

  /// No description provided for @adminRecentOrders.
  ///
  /// In en, this message translates to:
  /// **'Recent Orders'**
  String get adminRecentOrders;

  /// No description provided for @adminViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get adminViewAll;

  /// No description provided for @adminOrdersLoadFailedShort.
  ///
  /// In en, this message translates to:
  /// **'Could not load orders.'**
  String get adminOrdersLoadFailedShort;

  /// No description provided for @adminNoOrdersYet.
  ///
  /// In en, this message translates to:
  /// **'No orders yet.'**
  String get adminNoOrdersYet;

  /// No description provided for @orderDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderDetailsTitle;

  /// No description provided for @adminOrderNotFound.
  ///
  /// In en, this message translates to:
  /// **'This order was not found.'**
  String get adminOrderNotFound;

  /// No description provided for @adminJobNotFound.
  ///
  /// In en, this message translates to:
  /// **'This job was not found.'**
  String get adminJobNotFound;

  /// No description provided for @adminProductNotFound.
  ///
  /// In en, this message translates to:
  /// **'This product was not found.'**
  String get adminProductNotFound;

  /// No description provided for @adminOrdersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your orders.'**
  String get adminOrdersLoadFailed;

  /// No description provided for @adminFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String adminFilterAll(int count);

  /// No description provided for @adminFilterStatus.
  ///
  /// In en, this message translates to:
  /// **'{status} ({count})'**
  String adminFilterStatus(String status, int count);

  /// No description provided for @adminNoOrdersToShow.
  ///
  /// In en, this message translates to:
  /// **'No orders to show.'**
  String get adminNoOrdersToShow;

  /// No description provided for @adminQtyShort.
  ///
  /// In en, this message translates to:
  /// **'Qty {count}'**
  String adminQtyShort(int count);

  /// No description provided for @adminCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get adminCustomer;

  /// No description provided for @adminName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get adminName;

  /// No description provided for @adminProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get adminProduct;

  /// No description provided for @adminQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get adminQuantity;

  /// No description provided for @adminUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit Price'**
  String get adminUnitPrice;

  /// No description provided for @adminMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get adminMethod;

  /// No description provided for @adminSelection.
  ///
  /// In en, this message translates to:
  /// **'Selection'**
  String get adminSelection;

  /// No description provided for @adminJobStatus.
  ///
  /// In en, this message translates to:
  /// **'Job Status'**
  String get adminJobStatus;

  /// No description provided for @adminPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get adminPayment;

  /// No description provided for @adminReceiptReference.
  ///
  /// In en, this message translates to:
  /// **'Receipt Reference'**
  String get adminReceiptReference;

  /// No description provided for @adminNotProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get adminNotProvided;

  /// No description provided for @adminOrderInformation.
  ///
  /// In en, this message translates to:
  /// **'Order Information'**
  String get adminOrderInformation;

  /// No description provided for @adminOrderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order Number'**
  String get adminOrderNumber;

  /// No description provided for @adminCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get adminCreated;

  /// No description provided for @adminLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last Updated'**
  String get adminLastUpdated;

  /// No description provided for @adminCurrentStatus.
  ///
  /// In en, this message translates to:
  /// **'Current Status'**
  String get adminCurrentStatus;

  /// No description provided for @adminManageOrder.
  ///
  /// In en, this message translates to:
  /// **'Manage Order'**
  String get adminManageOrder;

  /// No description provided for @adminVerifyReceipt.
  ///
  /// In en, this message translates to:
  /// **'A receipt is only the customer\'s claim. Check that the money arrived in your account, then confirm the payment. Confirming takes this order\'s units from stock; until then nothing is reserved.'**
  String get adminVerifyReceipt;

  /// No description provided for @adminShipAfterPayment.
  ///
  /// In en, this message translates to:
  /// **'The order can move on only after its payment is confirmed.'**
  String get adminShipAfterPayment;

  /// No description provided for @adminStockCannotCover.
  ///
  /// In en, this message translates to:
  /// **'Not enough stock for this order: {available} left, {count} needed. Restock the product and confirm the payment, or cancel the order as out of stock.'**
  String adminStockCannotCover(int available, int count);

  /// No description provided for @adminProductGoneCannotConfirm.
  ///
  /// In en, this message translates to:
  /// **'This order\'s product is no longer in your catalogue, so its payment cannot be confirmed. Cancel the order as out of stock.'**
  String get adminProductGoneCannotConfirm;

  /// No description provided for @adminOutOfStockStillCovers.
  ///
  /// In en, this message translates to:
  /// **'The product still has {available} left, enough for this order ({count}), so it cannot be cancelled as out of stock. Confirm the payment, or cancel the order by hand.'**
  String adminOutOfStockStillCovers(int available, int count);

  /// No description provided for @adminStockLabel.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get adminStockLabel;

  /// No description provided for @adminStockTaken.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unit taken from stock} other{{count} units taken from stock}}'**
  String adminStockTaken(int count);

  /// No description provided for @adminStockNotTaken.
  ///
  /// In en, this message translates to:
  /// **'Not taken yet: taken when you confirm the payment'**
  String get adminStockNotTaken;

  /// No description provided for @orderPaymentAlreadyConfirmed.
  ///
  /// In en, this message translates to:
  /// **'This payment was already confirmed, perhaps from another device. Nothing more was taken from stock.'**
  String get orderPaymentAlreadyConfirmed;

  /// No description provided for @orderPaymentNotAwaiting.
  ///
  /// In en, this message translates to:
  /// **'This order\'s payment can no longer be confirmed: the order was cancelled or has moved on.'**
  String get orderPaymentNotAwaiting;

  /// No description provided for @orderPaymentNoReceipt.
  ///
  /// In en, this message translates to:
  /// **'This order has no stored receipt, so its payment cannot be confirmed. Ask the customer for the receipt in the order\'s chat, or cancel the order.'**
  String get orderPaymentNoReceipt;

  /// No description provided for @adminConfirmPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm payment'**
  String get adminConfirmPaymentTitle;

  /// No description provided for @adminConfirmPaymentBody.
  ///
  /// In en, this message translates to:
  /// **'Confirm that the payment for order #{id} has arrived? {count, plural, =1{1 unit is} other{{count} units are}} taken from stock now.'**
  String adminConfirmPaymentBody(String id, int count);

  /// No description provided for @adminPaymentConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed and stock taken.'**
  String get adminPaymentConfirmed;

  /// No description provided for @adminConfirmPaymentButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm Payment'**
  String get adminConfirmPaymentButton;

  /// No description provided for @adminOrderCompleted.
  ///
  /// In en, this message translates to:
  /// **'This order is completed.'**
  String get adminOrderCompleted;

  /// No description provided for @adminMarkCompletedHint.
  ///
  /// In en, this message translates to:
  /// **'Mark completed once the technician has finished the installation.'**
  String get adminMarkCompletedHint;

  /// No description provided for @adminUpdateOrderStatus.
  ///
  /// In en, this message translates to:
  /// **'Update order status'**
  String get adminUpdateOrderStatus;

  /// No description provided for @adminChangeOrderStatusBody.
  ///
  /// In en, this message translates to:
  /// **'Change order #{id} to \"{status}\"? This cannot be undone.'**
  String adminChangeOrderStatusBody(String id, String status);

  /// No description provided for @adminOrderMarked.
  ///
  /// In en, this message translates to:
  /// **'Order marked {status}.'**
  String adminOrderMarked(String status);

  /// No description provided for @adminMarkOutForDelivery.
  ///
  /// In en, this message translates to:
  /// **'Mark Out for Delivery'**
  String get adminMarkOutForDelivery;

  /// No description provided for @adminMarkCompletedInstalled.
  ///
  /// In en, this message translates to:
  /// **'Mark Completed (Installed)'**
  String get adminMarkCompletedInstalled;

  /// No description provided for @adminMarkCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark Completed'**
  String get adminMarkCompleted;

  /// No description provided for @adminMarkProcessing.
  ///
  /// In en, this message translates to:
  /// **'Mark Processing'**
  String get adminMarkProcessing;

  /// No description provided for @adminInstallationJob.
  ///
  /// In en, this message translates to:
  /// **'Installation Job'**
  String get adminInstallationJob;

  /// No description provided for @adminJobTitleNumber.
  ///
  /// In en, this message translates to:
  /// **'Job #{id}'**
  String adminJobTitleNumber(String id);

  /// No description provided for @adminJobDetails.
  ///
  /// In en, this message translates to:
  /// **'Job Details'**
  String get adminJobDetails;

  /// No description provided for @adminJobOrderNumber.
  ///
  /// In en, this message translates to:
  /// **'Job / Order Number'**
  String get adminJobOrderNumber;

  /// No description provided for @adminCustomerLocation.
  ///
  /// In en, this message translates to:
  /// **'Customer & Location'**
  String get adminCustomerLocation;

  /// No description provided for @adminInstallationAddress.
  ///
  /// In en, this message translates to:
  /// **'Installation Address'**
  String get adminInstallationAddress;

  /// No description provided for @adminLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get adminLocation;

  /// No description provided for @adminCustomerPickupConfirm.
  ///
  /// In en, this message translates to:
  /// **'Customer pickup — confirm the installation location by phone'**
  String get adminCustomerPickupConfirm;

  /// No description provided for @adminCustomerPickupConfirmShort.
  ///
  /// In en, this message translates to:
  /// **'Customer pickup — confirm the location by phone'**
  String get adminCustomerPickupConfirmShort;

  /// No description provided for @adminCustomerPickup.
  ///
  /// In en, this message translates to:
  /// **'Customer pickup'**
  String get adminCustomerPickup;

  /// No description provided for @adminViewFullOrder.
  ///
  /// In en, this message translates to:
  /// **'View full order'**
  String get adminViewFullOrder;

  /// No description provided for @adminTechnicianAssigned.
  ///
  /// In en, this message translates to:
  /// **'Technician assigned.'**
  String get adminTechnicianAssigned;

  /// No description provided for @adminAssignTechnician.
  ///
  /// In en, this message translates to:
  /// **'Assign Technician'**
  String get adminAssignTechnician;

  /// No description provided for @adminChangeTechnician.
  ///
  /// In en, this message translates to:
  /// **'Change Technician'**
  String get adminChangeTechnician;

  /// No description provided for @adminPickTechnicianHint.
  ///
  /// In en, this message translates to:
  /// **'Choose who will carry out this installation.'**
  String get adminPickTechnicianHint;

  /// No description provided for @adminTechnicianSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search technicians'**
  String get adminTechnicianSearchHint;

  /// No description provided for @adminTechnicianNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No technician matches your search.'**
  String get adminTechnicianNoMatch;

  /// No description provided for @adminTechnicianCurrent.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get adminTechnicianCurrent;

  /// No description provided for @adminTechnicianSection.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get adminTechnicianSection;

  /// No description provided for @adminAssignedTo.
  ///
  /// In en, this message translates to:
  /// **'Assigned to'**
  String get adminAssignedTo;

  /// No description provided for @adminNotAssigned.
  ///
  /// In en, this message translates to:
  /// **'Not assigned'**
  String get adminNotAssigned;

  /// No description provided for @adminTechniciansLoadFailedShort.
  ///
  /// In en, this message translates to:
  /// **'Could not load technicians.'**
  String get adminTechniciansLoadFailedShort;

  /// No description provided for @adminAddTechnicianFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a technician first to assign this job.'**
  String get adminAddTechnicianFirst;

  /// No description provided for @adminAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Add Product'**
  String get adminAddProduct;

  /// No description provided for @adminEditProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit Product'**
  String get adminEditProduct;

  /// No description provided for @adminProductsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your products.'**
  String get adminProductsLoadFailed;

  /// No description provided for @adminProductsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have not added any products yet.\nTap \"Add Product\" to create your first one.'**
  String get adminProductsEmpty;

  /// No description provided for @adminInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock: {count}'**
  String adminInStock(int count);

  /// No description provided for @adminUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get adminUnavailable;

  /// No description provided for @adminOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get adminOutOfStock;

  /// No description provided for @adminInstallationBadge.
  ///
  /// In en, this message translates to:
  /// **'Installation'**
  String get adminInstallationBadge;

  /// No description provided for @adminPickupOnlyBadge.
  ///
  /// In en, this message translates to:
  /// **'Pickup only'**
  String get adminPickupOnlyBadge;

  /// No description provided for @adminDeleteProduct.
  ///
  /// In en, this message translates to:
  /// **'Delete product'**
  String get adminDeleteProduct;

  /// No description provided for @adminDeleteProductBody.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? This cannot be undone.'**
  String adminDeleteProductBody(String name);

  /// No description provided for @adminProductDeleted.
  ///
  /// In en, this message translates to:
  /// **'Product deleted.'**
  String get adminProductDeleted;

  /// No description provided for @adminProductDetails.
  ///
  /// In en, this message translates to:
  /// **'Product Details'**
  String get adminProductDetails;

  /// No description provided for @adminEditProductTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get adminEditProductTooltip;

  /// No description provided for @adminAvailability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get adminAvailability;

  /// No description provided for @adminStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get adminStatus;

  /// No description provided for @adminAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get adminAvailable;

  /// No description provided for @adminNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get adminNotAvailable;

  /// No description provided for @adminNotAvailablePickup.
  ///
  /// In en, this message translates to:
  /// **'Not available (pickup only)'**
  String get adminNotAvailablePickup;

  /// No description provided for @adminStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get adminStock;

  /// No description provided for @adminDeliveryInstallation.
  ///
  /// In en, this message translates to:
  /// **'Delivery & Installation'**
  String get adminDeliveryInstallation;

  /// No description provided for @adminInstallationPrice.
  ///
  /// In en, this message translates to:
  /// **'Installation Price'**
  String get adminInstallationPrice;

  /// No description provided for @formProductAdded.
  ///
  /// In en, this message translates to:
  /// **'Product added.'**
  String get formProductAdded;

  /// No description provided for @formProductUpdated.
  ///
  /// In en, this message translates to:
  /// **'Product updated.'**
  String get formProductUpdated;

  /// No description provided for @formProductName.
  ///
  /// In en, this message translates to:
  /// **'Product Name'**
  String get formProductName;

  /// No description provided for @formProductNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Product name is required.'**
  String get formProductNameRequired;

  /// No description provided for @formCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get formCategoryLabel;

  /// No description provided for @adminUnitsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String adminUnitsLeft(int count);

  /// No description provided for @adminStockLow.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get adminStockLow;

  /// No description provided for @adminAttentionRestock.
  ///
  /// In en, this message translates to:
  /// **'Restock'**
  String get adminAttentionRestock;

  /// No description provided for @adminAttentionAssignTechnician.
  ///
  /// In en, this message translates to:
  /// **'Assign technician'**
  String get adminAttentionAssignTechnician;

  /// No description provided for @adminAttentionVerifyPayment.
  ///
  /// In en, this message translates to:
  /// **'Verify payment'**
  String get adminAttentionVerifyPayment;

  /// No description provided for @adminStatLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get adminStatLowStock;

  /// No description provided for @adminStatSalesWeek.
  ///
  /// In en, this message translates to:
  /// **'Sales this week'**
  String get adminStatSalesWeek;

  /// No description provided for @adminStatNewOrders.
  ///
  /// In en, this message translates to:
  /// **'New orders'**
  String get adminStatNewOrders;

  /// No description provided for @adminNothingToDo.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs your attention right now.'**
  String get adminNothingToDo;

  /// No description provided for @adminNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs your attention'**
  String get adminNeedsAttention;

  /// No description provided for @navCatalog.
  ///
  /// In en, this message translates to:
  /// **'Catalog'**
  String get navCatalog;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @adminAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get adminAddNew;

  /// No description provided for @adminAddNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Add new'**
  String get adminAddNewTitle;

  /// No description provided for @adminAddService.
  ///
  /// In en, this message translates to:
  /// **'Add Service'**
  String get adminAddService;

  /// No description provided for @adminOrdersPickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup ({count})'**
  String adminOrdersPickup(int count);

  /// No description provided for @adminOrdersDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery ({count})'**
  String adminOrdersDelivery(int count);

  /// No description provided for @adminOrdersInstallation.
  ///
  /// In en, this message translates to:
  /// **'Installation ({count})'**
  String adminOrdersInstallation(int count);

  /// No description provided for @adminOrdersServices.
  ///
  /// In en, this message translates to:
  /// **'Services ({count})'**
  String adminOrdersServices(int count);

  /// No description provided for @adminAccountViewProfile.
  ///
  /// In en, this message translates to:
  /// **'View company profile'**
  String get adminAccountViewProfile;

  /// No description provided for @adminTechniciansActive.
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String adminTechniciansActive(int count);

  /// No description provided for @adminSearchOrders.
  ///
  /// In en, this message translates to:
  /// **'Search orders and service requests'**
  String get adminSearchOrders;

  /// No description provided for @adminSearchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get adminSearchProducts;

  /// No description provided for @adminServiceOwnBadge.
  ///
  /// In en, this message translates to:
  /// **'Created by you'**
  String get adminServiceOwnBadge;

  /// No description provided for @adminServiceCategoryInvalid.
  ///
  /// In en, this message translates to:
  /// **'Choose a valid category.'**
  String get adminServiceCategoryInvalid;

  /// No description provided for @adminServiceCategoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a category.'**
  String get adminServiceCategoryRequired;

  /// No description provided for @adminServiceDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get adminServiceDescriptionLabel;

  /// No description provided for @adminServiceNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Service name is required.'**
  String get adminServiceNameRequired;

  /// No description provided for @adminServiceNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Service name'**
  String get adminServiceNameLabel;

  /// No description provided for @adminServiceFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit service'**
  String get adminServiceFormEditTitle;

  /// No description provided for @adminServiceCreateFirst.
  ///
  /// In en, this message translates to:
  /// **'Create your first service'**
  String get adminServiceCreateFirst;

  /// No description provided for @adminServiceNew.
  ///
  /// In en, this message translates to:
  /// **'New service'**
  String get adminServiceNew;

  /// No description provided for @adminServicesYours.
  ///
  /// In en, this message translates to:
  /// **'Your services'**
  String get adminServicesYours;

  /// No description provided for @formCategoryInactiveSuffix.
  ///
  /// In en, this message translates to:
  /// **'(inactive)'**
  String get formCategoryInactiveSuffix;

  /// No description provided for @formCategoryNone.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get formCategoryNone;

  /// No description provided for @categoryPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get categoryPickerTitle;

  /// No description provided for @categorySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search categories'**
  String get categorySearchHint;

  /// No description provided for @categoryRootCrumb.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get categoryRootCrumb;

  /// No description provided for @categoryBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get categoryBack;

  /// No description provided for @categorySelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get categorySelect;

  /// No description provided for @categoryNoResults.
  ///
  /// In en, this message translates to:
  /// **'No category matches your search.'**
  String get categoryNoResults;

  /// No description provided for @categoryTreeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No categories have been added yet.'**
  String get categoryTreeEmpty;

  /// No description provided for @categoryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This category is no longer available. Choose another one.'**
  String get categoryUnavailable;

  /// No description provided for @categorySubCount.
  ///
  /// In en, this message translates to:
  /// **'{count} sub-categories'**
  String categorySubCount(int count);

  /// No description provided for @homeFilterAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get homeFilterAllCategories;

  /// No description provided for @homeCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get homeCategoriesTitle;

  /// No description provided for @homeCategoriesMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get homeCategoriesMore;

  /// No description provided for @adminProductUncategorized.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get adminProductUncategorized;

  /// No description provided for @formPriceOptional.
  ///
  /// In en, this message translates to:
  /// **'Price (SDG) - optional'**
  String get formPriceOptional;

  /// No description provided for @formPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid price greater than 0.'**
  String get formPriceInvalid;

  /// No description provided for @formInstallationPriceRequired.
  ///
  /// In en, this message translates to:
  /// **'Installation price is required.'**
  String get formInstallationPriceRequired;

  /// No description provided for @formInstallationPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid installation price greater than 0.'**
  String get formInstallationPriceInvalid;

  /// No description provided for @formStockSection.
  ///
  /// In en, this message translates to:
  /// **'Stock / Availability'**
  String get formStockSection;

  /// No description provided for @formStockQuantity.
  ///
  /// In en, this message translates to:
  /// **'Stock Quantity'**
  String get formStockQuantity;

  /// No description provided for @formStockRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the stock quantity (0 or more).'**
  String get formStockRequired;

  /// No description provided for @formAvailableForSale.
  ///
  /// In en, this message translates to:
  /// **'Available for sale'**
  String get formAvailableForSale;

  /// No description provided for @formAvailableHint.
  ///
  /// In en, this message translates to:
  /// **'Customers can buy this product while it has stock.'**
  String get formAvailableHint;

  /// No description provided for @formSpecName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get formSpecName;

  /// No description provided for @formSpecValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get formSpecValue;

  /// No description provided for @formAddSpec.
  ///
  /// In en, this message translates to:
  /// **'Add specification'**
  String get formAddSpec;

  /// No description provided for @formDeliveryAvailable.
  ///
  /// In en, this message translates to:
  /// **'Delivery Available'**
  String get formDeliveryAvailable;

  /// No description provided for @formDeliveryOn.
  ///
  /// In en, this message translates to:
  /// **'Customers can choose delivery at checkout.'**
  String get formDeliveryOn;

  /// No description provided for @formDeliveryOff.
  ///
  /// In en, this message translates to:
  /// **'Customers collect this product from your pickup location.'**
  String get formDeliveryOff;

  /// No description provided for @formInstallationAvailable.
  ///
  /// In en, this message translates to:
  /// **'Installation Available'**
  String get formInstallationAvailable;

  /// No description provided for @formInstallationOn.
  ///
  /// In en, this message translates to:
  /// **'Customers can choose Product + Installation.'**
  String get formInstallationOn;

  /// No description provided for @formInstallationOff.
  ///
  /// In en, this message translates to:
  /// **'Customers will not see any installation option.'**
  String get formInstallationOff;

  /// No description provided for @formInstallationPrice.
  ///
  /// In en, this message translates to:
  /// **'Installation Price (SDG)'**
  String get formInstallationPrice;

  /// No description provided for @adminCompanyLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your company profile.'**
  String get adminCompanyLoadFailed;

  /// No description provided for @adminCompanyNotFound.
  ///
  /// In en, this message translates to:
  /// **'Your company record was not found. Please contact the platform administrator.'**
  String get adminCompanyNotFound;

  /// No description provided for @adminContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get adminContact;

  /// No description provided for @adminPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get adminPhone;

  /// No description provided for @adminCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get adminCity;

  /// No description provided for @adminEditCompanyProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Company Profile'**
  String get adminEditCompanyProfile;

  /// No description provided for @adminCompanyProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Company profile updated.'**
  String get adminCompanyProfileUpdated;

  /// No description provided for @adminCompanyName.
  ///
  /// In en, this message translates to:
  /// **'Company Name'**
  String get adminCompanyName;

  /// No description provided for @adminCompanyNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Company name is required.'**
  String get adminCompanyNameRequired;

  /// No description provided for @adminPickupAddress.
  ///
  /// In en, this message translates to:
  /// **'Pickup Location / Address'**
  String get adminPickupAddress;

  /// No description provided for @pickupModeCompany.
  ///
  /// In en, this message translates to:
  /// **'Collect from the company location'**
  String get pickupModeCompany;

  /// No description provided for @pickupModeCompanyHint.
  ///
  /// In en, this message translates to:
  /// **'Customers collect from the company address and map point above.'**
  String get pickupModeCompanyHint;

  /// No description provided for @pickupModeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom pickup points'**
  String get pickupModeCustom;

  /// No description provided for @pickupPointsHint.
  ///
  /// In en, this message translates to:
  /// **'Customers pick one of these at checkout. Up to {max} points.'**
  String pickupPointsHint(int max);

  /// No description provided for @pickupPointTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup point {n}'**
  String pickupPointTitle(int n);

  /// No description provided for @pickupPointName.
  ///
  /// In en, this message translates to:
  /// **'Point name'**
  String get pickupPointName;

  /// No description provided for @pickupPointNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Khartoum branch'**
  String get pickupPointNameHint;

  /// No description provided for @pickupPointNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for this point.'**
  String get pickupPointNameRequired;

  /// No description provided for @pickupPointPlaceRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an address or select a point on the map.'**
  String get pickupPointPlaceRequired;

  /// No description provided for @pickupAddPoint.
  ///
  /// In en, this message translates to:
  /// **'Add a pickup point'**
  String get pickupAddPoint;

  /// No description provided for @pickupRemovePoint.
  ///
  /// In en, this message translates to:
  /// **'Remove this point'**
  String get pickupRemovePoint;

  /// No description provided for @checkoutChoosePickupPoint.
  ///
  /// In en, this message translates to:
  /// **'Choose where to collect your order'**
  String get checkoutChoosePickupPoint;

  /// No description provided for @adminShortDescription.
  ///
  /// In en, this message translates to:
  /// **'Short Description'**
  String get adminShortDescription;

  /// No description provided for @adminAddTechnician.
  ///
  /// In en, this message translates to:
  /// **'Add Technician'**
  String get adminAddTechnician;

  /// No description provided for @adminEditTechnician.
  ///
  /// In en, this message translates to:
  /// **'Edit Technician'**
  String get adminEditTechnician;

  /// No description provided for @adminDeactivateTechnician.
  ///
  /// In en, this message translates to:
  /// **'Deactivate technician'**
  String get adminDeactivateTechnician;

  /// No description provided for @adminDeactivateTechnicianBody.
  ///
  /// In en, this message translates to:
  /// **'Deactivate \"{name}\"? They will no longer be available for new installation jobs.'**
  String adminDeactivateTechnicianBody(String name);

  /// No description provided for @adminTechnicianDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Technician deactivated.'**
  String get adminTechnicianDeactivated;

  /// No description provided for @adminTechniciansLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your technicians.'**
  String get adminTechniciansLoadFailed;

  /// No description provided for @adminTechniciansEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have not added any technicians yet.\nTap \"Add Technician\" to create your first technician account.'**
  String get adminTechniciansEmpty;

  /// No description provided for @adminActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get adminActive;

  /// No description provided for @adminInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get adminInactive;

  /// No description provided for @adminTechnicianUpdated.
  ///
  /// In en, this message translates to:
  /// **'Technician updated.'**
  String get adminTechnicianUpdated;

  /// No description provided for @adminTechnicianNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Technician name is required.'**
  String get adminTechnicianNameRequired;

  /// No description provided for @adminPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required.'**
  String get adminPhoneRequired;

  /// No description provided for @adminTechnicianEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Technician email is required.'**
  String get adminTechnicianEmailRequired;

  /// No description provided for @adminInactiveTechnicianNote.
  ///
  /// In en, this message translates to:
  /// **'Inactive technicians cannot be assigned to new jobs.'**
  String get adminInactiveTechnicianNote;

  /// No description provided for @techDashboardLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your dashboard.'**
  String get techDashboardLoadFailed;

  /// No description provided for @techWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String techWelcome(String name);

  /// No description provided for @techTotalJobs.
  ///
  /// In en, this message translates to:
  /// **'Total Jobs'**
  String get techTotalJobs;

  /// No description provided for @techUpcomingJobs.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Jobs'**
  String get techUpcomingJobs;

  /// No description provided for @techNoPendingJobs.
  ///
  /// In en, this message translates to:
  /// **'No pending jobs right now.'**
  String get techNoPendingJobs;

  /// No description provided for @techJobsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your jobs.'**
  String get techJobsLoadFailed;

  /// No description provided for @techNoJobsAssigned.
  ///
  /// In en, this message translates to:
  /// **'No installation jobs assigned to you yet.'**
  String get techNoJobsAssigned;

  /// No description provided for @techJobCompleted.
  ///
  /// In en, this message translates to:
  /// **'This job is completed.'**
  String get techJobCompleted;

  /// No description provided for @techAwaitingPayment.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the company to confirm the payment.'**
  String get techAwaitingPayment;

  /// No description provided for @techAwaitingPaymentHint.
  ///
  /// In en, this message translates to:
  /// **'You can move this job on once the payment is confirmed.'**
  String get techAwaitingPaymentHint;

  /// No description provided for @techUpdateJobStatus.
  ///
  /// In en, this message translates to:
  /// **'Update job status'**
  String get techUpdateJobStatus;

  /// No description provided for @techChangeJobBody.
  ///
  /// In en, this message translates to:
  /// **'Change job #{id} to \"{status}\"? This cannot be undone.'**
  String techChangeJobBody(String id, String status);

  /// No description provided for @techJobMarked.
  ///
  /// In en, this message translates to:
  /// **'Job marked {status}.'**
  String techJobMarked(String status);

  /// No description provided for @techMarkInstallationCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark Installation Completed'**
  String get techMarkInstallationCompleted;

  /// No description provided for @techProfileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile.'**
  String get techProfileLoadFailed;

  /// No description provided for @techCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get techCompany;

  /// No description provided for @techMyDetails.
  ///
  /// In en, this message translates to:
  /// **'My Details'**
  String get techMyDetails;

  /// No description provided for @techEditName.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get techEditName;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} is coming soon'**
  String comingSoonTitle(String title);

  /// No description provided for @paymentAccountsManage.
  ///
  /// In en, this message translates to:
  /// **'Payment accounts'**
  String get paymentAccountsManage;

  /// No description provided for @paymentAccountsIntro.
  ///
  /// In en, this message translates to:
  /// **'Customers transfer their order payments to these accounts. Add at least one so customers can pay you.'**
  String get paymentAccountsIntro;

  /// No description provided for @paymentAccountsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No payment accounts yet.'**
  String get paymentAccountsEmpty;

  /// No description provided for @paymentAccountAdd.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get paymentAccountAdd;

  /// No description provided for @paymentAccountEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get paymentAccountEdit;

  /// No description provided for @paymentAccountBankName.
  ///
  /// In en, this message translates to:
  /// **'Bank / wallet name'**
  String get paymentAccountBankName;

  /// No description provided for @paymentAccountBankRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the bank or wallet name.'**
  String get paymentAccountBankRequired;

  /// No description provided for @paymentAccountHolderRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the account holder name.'**
  String get paymentAccountHolderRequired;

  /// No description provided for @paymentAccountNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the account number.'**
  String get paymentAccountNumberRequired;

  /// No description provided for @paymentAccountPhoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Linked phone number (optional)'**
  String get paymentAccountPhoneOptional;

  /// No description provided for @paymentAccountSaved.
  ///
  /// In en, this message translates to:
  /// **'Payment account saved.'**
  String get paymentAccountSaved;

  /// No description provided for @paymentAccountRemoved.
  ///
  /// In en, this message translates to:
  /// **'Payment account removed.'**
  String get paymentAccountRemoved;

  /// No description provided for @paymentAccountRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this account?'**
  String get paymentAccountRemoveTitle;

  /// No description provided for @paymentAccountRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'Customers will no longer see it on the payment screen.'**
  String get paymentAccountRemoveBody;

  /// No description provided for @paymentAccountLimit.
  ///
  /// In en, this message translates to:
  /// **'You can add up to {max} accounts.'**
  String paymentAccountLimit(int max);

  /// No description provided for @paymentNoAccountsForCompany.
  ///
  /// In en, this message translates to:
  /// **'This company has not added payment accounts yet, so it cannot receive a payment right now. Please contact the company.'**
  String get paymentNoAccountsForCompany;

  /// No description provided for @adminTechnicianAccountNote.
  ///
  /// In en, this message translates to:
  /// **'This creates the technician\'s account with a temporary password. Give them this email and password; they choose their own password the first time they sign in.'**
  String get adminTechnicianAccountNote;

  /// No description provided for @adminTechnicianTempPassword.
  ///
  /// In en, this message translates to:
  /// **'Temporary password'**
  String get adminTechnicianTempPassword;

  /// No description provided for @adminTechnicianPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a temporary password.'**
  String get adminTechnicianPasswordRequired;

  /// No description provided for @adminAddTechnicianSubmit.
  ///
  /// In en, this message translates to:
  /// **'Add technician'**
  String get adminAddTechnicianSubmit;

  /// No description provided for @adminTechnicianCreated.
  ///
  /// In en, this message translates to:
  /// **'Technician added. Share the email and temporary password with them.'**
  String get adminTechnicianCreated;

  /// No description provided for @technicianEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get technicianEmailInUse;

  /// No description provided for @technicianEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'This email address is not valid.'**
  String get technicianEmailInvalid;

  /// No description provided for @technicianPasswordWeak.
  ///
  /// In en, this message translates to:
  /// **'The temporary password is too weak. Choose a longer, harder one.'**
  String get technicianPasswordWeak;

  /// No description provided for @technicianTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a few minutes and try again.'**
  String get technicianTooManyRequests;

  /// No description provided for @technicianAuthDisabled.
  ///
  /// In en, this message translates to:
  /// **'Creating accounts by email is turned off for this project. Contact the platform administrator.'**
  String get technicianAuthDisabled;

  /// No description provided for @comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'This section will be available in a later update.'**
  String get comingSoonBody;

  /// No description provided for @navServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get navServices;

  /// No description provided for @navChats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get navChats;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @homeNoServices.
  ///
  /// In en, this message translates to:
  /// **'No services found'**
  String get homeNoServices;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search products, services and companies'**
  String get searchHint;

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecent;

  /// No description provided for @searchRemoveRecent.
  ///
  /// In en, this message translates to:
  /// **'Remove from history'**
  String get searchRemoveRecent;

  /// No description provided for @searchBrowseCategories.
  ///
  /// In en, this message translates to:
  /// **'Browse categories'**
  String get searchBrowseCategories;

  /// No description provided for @searchFor.
  ///
  /// In en, this message translates to:
  /// **'Search for “{query}”'**
  String searchFor(String query);

  /// No description provided for @searchAll.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String searchAll(int count);

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Products ({count})'**
  String searchProducts(int count);

  /// No description provided for @searchServices.
  ///
  /// In en, this message translates to:
  /// **'Services ({count})'**
  String searchServices(int count);

  /// No description provided for @searchCompanies.
  ///
  /// In en, this message translates to:
  /// **'Companies ({count})'**
  String searchCompanies(int count);

  /// No description provided for @searchSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all ({count})'**
  String searchSeeAll(int count);

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results for “{query}”'**
  String searchNoResults(String query);

  /// No description provided for @searchNoResultsTip.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling, try a shorter word, or browse a category.'**
  String get searchNoResultsTip;

  /// No description provided for @searchTypeProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get searchTypeProduct;

  /// No description provided for @searchTypeService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get searchTypeService;

  /// No description provided for @searchTypeCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get searchTypeCompany;

  /// No description provided for @homeServicesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Services could not be loaded.'**
  String get homeServicesLoadFailed;

  /// No description provided for @ordersTabProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get ordersTabProducts;

  /// No description provided for @ordersTabServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get ordersTabServices;

  /// No description provided for @serviceDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Service details'**
  String get serviceDetailsTitle;

  /// No description provided for @serviceAvailableCompanies.
  ///
  /// In en, this message translates to:
  /// **'Available companies'**
  String get serviceAvailableCompanies;

  /// No description provided for @serviceNoCompanies.
  ///
  /// In en, this message translates to:
  /// **'No company offers this service yet.'**
  String get serviceNoCompanies;

  /// No description provided for @serviceCompaniesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The companies could not be loaded.'**
  String get serviceCompaniesLoadFailed;

  /// No description provided for @serviceRequestAction.
  ///
  /// In en, this message translates to:
  /// **'Request service'**
  String get serviceRequestAction;

  /// No description provided for @serviceRequestFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Request service'**
  String get serviceRequestFormTitle;

  /// No description provided for @serviceRequestDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'What do you need?'**
  String get serviceRequestDetailsLabel;

  /// No description provided for @serviceRequestDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the work, the device or system, and anything the company should know.'**
  String get serviceRequestDetailsHint;

  /// No description provided for @serviceRequestDetailsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please describe what you need.'**
  String get serviceRequestDetailsRequired;

  /// No description provided for @serviceRequestLocationOptional.
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get serviceRequestLocationOptional;

  /// No description provided for @serviceRequestAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Where should the service be done?'**
  String get serviceRequestAddressHint;

  /// No description provided for @serviceRequestSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get serviceRequestSubmit;

  /// No description provided for @serviceRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Your request was sent. You can now chat with the company.'**
  String get serviceRequestSent;

  /// No description provided for @serviceRequestCreateDenied.
  ///
  /// In en, this message translates to:
  /// **'This request could not be sent. The company may no longer offer this service.'**
  String get serviceRequestCreateDenied;

  /// No description provided for @serviceRequestCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'The request could not be sent. Please try again.'**
  String get serviceRequestCreateFailed;

  /// No description provided for @serviceRequestUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'The request could not be updated. Please try again.'**
  String get serviceRequestUpdateFailed;

  /// No description provided for @serviceRequestsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Service requests could not be loaded.'**
  String get serviceRequestsLoadFailed;

  /// No description provided for @serviceRequestNotFound.
  ///
  /// In en, this message translates to:
  /// **'This service request was not found.'**
  String get serviceRequestNotFound;

  /// No description provided for @serviceRequestsEmptyCustomer.
  ///
  /// In en, this message translates to:
  /// **'You have not requested any services yet.'**
  String get serviceRequestsEmptyCustomer;

  /// No description provided for @serviceRequestsEmptyCompany.
  ///
  /// In en, this message translates to:
  /// **'No service requests yet.'**
  String get serviceRequestsEmptyCompany;

  /// No description provided for @serviceRequestDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Service request'**
  String get serviceRequestDetailsTitle;

  /// No description provided for @serviceRequestCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get serviceRequestCustomer;

  /// No description provided for @serviceRequestCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get serviceRequestCompany;

  /// No description provided for @serviceRequestPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get serviceRequestPrice;

  /// No description provided for @serviceRequestSentAt.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get serviceRequestSentAt;

  /// No description provided for @serviceRequestNumber.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get serviceRequestNumber;

  /// No description provided for @serviceRequestContact.
  ///
  /// In en, this message translates to:
  /// **'Contact and location'**
  String get serviceRequestContact;

  /// No description provided for @serviceRequestAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get serviceRequestAddress;

  /// No description provided for @serviceRequestOpenChat.
  ///
  /// In en, this message translates to:
  /// **'Open chat'**
  String get serviceRequestOpenChat;

  /// No description provided for @serviceRequestViewDetails.
  ///
  /// In en, this message translates to:
  /// **'Request details'**
  String get serviceRequestViewDetails;

  /// No description provided for @serviceRequestCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get serviceRequestCancel;

  /// No description provided for @serviceRequestCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this request?'**
  String get serviceRequestCancelTitle;

  /// No description provided for @serviceRequestCancelBody.
  ///
  /// In en, this message translates to:
  /// **'The company will see that you cancelled it. This cannot be undone.'**
  String get serviceRequestCancelBody;

  /// No description provided for @serviceRequestAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get serviceRequestAccept;

  /// No description provided for @serviceRequestReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get serviceRequestReject;

  /// No description provided for @serviceRequestRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject this request?'**
  String get serviceRequestRejectTitle;

  /// No description provided for @serviceRequestRejectBody.
  ///
  /// In en, this message translates to:
  /// **'The customer will see that the request was rejected. This cannot be undone.'**
  String get serviceRequestRejectBody;

  /// No description provided for @serviceRequestStart.
  ///
  /// In en, this message translates to:
  /// **'Start work'**
  String get serviceRequestStart;

  /// No description provided for @serviceRequestComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get serviceRequestComplete;

  /// No description provided for @serviceRequestStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get serviceRequestStatusPending;

  /// No description provided for @serviceRequestStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get serviceRequestStatusAccepted;

  /// No description provided for @serviceRequestStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get serviceRequestStatusRejected;

  /// No description provided for @serviceRequestStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get serviceRequestStatusInProgress;

  /// No description provided for @serviceRequestStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get serviceRequestStatusCompleted;

  /// No description provided for @serviceRequestStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get serviceRequestStatusCancelled;

  /// No description provided for @serviceRequestStatusLine.
  ///
  /// In en, this message translates to:
  /// **'Request status: {status}'**
  String serviceRequestStatusLine(String status);

  /// No description provided for @orderChatStatusLine.
  ///
  /// In en, this message translates to:
  /// **'Order status: {status}'**
  String orderChatStatusLine(String status);

  /// No description provided for @orderViewDetails.
  ///
  /// In en, this message translates to:
  /// **'Order details'**
  String get orderViewDetails;

  /// No description provided for @orderStartChat.
  ///
  /// In en, this message translates to:
  /// **'Start a conversation'**
  String get orderStartChat;

  /// No description provided for @chatStartDenied.
  ///
  /// In en, this message translates to:
  /// **'You cannot start a conversation about this order.'**
  String get chatStartDenied;

  /// No description provided for @chatStartFailed.
  ///
  /// In en, this message translates to:
  /// **'The conversation could not be started. Please try again.'**
  String get chatStartFailed;

  /// No description provided for @chatContactCompany.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get chatContactCompany;

  /// No description provided for @pushOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pushOpen;

  /// No description provided for @chatItemViewProduct.
  ///
  /// In en, this message translates to:
  /// **'View product'**
  String get chatItemViewProduct;

  /// No description provided for @chatItemViewService.
  ///
  /// In en, this message translates to:
  /// **'View service'**
  String get chatItemViewService;

  /// No description provided for @chatItemAvailable.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get chatItemAvailable;

  /// No description provided for @chatItemUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get chatItemUnavailable;

  /// No description provided for @chatToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get chatToday;

  /// No description provided for @chatYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get chatYesterday;

  /// No description provided for @chatNewMessages.
  ///
  /// In en, this message translates to:
  /// **'New messages'**
  String get chatNewMessages;

  /// No description provided for @chatActionReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get chatActionReply;

  /// No description provided for @chatActionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get chatActionCopy;

  /// No description provided for @chatActionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get chatActionEdit;

  /// No description provided for @chatActionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get chatActionDelete;

  /// No description provided for @chatCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get chatCopied;

  /// No description provided for @chatDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this message for both of you?'**
  String get chatDeleteConfirm;

  /// No description provided for @chatDraftCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get chatDraftCancel;

  /// No description provided for @chatDraftEditing.
  ///
  /// In en, this message translates to:
  /// **'Edit message'**
  String get chatDraftEditing;

  /// No description provided for @chatDraftReplying.
  ///
  /// In en, this message translates to:
  /// **'Replying to a message'**
  String get chatDraftReplying;

  /// No description provided for @chatMessageDeleted.
  ///
  /// In en, this message translates to:
  /// **'This message was deleted'**
  String get chatMessageDeleted;

  /// No description provided for @chatMessageEdited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get chatMessageEdited;

  /// No description provided for @chatEditWindowOver.
  ///
  /// In en, this message translates to:
  /// **'The 15-minute edit window has passed.'**
  String get chatEditWindowOver;

  /// No description provided for @chatPictureSend.
  ///
  /// In en, this message translates to:
  /// **'Send a picture'**
  String get chatPictureSend;

  /// No description provided for @chatPictureGallery.
  ///
  /// In en, this message translates to:
  /// **'From the gallery'**
  String get chatPictureGallery;

  /// No description provided for @chatPictureCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get chatPictureCamera;

  /// No description provided for @chatPictureFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare the picture. Choose another one.'**
  String get chatPictureFailed;

  /// No description provided for @chatPictureCaptionHint.
  ///
  /// In en, this message translates to:
  /// **'Add a caption (optional), then send'**
  String get chatPictureCaptionHint;

  /// No description provided for @chatActionReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get chatActionReport;

  /// No description provided for @chatReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a message'**
  String get chatReportTitle;

  /// No description provided for @chatReportAbuse.
  ///
  /// In en, this message translates to:
  /// **'Abuse'**
  String get chatReportAbuse;

  /// No description provided for @chatReportFraud.
  ///
  /// In en, this message translates to:
  /// **'Fraud'**
  String get chatReportFraud;

  /// No description provided for @chatReportSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get chatReportSpam;

  /// No description provided for @chatReportNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get chatReportNoteHint;

  /// No description provided for @chatReportSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get chatReportSend;

  /// No description provided for @chatReportSent.
  ///
  /// In en, this message translates to:
  /// **'Report sent. Follow it in My reports.'**
  String get chatReportSent;

  /// No description provided for @chatReportDefaultDetails.
  ///
  /// In en, this message translates to:
  /// **'Report of a message'**
  String get chatReportDefaultDetails;

  /// No description provided for @chatReportSubject.
  ///
  /// In en, this message translates to:
  /// **'Report of a chat message with {name}'**
  String chatReportSubject(String name);

  /// No description provided for @reportReasonChat.
  ///
  /// In en, this message translates to:
  /// **'Chat message: {reason}'**
  String reportReasonChat(String reason);

  /// No description provided for @productConditionTitle.
  ///
  /// In en, this message translates to:
  /// **'Condition and warranty'**
  String get productConditionTitle;

  /// No description provided for @productConditionNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get productConditionNew;

  /// No description provided for @productConditionUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get productConditionUsed;

  /// No description provided for @productConditionRefurbished.
  ///
  /// In en, this message translates to:
  /// **'Refurbished'**
  String get productConditionRefurbished;

  /// No description provided for @productWarrantyMonthsLabel.
  ///
  /// In en, this message translates to:
  /// **'Warranty (months)'**
  String get productWarrantyMonthsLabel;

  /// No description provided for @productWarrantyHint.
  ///
  /// In en, this message translates to:
  /// **'Leave it empty for no warranty. 12 = one year.'**
  String get productWarrantyHint;

  /// No description provided for @productWarrantyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Write a whole number from 0 to 120.'**
  String get productWarrantyInvalid;

  /// No description provided for @productWarrantyYears.
  ///
  /// In en, this message translates to:
  /// **'{years, plural, =1{1-year warranty} other{{years}-year warranty}}'**
  String productWarrantyYears(int years);

  /// No description provided for @productWarrantyMonthsCount.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =1{1-month warranty} other{{months}-month warranty}}'**
  String productWarrantyMonthsCount(int months);

  /// No description provided for @orderCancelledAtCustomerRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancelled at your request, after the company agreed.'**
  String get orderCancelledAtCustomerRequest;

  /// No description provided for @orderCancelRequestSection.
  ///
  /// In en, this message translates to:
  /// **'Cancel the order'**
  String get orderCancelRequestSection;

  /// No description provided for @orderCancelRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask to cancel the order'**
  String get orderCancelRequestTitle;

  /// No description provided for @orderCancelRequestHint.
  ///
  /// In en, this message translates to:
  /// **'Why do you want to cancel?'**
  String get orderCancelRequestHint;

  /// No description provided for @orderCancelRequestSend.
  ///
  /// In en, this message translates to:
  /// **'Send the cancel request'**
  String get orderCancelRequestSend;

  /// No description provided for @orderCancelRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Your cancel request was sent to the company.'**
  String get orderCancelRequestSent;

  /// No description provided for @orderCancelRequestButton.
  ///
  /// In en, this message translates to:
  /// **'Ask to cancel the order'**
  String get orderCancelRequestButton;

  /// No description provided for @orderCancelRequestExplain.
  ///
  /// In en, this message translates to:
  /// **'You paid for this order, so the company cancels it once it agrees and gives the money back.'**
  String get orderCancelRequestExplain;

  /// No description provided for @orderCancelRequestPending.
  ///
  /// In en, this message translates to:
  /// **'You asked to cancel this order: waiting for the company.'**
  String get orderCancelRequestPending;

  /// No description provided for @orderCancelRequestDeclined.
  ///
  /// In en, this message translates to:
  /// **'The company declined the cancel request.'**
  String get orderCancelRequestDeclined;

  /// No description provided for @orderCancelRequestFromCustomer.
  ///
  /// In en, this message translates to:
  /// **'Cancel request from the customer'**
  String get orderCancelRequestFromCustomer;

  /// No description provided for @orderCancelRequestAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept and cancel the order'**
  String get orderCancelRequestAccept;

  /// No description provided for @orderCancelRequestAcceptBody.
  ///
  /// In en, this message translates to:
  /// **'The order is cancelled, the quantity goes back to stock, and you return the money outside the app.'**
  String get orderCancelRequestAcceptBody;

  /// No description provided for @orderCancelRequestAccepted.
  ///
  /// In en, this message translates to:
  /// **'Cancelled at the customer\'s request. Return the money outside the app.'**
  String get orderCancelRequestAccepted;

  /// No description provided for @orderCancelRequestDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get orderCancelRequestDecline;

  /// No description provided for @orderCancelRequestDeclineHint.
  ///
  /// In en, this message translates to:
  /// **'Why decline? (the customer sees it)'**
  String get orderCancelRequestDeclineHint;

  /// No description provided for @orderCancelRequestDeclineSent.
  ///
  /// In en, this message translates to:
  /// **'The decline was sent to the customer.'**
  String get orderCancelRequestDeclineSent;

  /// No description provided for @orderCancelRequestReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {text}'**
  String orderCancelRequestReason(String text);

  /// No description provided for @orderCancelRequestReply.
  ///
  /// In en, this message translates to:
  /// **'The company\'s reply: {text}'**
  String orderCancelRequestReply(String text);

  /// No description provided for @orderCancelRequestChat.
  ///
  /// In en, this message translates to:
  /// **'Request to cancel the order: {text}'**
  String orderCancelRequestChat(String text);

  /// No description provided for @orderCancelRequestDeclinedChat.
  ///
  /// In en, this message translates to:
  /// **'We did not accept the cancel request: {text}'**
  String orderCancelRequestDeclinedChat(String text);

  /// No description provided for @orderCancelRequestAcceptedChat.
  ///
  /// In en, this message translates to:
  /// **'We accepted the request to cancel order #{text}. We will contact you to return the money you transferred.'**
  String orderCancelRequestAcceptedChat(String text);

  /// No description provided for @chatInquirySubject.
  ///
  /// In en, this message translates to:
  /// **'Question: {subject}'**
  String chatInquirySubject(String subject);

  /// No description provided for @chatInquiryStatusLine.
  ///
  /// In en, this message translates to:
  /// **'A question before ordering - no order yet'**
  String get chatInquiryStatusLine;

  /// No description provided for @chatInquiryDenied.
  ///
  /// In en, this message translates to:
  /// **'You can\'t message this company right now.'**
  String get chatInquiryDenied;

  /// No description provided for @chatsEmptyCustomer.
  ///
  /// In en, this message translates to:
  /// **'No chats yet. Tap Contact on a product or service, or place an order, and your conversation with the company appears here.'**
  String get chatsEmptyCustomer;

  /// No description provided for @chatsEmptyCompany.
  ///
  /// In en, this message translates to:
  /// **'No chats yet. Customers\' questions and every order or service request sent to your company open a conversation here.'**
  String get chatsEmptyCompany;

  /// No description provided for @chatNoMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get chatNoMessagesYet;

  /// No description provided for @chatEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Write to start the conversation.'**
  String get chatEmpty;

  /// No description provided for @chatInputHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get chatInputHint;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// No description provided for @chatYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get chatYou;

  /// No description provided for @chatYouPrefix.
  ///
  /// In en, this message translates to:
  /// **'You: {text}'**
  String chatYouPrefix(String text);

  /// No description provided for @chatYesterdayAt.
  ///
  /// In en, this message translates to:
  /// **'Yesterday {time}'**
  String chatYesterdayAt(String time);

  /// No description provided for @chatCustomerFallback.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get chatCustomerFallback;

  /// No description provided for @chatUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get chatUnread;

  /// No description provided for @chatNotFound.
  ///
  /// In en, this message translates to:
  /// **'This conversation was not found.'**
  String get chatNotFound;

  /// No description provided for @chatLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The chat could not be loaded.'**
  String get chatLoadFailed;

  /// No description provided for @chatSendDenied.
  ///
  /// In en, this message translates to:
  /// **'You cannot send messages in this conversation.'**
  String get chatSendDenied;

  /// No description provided for @chatSendFailed.
  ///
  /// In en, this message translates to:
  /// **'The message could not be sent. Please try again.'**
  String get chatSendFailed;

  /// No description provided for @chatMessageInvalid.
  ///
  /// In en, this message translates to:
  /// **'Write a message of up to 2000 characters.'**
  String get chatMessageInvalid;

  /// No description provided for @adminServicesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Services could not be loaded.'**
  String get adminServicesLoadFailed;

  /// No description provided for @adminServicesOffered.
  ///
  /// In en, this message translates to:
  /// **'Services you offer'**
  String get adminServicesOffered;

  /// No description provided for @adminServicesOfferedEmpty.
  ///
  /// In en, this message translates to:
  /// **'You do not offer any services yet. Create one to start receiving requests.'**
  String get adminServicesOfferedEmpty;

  /// No description provided for @adminServicesAvailable.
  ///
  /// In en, this message translates to:
  /// **'From the platform catalogue'**
  String get adminServicesAvailable;

  /// No description provided for @adminServicesCatalogueEmpty.
  ///
  /// In en, this message translates to:
  /// **'The service catalogue is empty for now.'**
  String get adminServicesCatalogueEmpty;

  /// No description provided for @adminServicesAllAdded.
  ///
  /// In en, this message translates to:
  /// **'You already offer every service in the catalogue.'**
  String get adminServicesAllAdded;

  /// No description provided for @adminServiceAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get adminServiceAdd;

  /// No description provided for @adminServiceSaved.
  ///
  /// In en, this message translates to:
  /// **'Service saved.'**
  String get adminServiceSaved;

  /// No description provided for @adminServiceRemoved.
  ///
  /// In en, this message translates to:
  /// **'Service removed.'**
  String get adminServiceRemoved;

  /// No description provided for @adminServiceRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop offering this service?'**
  String get adminServiceRemoveTitle;

  /// No description provided for @adminServiceRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'Customers will no longer be able to request {name} from your company. Existing requests are kept.'**
  String adminServiceRemoveBody(String name);

  /// No description provided for @adminServicePriceHelper.
  ///
  /// In en, this message translates to:
  /// **'Leave empty if you do not want to show a price.'**
  String get adminServicePriceHelper;

  /// No description provided for @adminServiceNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note for customers (optional)'**
  String get adminServiceNoteLabel;

  /// No description provided for @adminServiceNoteHint.
  ///
  /// In en, this message translates to:
  /// **'For example: done on site or remotely, what is included'**
  String get adminServiceNoteHint;

  /// No description provided for @companyServiceAlreadyOffered.
  ///
  /// In en, this message translates to:
  /// **'Your company already offers this service.'**
  String get companyServiceAlreadyOffered;

  /// No description provided for @companyServiceNotFound.
  ///
  /// In en, this message translates to:
  /// **'This service is no longer available.'**
  String get companyServiceNotFound;

  /// No description provided for @offerDiscountBadge.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off'**
  String offerDiscountBadge(int percent);

  /// No description provided for @homeFeaturedOffers.
  ///
  /// In en, this message translates to:
  /// **'Featured offers'**
  String get homeFeaturedOffers;

  /// No description provided for @adminAddOffer.
  ///
  /// In en, this message translates to:
  /// **'Add Offer'**
  String get adminAddOffer;

  /// No description provided for @offerPickProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a product'**
  String get offerPickProductTitle;

  /// No description provided for @offerPickProductEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add a product with a price first, then put it on offer.'**
  String get offerPickProductEmpty;

  /// No description provided for @offerNormalPrice.
  ///
  /// In en, this message translates to:
  /// **'Normal price: {price} {currency}'**
  String offerNormalPrice(String price, String currency);

  /// No description provided for @offerPriceTooHigh.
  ///
  /// In en, this message translates to:
  /// **'The offer price must be lower than the normal price.'**
  String get offerPriceTooHigh;

  /// No description provided for @offerNoEndDate.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get offerNoEndDate;

  /// No description provided for @offerEndsHint.
  ///
  /// In en, this message translates to:
  /// **'After this date the product goes back to its normal price and leaves the offers.'**
  String get offerEndsHint;

  /// No description provided for @offerRemove.
  ///
  /// In en, this message translates to:
  /// **'End offer'**
  String get offerRemove;

  /// No description provided for @offerSaved.
  ///
  /// In en, this message translates to:
  /// **'Offer saved.'**
  String get offerSaved;

  /// No description provided for @offerRemoved.
  ///
  /// In en, this message translates to:
  /// **'Offer ended.'**
  String get offerRemoved;

  /// No description provided for @offerEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String offerEndsOn(String date);

  /// No description provided for @offerEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit offer'**
  String get offerEdit;

  /// No description provided for @offerNeedsPrice.
  ///
  /// In en, this message translates to:
  /// **'Set a price for this product first to put it on offer.'**
  String get offerNeedsPrice;

  /// No description provided for @formPriceBelowOffer.
  ///
  /// In en, this message translates to:
  /// **'This product is on offer at {price}. The price must be higher than that, or end the offer first.'**
  String formPriceBelowOffer(String price);

  /// No description provided for @offerKindProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get offerKindProduct;

  /// No description provided for @offerKindService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get offerKindService;

  /// No description provided for @offerBadgeDiscount.
  ///
  /// In en, this message translates to:
  /// **'% off'**
  String get offerBadgeDiscount;

  /// No description provided for @offerBadgeSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special offer'**
  String get offerBadgeSpecial;

  /// No description provided for @offerBadgeLimited.
  ///
  /// In en, this message translates to:
  /// **'Limited time'**
  String get offerBadgeLimited;

  /// No description provided for @offerNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New offer'**
  String get offerNewTitle;

  /// No description provided for @offerOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Offer on'**
  String get offerOnLabel;

  /// No description provided for @offerChooseItem.
  ///
  /// In en, this message translates to:
  /// **'Choose from your catalog'**
  String get offerChooseItem;

  /// No description provided for @offerChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get offerChange;

  /// No description provided for @offerNewProduct.
  ///
  /// In en, this message translates to:
  /// **'New product on offer'**
  String get offerNewProduct;

  /// No description provided for @offerNewService.
  ///
  /// In en, this message translates to:
  /// **'New service on offer'**
  String get offerNewService;

  /// No description provided for @offerPickServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a service'**
  String get offerPickServiceTitle;

  /// No description provided for @offerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get offerSearchHint;

  /// No description provided for @offerItemNoPrice.
  ///
  /// In en, this message translates to:
  /// **'No price - set one first'**
  String get offerItemNoPrice;

  /// No description provided for @offerPickServiceEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add a service with a price first, then put it on offer.'**
  String get offerPickServiceEmpty;

  /// No description provided for @offerDiscountMethod.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get offerDiscountMethod;

  /// No description provided for @offerModePercent.
  ///
  /// In en, this message translates to:
  /// **'Percentage'**
  String get offerModePercent;

  /// No description provided for @offerModePrice.
  ///
  /// In en, this message translates to:
  /// **'New price'**
  String get offerModePrice;

  /// No description provided for @offerPercentLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount (%)'**
  String get offerPercentLabel;

  /// No description provided for @offerPercentInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a percentage from 1 to 99.'**
  String get offerPercentInvalid;

  /// No description provided for @offerComputedPrice.
  ///
  /// In en, this message translates to:
  /// **'Offer price: {price} {currency}'**
  String offerComputedPrice(String price, String currency);

  /// No description provided for @offerDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get offerDuration;

  /// No description provided for @offerDuration3Days.
  ///
  /// In en, this message translates to:
  /// **'3 days'**
  String get offerDuration3Days;

  /// No description provided for @offerDurationWeek.
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get offerDurationWeek;

  /// No description provided for @offerDurationMonth.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get offerDurationMonth;

  /// No description provided for @offerDurationNone.
  ///
  /// In en, this message translates to:
  /// **'No end'**
  String get offerDurationNone;

  /// No description provided for @offerDurationCustom.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get offerDurationCustom;

  /// No description provided for @offerEndDatePast.
  ///
  /// In en, this message translates to:
  /// **'Choose an end date in the future.'**
  String get offerEndDatePast;

  /// No description provided for @offerBadgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Badge'**
  String get offerBadgeLabel;

  /// No description provided for @offerPreviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'Choose a product or service to preview the offer as customers will see it.'**
  String get offerPreviewEmpty;

  /// No description provided for @offerSaves.
  ///
  /// In en, this message translates to:
  /// **'Saves {amount} {currency}'**
  String offerSaves(String amount, String currency);

  /// No description provided for @offerPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish offer'**
  String get offerPublish;

  /// No description provided for @offerPublished.
  ///
  /// In en, this message translates to:
  /// **'Offer published.'**
  String get offerPublished;

  /// No description provided for @offerEndConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'End this offer?'**
  String get offerEndConfirmTitle;

  /// No description provided for @offerEndConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'“{name}” goes back to its normal price and leaves the offers.'**
  String offerEndConfirmBody(String name);

  /// No description provided for @offerPickItemRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a product or service for the offer.'**
  String get offerPickItemRequired;

  /// No description provided for @catalogOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get catalogOffers;

  /// No description provided for @offersRunning.
  ///
  /// In en, this message translates to:
  /// **'Running ({count})'**
  String offersRunning(int count);

  /// No description provided for @offersEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended ({count})'**
  String offersEnded(int count);

  /// No description provided for @offersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No offers yet. Put any product or service on offer to show it to customers in Featured offers.'**
  String get offersEmpty;

  /// No description provided for @offerEndedOn.
  ///
  /// In en, this message translates to:
  /// **'Ended {date}'**
  String offerEndedOn(String date);

  /// No description provided for @offerAddCta.
  ///
  /// In en, this message translates to:
  /// **'Add offer'**
  String get offerAddCta;

  /// No description provided for @reviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get reviewsTitle;

  /// No description provided for @reviewsNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get reviewsNew;

  /// No description provided for @reviewsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet.'**
  String get reviewsEmpty;

  /// No description provided for @reviewsSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all ratings ({count})'**
  String reviewsSeeAll(int count);

  /// No description provided for @reviewsBasedOn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 rating} other{{count} ratings}}'**
  String reviewsBasedOn(int count);

  /// No description provided for @reviewPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'How was your experience?'**
  String get reviewPromptTitle;

  /// No description provided for @reviewPromptBody.
  ///
  /// In en, this message translates to:
  /// **'Your rating helps other customers choose, and helps the company improve.'**
  String get reviewPromptBody;

  /// No description provided for @reviewRateAction.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get reviewRateAction;

  /// No description provided for @reviewRateOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate your order'**
  String get reviewRateOrderTitle;

  /// No description provided for @reviewRateServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate the service'**
  String get reviewRateServiceTitle;

  /// No description provided for @reviewYours.
  ///
  /// In en, this message translates to:
  /// **'Your rating'**
  String get reviewYours;

  /// No description provided for @reviewEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit rating'**
  String get reviewEditAction;

  /// No description provided for @reviewEditUntil.
  ///
  /// In en, this message translates to:
  /// **'You can change it until {date}.'**
  String reviewEditUntil(String date);

  /// No description provided for @reviewStars1.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get reviewStars1;

  /// No description provided for @reviewStars2.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get reviewStars2;

  /// No description provided for @reviewStars3.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get reviewStars3;

  /// No description provided for @reviewStars4.
  ///
  /// In en, this message translates to:
  /// **'Very good'**
  String get reviewStars4;

  /// No description provided for @reviewStars5.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get reviewStars5;

  /// No description provided for @reviewTapStars.
  ///
  /// In en, this message translates to:
  /// **'Tap the stars to rate'**
  String get reviewTapStars;

  /// No description provided for @reviewStarsRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose the stars first.'**
  String get reviewStarsRequired;

  /// No description provided for @reviewStarsSemantics.
  ///
  /// In en, this message translates to:
  /// **'{count} of 5 stars'**
  String reviewStarsSemantics(int count);

  /// No description provided for @reviewTagsLabel.
  ///
  /// In en, this message translates to:
  /// **'What stood out? (optional)'**
  String get reviewTagsLabel;

  /// No description provided for @reviewTagQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get reviewTagQuality;

  /// No description provided for @reviewTagDelivery.
  ///
  /// In en, this message translates to:
  /// **'Fast delivery'**
  String get reviewTagDelivery;

  /// No description provided for @reviewTagPunctual.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get reviewTagPunctual;

  /// No description provided for @reviewTagService.
  ///
  /// In en, this message translates to:
  /// **'Good service'**
  String get reviewTagService;

  /// No description provided for @reviewTagPrice.
  ///
  /// In en, this message translates to:
  /// **'Fair price'**
  String get reviewTagPrice;

  /// No description provided for @reviewCommentLabel.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get reviewCommentLabel;

  /// No description provided for @reviewCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Tell others about your experience'**
  String get reviewCommentHint;

  /// No description provided for @reviewSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send rating'**
  String get reviewSubmit;

  /// No description provided for @reviewSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get reviewSave;

  /// No description provided for @reviewThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks, your rating is saved.'**
  String get reviewThanks;

  /// No description provided for @reviewUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your rating was updated.'**
  String get reviewUpdated;

  /// No description provided for @reviewVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified customer'**
  String get reviewVerified;

  /// No description provided for @reviewAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get reviewAnonymous;

  /// No description provided for @reviewCompanyReply.
  ///
  /// In en, this message translates to:
  /// **'Company\'s reply'**
  String get reviewCompanyReply;

  /// No description provided for @reviewReplyAction.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reviewReplyAction;

  /// No description provided for @reviewEditReplyAction.
  ///
  /// In en, this message translates to:
  /// **'Edit reply'**
  String get reviewEditReplyAction;

  /// No description provided for @reviewReplyTitle.
  ///
  /// In en, this message translates to:
  /// **'Reply to the customer'**
  String get reviewReplyTitle;

  /// No description provided for @reviewReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Thank the customer or explain what happened'**
  String get reviewReplyHint;

  /// No description provided for @reviewReplySend.
  ///
  /// In en, this message translates to:
  /// **'Send reply'**
  String get reviewReplySend;

  /// No description provided for @reviewReplySaved.
  ///
  /// In en, this message translates to:
  /// **'Reply saved.'**
  String get reviewReplySaved;

  /// No description provided for @reviewReplyRequired.
  ///
  /// In en, this message translates to:
  /// **'Write a reply first.'**
  String get reviewReplyRequired;

  /// No description provided for @reviewHiddenByAdmin.
  ///
  /// In en, this message translates to:
  /// **'Hidden by the platform admin'**
  String get reviewHiddenByAdmin;

  /// No description provided for @reviewNotRatedYet.
  ///
  /// In en, this message translates to:
  /// **'The customer hasn\'t rated this yet.'**
  String get reviewNotRatedYet;

  /// No description provided for @companyReviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer ratings'**
  String get companyReviewsTitle;

  /// No description provided for @companyReviewsNeedReply.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 without a reply} other{{count} without a reply}}'**
  String companyReviewsNeedReply(int count);

  /// No description provided for @reviewSaveDenied.
  ///
  /// In en, this message translates to:
  /// **'You can\'t rate this.'**
  String get reviewSaveDenied;

  /// No description provided for @reviewSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the rating. Try again.'**
  String get reviewSaveFailed;

  /// No description provided for @reviewReplyFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the reply. Try again.'**
  String get reviewReplyFailed;

  /// No description provided for @reviewLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the ratings.'**
  String get reviewLoadFailed;

  /// No description provided for @notifNewReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'New rating'**
  String get notifNewReviewTitle;

  /// No description provided for @notifNewReviewBody.
  ///
  /// In en, this message translates to:
  /// **'A customer rated \"{product}\".'**
  String notifNewReviewBody(String product);

  /// No description provided for @notifReviewReplyTitle.
  ///
  /// In en, this message translates to:
  /// **'The company replied'**
  String get notifReviewReplyTitle;

  /// No description provided for @notifReviewReplyBody.
  ///
  /// In en, this message translates to:
  /// **'The company replied to your rating of \"{product}\".'**
  String notifReviewReplyBody(String product);

  /// No description provided for @phoneCountryCodeOf.
  ///
  /// In en, this message translates to:
  /// **'Country code: {country} {code}'**
  String phoneCountryCodeOf(String country, String code);

  /// No description provided for @phoneChooseCountry.
  ///
  /// In en, this message translates to:
  /// **'Choose the country code'**
  String get phoneChooseCountry;

  /// No description provided for @phoneCountrySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by country or code'**
  String get phoneCountrySearchHint;

  /// No description provided for @phoneCountriesCommon.
  ///
  /// In en, this message translates to:
  /// **'Most used'**
  String get phoneCountriesCommon;

  /// No description provided for @phoneCountriesAll.
  ///
  /// In en, this message translates to:
  /// **'All countries'**
  String get phoneCountriesAll;

  /// No description provided for @phoneCountryNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No country matches your search.'**
  String get phoneCountryNoMatch;

  /// No description provided for @phoneDigitsExact.
  ///
  /// In en, this message translates to:
  /// **'Enter {count} digits after {code}.'**
  String phoneDigitsExact(int count, String code);

  /// No description provided for @notifNewServiceRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'New service request'**
  String get notifNewServiceRequestTitle;

  /// No description provided for @notifNewServiceRequestBody.
  ///
  /// In en, this message translates to:
  /// **'A customer requested \"{service}\".'**
  String notifNewServiceRequestBody(String service);

  /// No description provided for @notifServiceRequestAcceptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Request accepted'**
  String get notifServiceRequestAcceptedTitle;

  /// No description provided for @notifServiceRequestAcceptedBody.
  ///
  /// In en, this message translates to:
  /// **'Your request for \"{service}\" was accepted.'**
  String notifServiceRequestAcceptedBody(String service);

  /// No description provided for @notifServiceRequestRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Request declined'**
  String get notifServiceRequestRejectedTitle;

  /// No description provided for @notifServiceRequestRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Your request for \"{service}\" was declined.'**
  String notifServiceRequestRejectedBody(String service);

  /// No description provided for @notifServiceRequestInProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Work has started'**
  String get notifServiceRequestInProgressTitle;

  /// No description provided for @notifServiceRequestInProgressBody.
  ///
  /// In en, this message translates to:
  /// **'Work has started on your request for \"{service}\".'**
  String notifServiceRequestInProgressBody(String service);

  /// No description provided for @notifServiceRequestCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Request completed'**
  String get notifServiceRequestCompletedTitle;

  /// No description provided for @notifServiceRequestCompletedBody.
  ///
  /// In en, this message translates to:
  /// **'Your request for \"{service}\" has been completed.'**
  String notifServiceRequestCompletedBody(String service);

  /// No description provided for @notifServiceRequestCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled'**
  String get notifServiceRequestCancelledTitle;

  /// No description provided for @notifServiceRequestCancelledBody.
  ///
  /// In en, this message translates to:
  /// **'A customer cancelled the request for \"{service}\".'**
  String notifServiceRequestCancelledBody(String service);

  /// No description provided for @homeShopByCategory.
  ///
  /// In en, this message translates to:
  /// **'Shop by category'**
  String get homeShopByCategory;

  /// No description provided for @homeServicesByCategory.
  ///
  /// In en, this message translates to:
  /// **'Services by category'**
  String get homeServicesByCategory;

  /// No description provided for @homeShopNow.
  ///
  /// In en, this message translates to:
  /// **'Shop now'**
  String get homeShopNow;

  /// No description provided for @homeTrustDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery to your location'**
  String get homeTrustDelivery;

  /// No description provided for @homeTrustInstallation.
  ///
  /// In en, this message translates to:
  /// **'Installation by a technician'**
  String get homeTrustInstallation;

  /// No description provided for @homeVerifiedCompanies.
  ///
  /// In en, this message translates to:
  /// **'Top companies'**
  String get homeVerifiedCompanies;

  /// No description provided for @homeAllCompanies.
  ///
  /// In en, this message translates to:
  /// **'All companies'**
  String get homeAllCompanies;

  /// No description provided for @homeOffersEndsIn.
  ///
  /// In en, this message translates to:
  /// **'Ends in'**
  String get homeOffersEndsIn;

  /// No description provided for @homeOffersEndsInDays.
  ///
  /// In en, this message translates to:
  /// **'Ends in {days, plural, =1{1 day} other{{days} days}}'**
  String homeOffersEndsInDays(int days);

  /// No description provided for @homeRecentlyAdded.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get homeRecentlyAdded;

  /// No description provided for @homeNewBadge.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get homeNewBadge;

  /// No description provided for @homeAllProducts.
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get homeAllProducts;

  /// No description provided for @homeSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get homeSortNewest;

  /// No description provided for @homeSortPriceLow.
  ///
  /// In en, this message translates to:
  /// **'Price: low to high'**
  String get homeSortPriceLow;

  /// No description provided for @homeSortPriceHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: high to low'**
  String get homeSortPriceHigh;

  /// No description provided for @homeSortTopRated.
  ///
  /// In en, this message translates to:
  /// **'Highest rated'**
  String get homeSortTopRated;

  /// No description provided for @homeSortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get homeSortName;

  /// No description provided for @homeSortMostReviewed.
  ///
  /// In en, this message translates to:
  /// **'Most reviewed'**
  String get homeSortMostReviewed;

  /// No description provided for @homeFilterOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get homeFilterOffers;

  /// No description provided for @homeFilterDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get homeFilterDelivery;

  /// No description provided for @homeFilterInstallation.
  ///
  /// In en, this message translates to:
  /// **'Installation'**
  String get homeFilterInstallation;

  /// No description provided for @homeFilterTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get homeFilterTopRated;

  /// No description provided for @homeNoRatingsYet.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet'**
  String get homeNoRatingsYet;

  /// No description provided for @homeNoMatchingProducts.
  ///
  /// In en, this message translates to:
  /// **'No products match these filters'**
  String get homeNoMatchingProducts;

  /// No description provided for @homeServiceBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Need a technician?'**
  String get homeServiceBannerTitle;

  /// No description provided for @homeServiceBannerBody.
  ///
  /// In en, this message translates to:
  /// **'Describe what you need and get price offers from verified companies.'**
  String get homeServiceBannerBody;

  /// No description provided for @homeStepDescribe.
  ///
  /// In en, this message translates to:
  /// **'Describe your request'**
  String get homeStepDescribe;

  /// No description provided for @homeStepCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare offers'**
  String get homeStepCompare;

  /// No description provided for @homeStepArrives.
  ///
  /// In en, this message translates to:
  /// **'Your technician arrives'**
  String get homeStepArrives;

  /// No description provided for @homeMostRequested.
  ///
  /// In en, this message translates to:
  /// **'Most requested'**
  String get homeMostRequested;

  /// No description provided for @homeStartsFrom.
  ///
  /// In en, this message translates to:
  /// **'Starts from'**
  String get homeStartsFrom;

  /// No description provided for @homeCompaniesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 verified company} other{{count} verified companies}}'**
  String homeCompaniesCount(int count);

  /// No description provided for @homeCompanyVerified.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get homeCompanyVerified;

  /// No description provided for @homeVisitCompany.
  ///
  /// In en, this message translates to:
  /// **'Visit company'**
  String get homeVisitCompany;

  /// No description provided for @maintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Under maintenance'**
  String get maintenanceTitle;

  /// No description provided for @maintenanceTryLater.
  ///
  /// In en, this message translates to:
  /// **'Please try again in a little while.'**
  String get maintenanceTryLater;

  /// No description provided for @announcementDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get announcementDismiss;

  /// No description provided for @maintenanceBackAt.
  ///
  /// In en, this message translates to:
  /// **'Expected back: {time}'**
  String maintenanceBackAt(Object time);

  /// No description provided for @maintenanceBackIn.
  ///
  /// In en, this message translates to:
  /// **'That is in about {duration}.'**
  String maintenanceBackIn(Object duration);

  /// No description provided for @noticeDurationDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String noticeDurationDays(num count);

  /// No description provided for @noticeDurationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String noticeDurationHoursMinutes(Object hours, Object minutes);

  /// No description provided for @noticeDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String noticeDurationMinutes(num count);

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'A newer version of the app is needed to keep using it.'**
  String get updateRequiredBody;

  /// No description provided for @updateRequiredButton.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateRequiredButton;

  /// No description provided for @orderCancelledByAdmin.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by the platform.'**
  String get orderCancelledByAdmin;

  /// No description provided for @adminProductHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden by the platform'**
  String get adminProductHidden;

  /// No description provided for @adminProductHiddenReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get adminProductHiddenReason;

  /// No description provided for @adminProductHiddenNoReason.
  ///
  /// In en, this message translates to:
  /// **'No reason was given.'**
  String get adminProductHiddenNoReason;

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsHelp;

  /// No description provided for @reportFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportFormTitle;

  /// No description provided for @reportIntro.
  ///
  /// In en, this message translates to:
  /// **'Tell us what went wrong. The platform team reads every report and replies under My reports.'**
  String get reportIntro;

  /// No description provided for @reportReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get reportReasonLabel;

  /// No description provided for @reportReasonOrderProblem.
  ///
  /// In en, this message translates to:
  /// **'Order problem'**
  String get reportReasonOrderProblem;

  /// No description provided for @reportReasonPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get reportReasonPayment;

  /// No description provided for @reportReasonCompanyConduct.
  ///
  /// In en, this message translates to:
  /// **'A company\'s conduct'**
  String get reportReasonCompanyConduct;

  /// No description provided for @reportReasonProductIssue.
  ///
  /// In en, this message translates to:
  /// **'Product issue'**
  String get reportReasonProductIssue;

  /// No description provided for @reportReasonAppProblem.
  ///
  /// In en, this message translates to:
  /// **'App problem'**
  String get reportReasonAppProblem;

  /// No description provided for @reportReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportReasonOther;

  /// No description provided for @reportSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get reportSubjectLabel;

  /// No description provided for @reportSubjectHint.
  ///
  /// In en, this message translates to:
  /// **'In a few words'**
  String get reportSubjectHint;

  /// No description provided for @reportSubjectRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a subject.'**
  String get reportSubjectRequired;

  /// No description provided for @reportDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get reportDetailsLabel;

  /// No description provided for @reportDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Say what happened, when, and with which company or order.'**
  String get reportDetailsHint;

  /// No description provided for @reportDetailsRequired.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem.'**
  String get reportDetailsRequired;

  /// No description provided for @reportOrderLabel.
  ///
  /// In en, this message translates to:
  /// **'Order number'**
  String get reportOrderLabel;

  /// No description provided for @reportSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get reportSubmit;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Your report was sent. We will reply under My reports.'**
  String get reportSent;

  /// No description provided for @myReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'My reports'**
  String get myReportsTitle;

  /// No description provided for @myReportsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have not sent any report.'**
  String get myReportsEmpty;

  /// No description provided for @reportStatusNew.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get reportStatusNew;

  /// No description provided for @reportStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'Being handled'**
  String get reportStatusInProgress;

  /// No description provided for @reportStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get reportStatusClosed;

  /// No description provided for @reportReplyTitle.
  ///
  /// In en, this message translates to:
  /// **'Reply from the platform team'**
  String get reportReplyTitle;

  /// No description provided for @reportNoReplyYet.
  ///
  /// In en, this message translates to:
  /// **'No reply yet.'**
  String get reportNoReplyYet;

  /// No description provided for @notifReportInProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Your report is being handled'**
  String get notifReportInProgressTitle;

  /// No description provided for @notifReportInProgressBody.
  ///
  /// In en, this message translates to:
  /// **'We started working on \"{subject}\".'**
  String notifReportInProgressBody(String subject);

  /// No description provided for @notifReportClosedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your report was closed'**
  String get notifReportClosedTitle;

  /// No description provided for @notifReportClosedBody.
  ///
  /// In en, this message translates to:
  /// **'Your report \"{subject}\" was closed. Open My reports to read our reply.'**
  String notifReportClosedBody(String subject);

  /// No description provided for @notifOrderCancelledByAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Your order was cancelled'**
  String get notifOrderCancelledByAdminTitle;

  /// No description provided for @notifOrderCancelledByAdminBody.
  ///
  /// In en, this message translates to:
  /// **'The platform cancelled your order \"{product}\".'**
  String notifOrderCancelledByAdminBody(String product);

  /// No description provided for @notifOrderCancelledByAdminCompanyTitle.
  ///
  /// In en, this message translates to:
  /// **'An order was cancelled'**
  String get notifOrderCancelledByAdminCompanyTitle;

  /// No description provided for @notifOrderCancelledByAdminCompanyBody.
  ///
  /// In en, this message translates to:
  /// **'The platform cancelled the order for \"{product}\".'**
  String notifOrderCancelledByAdminCompanyBody(String product);

  /// No description provided for @notifOrderCancelledByCompanyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your order was cancelled'**
  String get notifOrderCancelledByCompanyTitle;

  /// No description provided for @notifOrderCancelledByCompanyBody.
  ///
  /// In en, this message translates to:
  /// **'The company cancelled your order \"{product}\". Open it to see why.'**
  String notifOrderCancelledByCompanyBody(String product);

  /// No description provided for @notifProductHiddenTitle.
  ///
  /// In en, this message translates to:
  /// **'A product was hidden'**
  String get notifProductHiddenTitle;

  /// No description provided for @notifProductHiddenBody.
  ///
  /// In en, this message translates to:
  /// **'\"{product}\" was hidden from customers. Open it to see why.'**
  String notifProductHiddenBody(String product);

  /// No description provided for @notifProductShownTitle.
  ///
  /// In en, this message translates to:
  /// **'A product is visible again'**
  String get notifProductShownTitle;

  /// No description provided for @notifProductShownBody.
  ///
  /// In en, this message translates to:
  /// **'\"{product}\" is visible to customers again.'**
  String notifProductShownBody(String product);

  /// No description provided for @notifOrderTechAssignedTitle.
  ///
  /// In en, this message translates to:
  /// **'A technician is on your order'**
  String get notifOrderTechAssignedTitle;

  /// No description provided for @notifOrderTechAssignedBody.
  ///
  /// In en, this message translates to:
  /// **'A technician was assigned to your order \"{product}\". You can message them from the order.'**
  String notifOrderTechAssignedBody(String product);

  /// No description provided for @notifCompanyActivatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your company is active'**
  String get notifCompanyActivatedTitle;

  /// No description provided for @notifCompanyActivatedBody.
  ///
  /// In en, this message translates to:
  /// **'The platform activated \"{product}\". Its products are now shown to customers.'**
  String notifCompanyActivatedBody(String product);

  /// No description provided for @notifCompanyDeactivatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your company was suspended'**
  String get notifCompanyDeactivatedTitle;

  /// No description provided for @notifCompanyDeactivatedBody.
  ///
  /// In en, this message translates to:
  /// **'The platform suspended \"{product}\", so its products are not shown now. Contact the platform to learn why.'**
  String notifCompanyDeactivatedBody(String product);

  /// No description provided for @notifCompanyRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your company was not accepted'**
  String get notifCompanyRejectedTitle;

  /// No description provided for @notifCompanyRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'The platform did not accept the registration of \"{product}\". Contact the platform to learn why.'**
  String notifCompanyRejectedBody(String product);

  /// No description provided for @notifReviewHiddenTitle.
  ///
  /// In en, this message translates to:
  /// **'A review was hidden'**
  String get notifReviewHiddenTitle;

  /// No description provided for @notifReviewHiddenBody.
  ///
  /// In en, this message translates to:
  /// **'The platform hid a review on \"{product}\" for breaking the terms.'**
  String notifReviewHiddenBody(String product);

  /// No description provided for @notifReviewShownTitle.
  ///
  /// In en, this message translates to:
  /// **'A review is shown again'**
  String get notifReviewShownTitle;

  /// No description provided for @notifReviewShownBody.
  ///
  /// In en, this message translates to:
  /// **'The platform shows a review on \"{product}\" again.'**
  String notifReviewShownBody(String product);

  /// No description provided for @notifServiceHiddenTitle.
  ///
  /// In en, this message translates to:
  /// **'A service was stopped'**
  String get notifServiceHiddenTitle;

  /// No description provided for @notifServiceHiddenBody.
  ///
  /// In en, this message translates to:
  /// **'The platform stopped the service \"{product}\"; customers do not see it now.'**
  String notifServiceHiddenBody(String product);

  /// No description provided for @notifServiceShownTitle.
  ///
  /// In en, this message translates to:
  /// **'A service is back'**
  String get notifServiceShownTitle;

  /// No description provided for @notifServiceShownBody.
  ///
  /// In en, this message translates to:
  /// **'The service \"{product}\" is available to customers again.'**
  String notifServiceShownBody(String product);

  /// No description provided for @notifProductOfferEndedTitle.
  ///
  /// In en, this message translates to:
  /// **'An offer was ended'**
  String get notifProductOfferEndedTitle;

  /// No description provided for @notifProductOfferEndedBody.
  ///
  /// In en, this message translates to:
  /// **'The platform ended the offer on \"{product}\"; it is back to its normal price.'**
  String notifProductOfferEndedBody(String product);

  /// No description provided for @notifServiceOfferEndedTitle.
  ///
  /// In en, this message translates to:
  /// **'A service offer was ended'**
  String get notifServiceOfferEndedTitle;

  /// No description provided for @notifServiceOfferEndedBody.
  ///
  /// In en, this message translates to:
  /// **'The platform ended the offer on the service \"{product}\"; it is back to its normal price.'**
  String notifServiceOfferEndedBody(String product);

  /// No description provided for @notifAccountConvertedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account is now a company account'**
  String get notifAccountConvertedTitle;

  /// No description provided for @notifAccountConvertedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{product}\" is ready. Sign in again to manage your company.'**
  String notifAccountConvertedBody(String product);

  /// No description provided for @settingsPushKindsTitle.
  ///
  /// In en, this message translates to:
  /// **'What to be notified about'**
  String get settingsPushKindsTitle;

  /// No description provided for @settingsPushKindsHint.
  ///
  /// In en, this message translates to:
  /// **'Turning one off stops only its phone notifications. You still see everything inside the app.'**
  String get settingsPushKindsHint;

  /// No description provided for @pushKindOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get pushKindOrders;

  /// No description provided for @pushKindOrdersHint.
  ///
  /// In en, this message translates to:
  /// **'New orders, payments, delivery and ratings'**
  String get pushKindOrdersHint;

  /// No description provided for @pushKindChat.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get pushKindChat;

  /// No description provided for @pushKindChatHint.
  ///
  /// In en, this message translates to:
  /// **'New chat messages'**
  String get pushKindChatHint;

  /// No description provided for @pushKindServiceRequests.
  ///
  /// In en, this message translates to:
  /// **'Service requests'**
  String get pushKindServiceRequests;

  /// No description provided for @pushKindServiceRequestsHint.
  ///
  /// In en, this message translates to:
  /// **'New requests and their progress'**
  String get pushKindServiceRequestsHint;

  /// No description provided for @pushKindReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get pushKindReports;

  /// No description provided for @pushKindReportsHint.
  ///
  /// In en, this message translates to:
  /// **'Replies to the reports you sent'**
  String get pushKindReportsHint;

  /// No description provided for @pushKindPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform messages'**
  String get pushKindPlatform;

  /// No description provided for @pushKindPlatformHint.
  ///
  /// In en, this message translates to:
  /// **'Products the platform hid or showed again'**
  String get pushKindPlatformHint;

  /// No description provided for @pushKindCity.
  ///
  /// In en, this message translates to:
  /// **'New companies in my city'**
  String get pushKindCity;

  /// No description provided for @pushKindCityHint.
  ///
  /// In en, this message translates to:
  /// **'When a company starts serving your city'**
  String get pushKindCityHint;

  /// No description provided for @reportLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You can send 5 reports in 24 hours. Please try again later.'**
  String get reportLimitReached;

  /// No description provided for @cityPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your city'**
  String get cityPickerTitle;

  /// No description provided for @cityPickerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Companies that serve your city come first, so your orders can be delivered.'**
  String get cityPickerSubtitle;

  /// No description provided for @cityChangeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Change city'**
  String get cityChangeTooltip;

  /// No description provided for @citySaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your city. Please try again.'**
  String get citySaveFailed;

  /// No description provided for @cityServiceAreaTitle.
  ///
  /// In en, this message translates to:
  /// **'Cities you serve'**
  String get cityServiceAreaTitle;

  /// No description provided for @cityServiceAreaHint.
  ///
  /// In en, this message translates to:
  /// **'Customers see your company, products and services only in the cities you pick. Leave empty to appear in every city.'**
  String get cityServiceAreaHint;

  /// No description provided for @cityServiceAreaAll.
  ///
  /// In en, this message translates to:
  /// **'All cities'**
  String get cityServiceAreaAll;

  /// No description provided for @cityServiceAreaChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose cities'**
  String get cityServiceAreaChoose;

  /// No description provided for @cityServiceAreaCount.
  ///
  /// In en, this message translates to:
  /// **'{count} cities'**
  String cityServiceAreaCount(int count);

  /// No description provided for @cityNotServed.
  ///
  /// In en, this message translates to:
  /// **'This company does not serve your city.'**
  String get cityNotServed;

  /// No description provided for @citySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search cities'**
  String get citySearchHint;

  /// No description provided for @cityDeliveryPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery city'**
  String get cityDeliveryPickerTitle;

  /// No description provided for @cityDeliveryPickerHint.
  ///
  /// In en, this message translates to:
  /// **'You can choose the cities this company serves. This does not change your own city.'**
  String get cityDeliveryPickerHint;

  /// No description provided for @cityCompanyDoesNotServe.
  ///
  /// In en, this message translates to:
  /// **'This company does not serve it'**
  String get cityCompanyDoesNotServe;

  /// No description provided for @cityDeliveryLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery city'**
  String get cityDeliveryLabel;

  /// No description provided for @cityDeliveryChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get cityDeliveryChange;

  /// No description provided for @cityDeliveryChangeButton.
  ///
  /// In en, this message translates to:
  /// **'Change delivery city'**
  String get cityDeliveryChangeButton;

  /// No description provided for @cityDeliveryForOther.
  ///
  /// In en, this message translates to:
  /// **'Ordering for someone else? Choose their city. Your own city stays the same.'**
  String get cityDeliveryForOther;

  /// No description provided for @cityDeliveryServed.
  ///
  /// In en, this message translates to:
  /// **'{company} serves this city'**
  String cityDeliveryServed(String company);

  /// No description provided for @cityServesCity.
  ///
  /// In en, this message translates to:
  /// **'Serves {city}'**
  String cityServesCity(String city);

  /// No description provided for @cityServesList.
  ///
  /// In en, this message translates to:
  /// **'Serves: {cities}'**
  String cityServesList(String cities);

  /// No description provided for @cityOtherCompaniesTitle.
  ///
  /// In en, this message translates to:
  /// **'Other companies'**
  String get cityOtherCompaniesTitle;

  /// No description provided for @cityOtherCompaniesHint.
  ///
  /// In en, this message translates to:
  /// **'They do not serve {city}, but you can order from them for delivery to another city.'**
  String cityOtherCompaniesHint(String city);

  /// No description provided for @cityNotServedOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Serves {cities} only'**
  String cityNotServedOnlyTitle(String cities);

  /// No description provided for @cityNotServedOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'Your delivery city is {city}. To order, change the delivery city to one this company serves.'**
  String cityNotServedOnlyBody(String city);

  /// No description provided for @cityDeliveringTo.
  ///
  /// In en, this message translates to:
  /// **'Delivery to {city}'**
  String cityDeliveringTo(String city);

  /// No description provided for @cityDeliveryChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a city'**
  String get cityDeliveryChoose;

  /// No description provided for @cityDeliveryNeedsCity.
  ///
  /// In en, this message translates to:
  /// **'Choose a delivery city this company serves.'**
  String get cityDeliveryNeedsCity;

  /// No description provided for @orderDeliveryCity.
  ///
  /// In en, this message translates to:
  /// **'Delivery city'**
  String get orderDeliveryCity;

  /// No description provided for @cityCompaniesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} companies'**
  String cityCompaniesCount(int count);

  /// No description provided for @cityNoResults.
  ///
  /// In en, this message translates to:
  /// **'No city matches your search.'**
  String get cityNoResults;

  /// No description provided for @cityCompanyNoCitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the cities you serve'**
  String get cityCompanyNoCitiesTitle;

  /// No description provided for @cityCompanyNoCitiesBody.
  ///
  /// In en, this message translates to:
  /// **'Your company has no service cities yet, so every customer in every city sees it and can order. Choose the cities you deliver to.'**
  String get cityCompanyNoCitiesBody;

  /// No description provided for @categoryChipAll.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String categoryChipAll(int count);

  /// No description provided for @categoryItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String categoryItemCount(int count);

  /// No description provided for @categoryKindAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryKindAll;

  /// No description provided for @categoryKindProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get categoryKindProducts;

  /// No description provided for @categoryKindServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get categoryKindServices;

  /// No description provided for @categoryFilterInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get categoryFilterInStock;

  /// No description provided for @categoryFilterBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get categoryFilterBrand;

  /// No description provided for @categoryFilterPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get categoryFilterPrice;

  /// No description provided for @categoryFilterCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get categoryFilterCompany;

  /// No description provided for @categoryFilterAnyBrand.
  ///
  /// In en, this message translates to:
  /// **'All brands'**
  String get categoryFilterAnyBrand;

  /// No description provided for @categoryFilterAnyCompany.
  ///
  /// In en, this message translates to:
  /// **'All companies'**
  String get categoryFilterAnyCompany;

  /// No description provided for @categoryFilterPriceFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get categoryFilterPriceFrom;

  /// No description provided for @categoryFilterPriceTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get categoryFilterPriceTo;

  /// No description provided for @categoryFilterApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get categoryFilterApply;

  /// No description provided for @categoryFilterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get categoryFilterClear;

  /// No description provided for @categorySectionProducts.
  ///
  /// In en, this message translates to:
  /// **'Products ({count})'**
  String categorySectionProducts(int count);

  /// No description provided for @categorySectionServices.
  ///
  /// In en, this message translates to:
  /// **'Services ({count})'**
  String categorySectionServices(int count);

  /// No description provided for @categoryScreenEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing is listed here yet.'**
  String get categoryScreenEmpty;

  /// No description provided for @categoryNoMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches these filters.'**
  String get categoryNoMatches;

  /// No description provided for @categoryClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get categoryClearFilters;

  /// No description provided for @formBrandLabel.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get formBrandLabel;

  /// No description provided for @formBrandHint.
  ///
  /// In en, this message translates to:
  /// **'For example HP, Cisco, Samsung'**
  String get formBrandHint;

  /// No description provided for @formCategoryRequired.
  ///
  /// In en, this message translates to:
  /// **'A category is required'**
  String get formCategoryRequired;

  /// No description provided for @productBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get productBrand;

  /// No description provided for @tjAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get tjAvailable;

  /// No description provided for @tjBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get tjBusy;

  /// No description provided for @tjOpenJobsCount.
  ///
  /// In en, this message translates to:
  /// **'You have {count} open jobs'**
  String tjOpenJobsCount(int count);

  /// No description provided for @tjNoOpenJobs.
  ///
  /// In en, this message translates to:
  /// **'No open jobs right now'**
  String get tjNoOpenJobs;

  /// No description provided for @tjNextJob.
  ///
  /// In en, this message translates to:
  /// **'Next job'**
  String get tjNextJob;

  /// No description provided for @tjNavigate.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get tjNavigate;

  /// No description provided for @tjCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get tjCall;

  /// No description provided for @tjStatOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get tjStatOpen;

  /// No description provided for @tjMonthFees.
  ///
  /// In en, this message translates to:
  /// **'Installation fees this month'**
  String get tjMonthFees;

  /// No description provided for @tjMonthFeesHint.
  ///
  /// In en, this message translates to:
  /// **'From completed jobs'**
  String get tjMonthFeesHint;

  /// No description provided for @tjDistanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String tjDistanceKm(String km);

  /// No description provided for @tjSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by customer or product'**
  String get tjSearchHint;

  /// No description provided for @tjSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get tjSortNewest;

  /// No description provided for @tjSortNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get tjSortNearest;

  /// No description provided for @tjFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String tjFilterAll(int count);

  /// No description provided for @tjFilterOpen.
  ///
  /// In en, this message translates to:
  /// **'Open {count}'**
  String tjFilterOpen(int count);

  /// No description provided for @tjFilterDone.
  ///
  /// In en, this message translates to:
  /// **'Done {count}'**
  String tjFilterDone(int count);

  /// No description provided for @tjFilterCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled {count}'**
  String tjFilterCancelled(int count);

  /// No description provided for @tjSectionOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get tjSectionOpen;

  /// No description provided for @tjSectionDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tjSectionDone;

  /// No description provided for @tjSectionCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get tjSectionCancelled;

  /// No description provided for @tjNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No jobs match your search.'**
  String get tjNoMatches;

  /// No description provided for @tjAwaitingPaymentTag.
  ///
  /// In en, this message translates to:
  /// **'Waiting for payment confirmation'**
  String get tjAwaitingPaymentTag;

  /// No description provided for @tjCancelledTag.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by the company'**
  String get tjCancelledTag;

  /// No description provided for @tjProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Job progress'**
  String get tjProgressTitle;

  /// No description provided for @tjStepPaid.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed'**
  String get tjStepPaid;

  /// No description provided for @tjStepPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get tjStepPreparing;

  /// No description provided for @tjStepOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get tjStepOnTheWay;

  /// No description provided for @tjStepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tjStepDone;

  /// No description provided for @tjCopyAddress.
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get tjCopyAddress;

  /// No description provided for @tjAddressCopied.
  ///
  /// In en, this message translates to:
  /// **'Address copied'**
  String get tjAddressCopied;

  /// No description provided for @tjNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'My notes'**
  String get tjNotesTitle;

  /// No description provided for @tjNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Write a note about the job'**
  String get tjNotesHint;

  /// No description provided for @tjNotesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get tjNotesAdd;

  /// No description provided for @tjNotesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notes yet.'**
  String get tjNotesEmpty;

  /// No description provided for @tjNotesVisibility.
  ///
  /// In en, this message translates to:
  /// **'Only your company sees these, not the customer.'**
  String get tjNotesVisibility;

  /// No description provided for @tjNoteDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get tjNoteDelete;

  /// No description provided for @tjTechnicianNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Technician notes'**
  String get tjTechnicianNotesTitle;

  /// No description provided for @tjNoteCompletion.
  ///
  /// In en, this message translates to:
  /// **'On completion'**
  String get tjNoteCompletion;

  /// No description provided for @tjChatWithCompany.
  ///
  /// In en, this message translates to:
  /// **'Chat with the company'**
  String get tjChatWithCompany;

  /// No description provided for @tjChatWithTechnician.
  ///
  /// In en, this message translates to:
  /// **'Chat with the technician'**
  String get tjChatWithTechnician;

  /// No description provided for @tjChatEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Write the first one.'**
  String get tjChatEmpty;

  /// No description provided for @tjChatHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get tjChatHint;

  /// No description provided for @tjChatPrivate.
  ///
  /// In en, this message translates to:
  /// **'This conversation is between the technician and the company only.'**
  String get tjChatPrivate;

  /// No description provided for @tjChatCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get tjChatCompany;

  /// No description provided for @tjChatYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get tjChatYou;

  /// No description provided for @tcTechnician.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get tcTechnician;

  /// No description provided for @tcTechnicianName.
  ///
  /// In en, this message translates to:
  /// **'Technician: {name}'**
  String tcTechnicianName(String name);

  /// No description provided for @tcChatWithTechnician.
  ///
  /// In en, this message translates to:
  /// **'Message the technician'**
  String get tcChatWithTechnician;

  /// No description provided for @tcChatWithCustomer.
  ///
  /// In en, this message translates to:
  /// **'Chat with the customer'**
  String get tcChatWithCustomer;

  /// No description provided for @tcChatCustomerTechnician.
  ///
  /// In en, this message translates to:
  /// **'Customer and technician chat'**
  String get tcChatCustomerTechnician;

  /// No description provided for @tcChatNotice.
  ///
  /// In en, this message translates to:
  /// **'The company can read this conversation. Phone numbers are not shown here.'**
  String get tcChatNotice;

  /// No description provided for @tcChatReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Between the customer and your technician. You can read it only.'**
  String get tcChatReadOnly;

  /// No description provided for @tcChatClosed.
  ///
  /// In en, this message translates to:
  /// **'This conversation closed when the order was completed or cancelled.'**
  String get tcChatClosed;

  /// No description provided for @tcChatEmptyCompany.
  ///
  /// In en, this message translates to:
  /// **'The customer and the technician have not written yet.'**
  String get tcChatEmptyCompany;

  /// No description provided for @tjNoTechnicianAssigned.
  ///
  /// In en, this message translates to:
  /// **'No technician is assigned to this order yet.'**
  String get tjNoTechnicianAssigned;

  /// No description provided for @tjFinishTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish job {id}'**
  String tjFinishTitle(String id);

  /// No description provided for @tjCheckInstalled.
  ///
  /// In en, this message translates to:
  /// **'I installed the product and checked it works'**
  String get tjCheckInstalled;

  /// No description provided for @tjCheckExplained.
  ///
  /// In en, this message translates to:
  /// **'I showed the customer how to use it'**
  String get tjCheckExplained;

  /// No description provided for @tjCheckHandedOver.
  ///
  /// In en, this message translates to:
  /// **'I handed over the invoice or warranty'**
  String get tjCheckHandedOver;

  /// No description provided for @tjFinishNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Note for the company (optional)'**
  String get tjFinishNoteHint;

  /// No description provided for @tjFinishConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm completion'**
  String get tjFinishConfirm;

  /// No description provided for @tjFinishChecklistRequired.
  ///
  /// In en, this message translates to:
  /// **'Tick all three steps before confirming.'**
  String get tjFinishChecklistRequired;

  /// No description provided for @tjNotifToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tjNotifToday;

  /// No description provided for @tjNotifEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get tjNotifEarlier;

  /// No description provided for @tjMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get tjMarkAllRead;

  /// No description provided for @tjCompletedJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs done'**
  String get tjCompletedJobs;

  /// No description provided for @tjAvailabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'I am available for jobs'**
  String get tjAvailabilityTitle;

  /// No description provided for @tjAvailabilityHint.
  ///
  /// In en, this message translates to:
  /// **'When off, your company sees you as unavailable when assigning jobs.'**
  String get tjAvailabilityHint;

  /// No description provided for @tjAvailabilityFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not change your status. Try again.'**
  String get tjAvailabilityFailed;

  /// No description provided for @tjJobNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Job notifications'**
  String get tjJobNotificationsTitle;

  /// No description provided for @tjUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get tjUnavailable;

  /// No description provided for @notifJobReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Job ready to start'**
  String get notifJobReadyTitle;

  /// No description provided for @notifJobReadyBody.
  ///
  /// In en, this message translates to:
  /// **'The payment for \"{product}\" was confirmed. You can start the job.'**
  String notifJobReadyBody(String product);

  /// No description provided for @notifJobCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Job cancelled'**
  String get notifJobCancelledTitle;

  /// No description provided for @notifJobCancelledBody.
  ///
  /// In en, this message translates to:
  /// **'The company cancelled the job for \"{product}\".'**
  String notifJobCancelledBody(String product);

  /// No description provided for @notifJobCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Installation completed'**
  String get notifJobCompletedTitle;

  /// No description provided for @notifJobCompletedBody.
  ///
  /// In en, this message translates to:
  /// **'The technician finished the job for \"{product}\".'**
  String notifJobCompletedBody(String product);

  /// No description provided for @searchDidYouMean.
  ///
  /// In en, this message translates to:
  /// **'Did you mean “{term}”?'**
  String searchDidYouMean(String term);

  /// No description provided for @searchSortRelevance.
  ///
  /// In en, this message translates to:
  /// **'Best match'**
  String get searchSortRelevance;

  /// No description provided for @searchSortPriceLow.
  ///
  /// In en, this message translates to:
  /// **'Price: low to high'**
  String get searchSortPriceLow;

  /// No description provided for @searchSortPriceHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: high to low'**
  String get searchSortPriceHigh;

  /// No description provided for @searchInStockOnly.
  ///
  /// In en, this message translates to:
  /// **'In stock only'**
  String get searchInStockOnly;

  /// No description provided for @searchTypeCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get searchTypeCategory;

  /// No description provided for @tjSearchResults.
  ///
  /// In en, this message translates to:
  /// **'{count} results'**
  String tjSearchResults(int count);

  /// No description provided for @favoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favoritesTitle;

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on any product or service to save it here.'**
  String get favoritesEmptyMessage;

  /// No description provided for @favoritesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The products and services you saved'**
  String get favoritesSubtitle;

  /// No description provided for @favoriteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get favoriteAdd;

  /// No description provided for @favoriteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get favoriteRemove;

  /// No description provided for @favoriteUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available right now'**
  String get favoriteUnavailable;

  /// No description provided for @favoriteSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the change. Please try again.'**
  String get favoriteSaveFailed;

  /// No description provided for @favoritesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your favorites.'**
  String get favoritesLoadFailed;

  /// No description provided for @usdRateTitle.
  ///
  /// In en, this message translates to:
  /// **'Dollar rate'**
  String get usdRateTitle;

  /// No description provided for @usdRateValue.
  ///
  /// In en, this message translates to:
  /// **'\$1 = {rate} SDG'**
  String usdRateValue(String rate);

  /// No description provided for @usdRateNotSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your dollar rate'**
  String get usdRateNotSetTitle;

  /// No description provided for @usdRateNotSetBody.
  ///
  /// In en, this message translates to:
  /// **'Price your products in dollars. Whenever you change the rate here, all their SDG prices update.'**
  String get usdRateNotSetBody;

  /// No description provided for @usdRateSet.
  ///
  /// In en, this message translates to:
  /// **'Set the rate'**
  String get usdRateSet;

  /// No description provided for @usdRateSame.
  ///
  /// In en, this message translates to:
  /// **'Same rate'**
  String get usdRateSame;

  /// No description provided for @usdRateEdit.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get usdRateEdit;

  /// No description provided for @usdRateUpdatedToday.
  ///
  /// In en, this message translates to:
  /// **'Updated today at {time}'**
  String usdRateUpdatedToday(String time);

  /// No description provided for @usdRateUpdatedYesterday.
  ///
  /// In en, this message translates to:
  /// **'Last updated yesterday at {time}'**
  String usdRateUpdatedYesterday(String time);

  /// No description provided for @usdRateUpdatedDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'Last updated {days, plural, =1{1 day} other{{days} days}} ago'**
  String usdRateUpdatedDaysAgo(int days);

  /// No description provided for @usdRateDue.
  ///
  /// In en, this message translates to:
  /// **'Time to update the dollar rate'**
  String get usdRateDue;

  /// No description provided for @usdRateStale.
  ///
  /// In en, this message translates to:
  /// **'The dollar rate is old: your dollar prices may be wrong'**
  String get usdRateStale;

  /// No description provided for @usdRateProducts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No products in dollars yet} =1{1 product in dollars} other{{count} products in dollars}}'**
  String usdRateProducts(int count);

  /// No description provided for @usdRateConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Dollar rate confirmed.'**
  String get usdRateConfirmed;

  /// No description provided for @usdRateSaved.
  ///
  /// In en, this message translates to:
  /// **'Dollar rate saved.'**
  String get usdRateSaved;

  /// No description provided for @usdRateSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the dollar rate. Please try again.'**
  String get usdRateSaveFailed;

  /// No description provided for @usdRateFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'How many SDG is one dollar?'**
  String get usdRateFieldLabel;

  /// No description provided for @usdRateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a rate between 1 and 1,000,000.'**
  String get usdRateInvalid;

  /// No description provided for @usdRatePreview.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product price will change.} other{{count} product prices will change.}} For example {name}: {from} → {to}'**
  String usdRatePreview(int count, String name, String from, String to);

  /// No description provided for @usdRateNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products in dollars yet: choose “In dollars” on a product.'**
  String get usdRateNoProducts;

  /// No description provided for @usdRateBigChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Is this rate right?'**
  String get usdRateBigChangeTitle;

  /// No description provided for @usdRateBigChangeBody.
  ///
  /// In en, this message translates to:
  /// **'The new rate {to} is {percent}% away from {from}.'**
  String usdRateBigChangeBody(String to, String from, int percent);

  /// No description provided for @usdRateBigChangeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, save it'**
  String get usdRateBigChangeConfirm;

  /// No description provided for @usdRateSave.
  ///
  /// In en, this message translates to:
  /// **'Save the rate'**
  String get usdRateSave;

  /// No description provided for @usdRateReminder.
  ///
  /// In en, this message translates to:
  /// **'Remind me to update the dollar rate'**
  String get usdRateReminder;

  /// No description provided for @usdRateReminderHint.
  ///
  /// In en, this message translates to:
  /// **'A phone notification every 24 hours while the rate is not updated'**
  String get usdRateReminderHint;

  /// No description provided for @pushKindUsdRate.
  ///
  /// In en, this message translates to:
  /// **'Dollar rate reminder'**
  String get pushKindUsdRate;

  /// No description provided for @pushKindUsdRateHint.
  ///
  /// In en, this message translates to:
  /// **'Every 24 hours while your dollar rate is not updated'**
  String get pushKindUsdRateHint;

  /// No description provided for @formPriceCurrency.
  ///
  /// In en, this message translates to:
  /// **'Price in'**
  String get formPriceCurrency;

  /// No description provided for @formPriceInSdg.
  ///
  /// In en, this message translates to:
  /// **'SDG'**
  String get formPriceInSdg;

  /// No description provided for @formPriceInUsd.
  ///
  /// In en, this message translates to:
  /// **'Dollars'**
  String get formPriceInUsd;

  /// No description provided for @formPriceUsd.
  ///
  /// In en, this message translates to:
  /// **'Price (\$)'**
  String get formPriceUsd;

  /// No description provided for @formPriceUsdRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the price in dollars.'**
  String get formPriceUsdRequired;

  /// No description provided for @formInstallationPriceUsd.
  ///
  /// In en, this message translates to:
  /// **'Installation price (\$)'**
  String get formInstallationPriceUsd;

  /// No description provided for @formUsdEquals.
  ///
  /// In en, this message translates to:
  /// **'= {price} SDG at \$1 = {rate}'**
  String formUsdEquals(String price, String rate);

  /// No description provided for @formUsdNeedsRate.
  ///
  /// In en, this message translates to:
  /// **'Set your dollar rate first.'**
  String get formUsdNeedsRate;

  /// No description provided for @offerModePriceUsd.
  ///
  /// In en, this message translates to:
  /// **'New price (\$)'**
  String get offerModePriceUsd;

  /// No description provided for @usdPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'{usd} \$ at \$1 = {rate} SDG'**
  String usdPriceLabel(String usd, String rate);

  /// No description provided for @navMyAccount.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get navMyAccount;

  /// No description provided for @profileMyCity.
  ///
  /// In en, this message translates to:
  /// **'My city'**
  String get profileMyCity;

  /// No description provided for @profileCityNotSet.
  ///
  /// In en, this message translates to:
  /// **'No city chosen yet'**
  String get profileCityNotSet;

  /// No description provided for @siteHeroTitleLine1.
  ///
  /// In en, this message translates to:
  /// **'All your tech'**
  String get siteHeroTitleLine1;

  /// No description provided for @siteHeroTitleLine2.
  ///
  /// In en, this message translates to:
  /// **'in one place'**
  String get siteHeroTitleLine2;

  /// No description provided for @siteHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Products, companies and services in your city. Order directly and talk to the company.'**
  String get siteHeroBody;

  /// No description provided for @siteQuickRouter.
  ///
  /// In en, this message translates to:
  /// **'Router'**
  String get siteQuickRouter;

  /// No description provided for @siteQuickCameras.
  ///
  /// In en, this message translates to:
  /// **'Cameras'**
  String get siteQuickCameras;

  /// No description provided for @siteQuickServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get siteQuickServer;

  /// No description provided for @siteStatCompanies.
  ///
  /// In en, this message translates to:
  /// **'Companies'**
  String get siteStatCompanies;

  /// No description provided for @siteStatItems.
  ///
  /// In en, this message translates to:
  /// **'Products & services'**
  String get siteStatItems;

  /// No description provided for @siteStatCities.
  ///
  /// In en, this message translates to:
  /// **'Cities'**
  String get siteStatCities;

  /// No description provided for @siteStatReviews.
  ///
  /// In en, this message translates to:
  /// **'Customer reviews'**
  String get siteStatReviews;

  /// No description provided for @siteMainCategories.
  ///
  /// In en, this message translates to:
  /// **'Main categories'**
  String get siteMainCategories;

  /// No description provided for @siteViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all →'**
  String get siteViewAll;

  /// No description provided for @sitePromoKicker.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get sitePromoKicker;

  /// No description provided for @sitePromoTitle.
  ///
  /// In en, this message translates to:
  /// **'Request a technician for your needs'**
  String get sitePromoTitle;

  /// No description provided for @siteFeaturedOffers.
  ///
  /// In en, this message translates to:
  /// **'Featured offers'**
  String get siteFeaturedOffers;

  /// No description provided for @siteNewestProducts.
  ///
  /// In en, this message translates to:
  /// **'Newest products'**
  String get siteNewestProducts;

  /// No description provided for @siteNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get siteNoProducts;

  /// No description provided for @siteFeaturedServices.
  ///
  /// In en, this message translates to:
  /// **'Featured services'**
  String get siteFeaturedServices;

  /// No description provided for @siteTopCompanies.
  ///
  /// In en, this message translates to:
  /// **'Top companies'**
  String get siteTopCompanies;

  /// No description provided for @siteNoCompanies.
  ///
  /// In en, this message translates to:
  /// **'No companies yet'**
  String get siteNoCompanies;

  /// No description provided for @siteNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get siteNew;

  /// No description provided for @siteDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get siteDelivery;

  /// No description provided for @siteInstallation.
  ///
  /// In en, this message translates to:
  /// **'Installation'**
  String get siteInstallation;

  /// No description provided for @siteCurrencySdg.
  ///
  /// In en, this message translates to:
  /// **'SDG'**
  String get siteCurrencySdg;

  /// No description provided for @siteItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String siteItemsCount(int count);

  /// No description provided for @siteReviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{count} reviews}}'**
  String siteReviewsCount(int count);

  /// No description provided for @siteAndOtherCompanies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{ and 1 other company} other{ and {count} other companies}}'**
  String siteAndOtherCompanies(int count);

  /// No description provided for @siteStartsFrom.
  ///
  /// In en, this message translates to:
  /// **'Starts from'**
  String get siteStartsFrom;

  /// No description provided for @siteDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount {percent}%'**
  String siteDiscount(int percent);

  /// No description provided for @sitePriceOnRequest.
  ///
  /// In en, this message translates to:
  /// **'Contact for the price'**
  String get sitePriceOnRequest;

  /// No description provided for @siteShopNow.
  ///
  /// In en, this message translates to:
  /// **'Shop now'**
  String get siteShopNow;

  /// No description provided for @siteRequestService.
  ///
  /// In en, this message translates to:
  /// **'Request service'**
  String get siteRequestService;

  /// No description provided for @siteEndsIn.
  ///
  /// In en, this message translates to:
  /// **'Ends in'**
  String get siteEndsIn;

  /// No description provided for @siteDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String siteDaysLeft(int count);

  /// No description provided for @siteFooterName.
  ///
  /// In en, this message translates to:
  /// **'Sudan ICT Marketplace'**
  String get siteFooterName;

  /// No description provided for @siteFooterAbout.
  ///
  /// In en, this message translates to:
  /// **'Your trusted partner in the world of technology and telecoms'**
  String get siteFooterAbout;

  /// No description provided for @siteFooterStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get siteFooterStore;

  /// No description provided for @siteFooterSupport.
  ///
  /// In en, this message translates to:
  /// **'Support and companies'**
  String get siteFooterSupport;

  /// No description provided for @siteFooterTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms and conditions'**
  String get siteFooterTerms;

  /// No description provided for @siteFooterCompanyPortal.
  ///
  /// In en, this message translates to:
  /// **'Company portal'**
  String get siteFooterCompanyPortal;

  /// No description provided for @siteRequestTechnician.
  ///
  /// In en, this message translates to:
  /// **'Request a technician'**
  String get siteRequestTechnician;

  /// No description provided for @siteSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get siteSortNewest;

  /// No description provided for @siteSortPriceLow.
  ///
  /// In en, this message translates to:
  /// **'Price: low to high'**
  String get siteSortPriceLow;

  /// No description provided for @siteSortPriceHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: high to low'**
  String get siteSortPriceHigh;

  /// No description provided for @siteSortTopRated.
  ///
  /// In en, this message translates to:
  /// **'Highest rated'**
  String get siteSortTopRated;

  /// No description provided for @siteSortMostReviewed.
  ///
  /// In en, this message translates to:
  /// **'Most reviewed'**
  String get siteSortMostReviewed;

  /// No description provided for @siteSortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get siteSortName;

  /// No description provided for @siteAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get siteAllCategories;

  /// No description provided for @siteWholeCategory.
  ///
  /// In en, this message translates to:
  /// **'Whole category'**
  String get siteWholeCategory;

  /// No description provided for @siteWholeCategoryCount.
  ///
  /// In en, this message translates to:
  /// **'Whole category ({count})'**
  String siteWholeCategoryCount(int count);

  /// No description provided for @siteCategoryWithCount.
  ///
  /// In en, this message translates to:
  /// **'{name} ({count})'**
  String siteCategoryWithCount(String name, int count);

  /// No description provided for @siteFilterOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get siteFilterOffers;

  /// No description provided for @siteFilterInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get siteFilterInStock;

  /// No description provided for @siteFilterBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get siteFilterBrand;

  /// No description provided for @siteFilterCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get siteFilterCompany;

  /// No description provided for @siteSort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get siteSort;

  /// No description provided for @siteSortColon.
  ///
  /// In en, this message translates to:
  /// **'Sort:'**
  String get siteSortColon;

  /// No description provided for @siteClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get siteClearAll;

  /// No description provided for @siteClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get siteClearFilters;

  /// No description provided for @siteShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get siteShowMore;

  /// No description provided for @siteServicesHeading.
  ///
  /// In en, this message translates to:
  /// **'Services ({count})'**
  String siteServicesHeading(int count);

  /// No description provided for @siteNothingMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches these filters.'**
  String get siteNothingMatches;

  /// No description provided for @siteNoResultsHere.
  ///
  /// In en, this message translates to:
  /// **'No results for “{query}” here.'**
  String siteNoResultsHere(String query);

  /// No description provided for @siteSearchInCategory.
  ///
  /// In en, this message translates to:
  /// **'Search in {name}'**
  String siteSearchInCategory(String name);

  /// No description provided for @siteSearchProductsServices.
  ///
  /// In en, this message translates to:
  /// **'Search products and services'**
  String get siteSearchProductsServices;

  /// No description provided for @siteNoProductsInCategory.
  ///
  /// In en, this message translates to:
  /// **'There are no products in this category yet. Check back soon.'**
  String get siteNoProductsInCategory;

  /// No description provided for @siteNoServicesInCategory.
  ///
  /// In en, this message translates to:
  /// **'There are no services in this category yet. Check back soon.'**
  String get siteNoServicesInCategory;

  /// No description provided for @siteNothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing is listed here yet.'**
  String get siteNothingYet;

  /// No description provided for @siteCategoryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Category unavailable'**
  String get siteCategoryUnavailable;

  /// No description provided for @siteCategoryUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'This category is no longer available. Choose another one.'**
  String get siteCategoryUnavailableBody;

  /// No description provided for @siteProductsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product} other{{count} products}}'**
  String siteProductsCount(int count);

  /// No description provided for @siteServicesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 service} other{{count} services}}'**
  String siteServicesCount(int count);

  /// No description provided for @siteCompaniesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 company} other{{count} companies}}'**
  String siteCompaniesCount(int count);

  /// No description provided for @siteGridView.
  ///
  /// In en, this message translates to:
  /// **'Grid view'**
  String get siteGridView;

  /// No description provided for @siteListView.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get siteListView;

  /// No description provided for @siteRemoveTag.
  ///
  /// In en, this message translates to:
  /// **'Remove {label}'**
  String siteRemoveTag(String label);

  /// No description provided for @siteAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get siteAll;

  /// No description provided for @siteSearchCompany.
  ///
  /// In en, this message translates to:
  /// **'Search for a company'**
  String get siteSearchCompany;

  /// No description provided for @siteNoCompaniesHere.
  ///
  /// In en, this message translates to:
  /// **'No companies here yet.'**
  String get siteNoCompaniesHere;

  /// No description provided for @siteBrowseAll.
  ///
  /// In en, this message translates to:
  /// **'Browse products & services'**
  String get siteBrowseAll;

  /// No description provided for @siteFooterTechPortal.
  ///
  /// In en, this message translates to:
  /// **'Technician portal'**
  String get siteFooterTechPortal;

  /// No description provided for @siteCompareAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to comparison'**
  String get siteCompareAdd;

  /// No description provided for @siteCompareRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from comparison'**
  String get siteCompareRemove;

  /// No description provided for @siteCompareFull.
  ///
  /// In en, this message translates to:
  /// **'You can compare up to {count} products at a time. Remove one first.'**
  String siteCompareFull(int count);

  /// No description provided for @siteCompareTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare products'**
  String get siteCompareTitle;

  /// No description provided for @siteComparePickAnother.
  ///
  /// In en, this message translates to:
  /// **'Pick another product'**
  String get siteComparePickAnother;

  /// No description provided for @siteCompareNow.
  ///
  /// In en, this message translates to:
  /// **'Compare now'**
  String get siteCompareNow;

  /// No description provided for @siteCompareClear.
  ///
  /// In en, this message translates to:
  /// **'Clear comparison'**
  String get siteCompareClear;

  /// No description provided for @siteCompareEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Comparison'**
  String get siteCompareEmptyTitle;

  /// No description provided for @siteCompareEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Pick at least two products with the compare button, then come back here.'**
  String get siteCompareEmptyMessage;

  /// No description provided for @siteCompareNote.
  ///
  /// In en, this message translates to:
  /// **'Green is the lowest price. Prices and stock are as they are in the shop now.'**
  String get siteCompareNote;

  /// No description provided for @siteComparePrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get siteComparePrice;

  /// No description provided for @siteCompareCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get siteCompareCompany;

  /// No description provided for @siteCompareBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get siteCompareBrand;

  /// No description provided for @siteCompareCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get siteCompareCategory;

  /// No description provided for @siteCompareRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get siteCompareRating;

  /// No description provided for @siteCompareStock.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get siteCompareStock;

  /// No description provided for @siteCompareDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get siteCompareDelivery;

  /// No description provided for @siteCompareInstall.
  ///
  /// In en, this message translates to:
  /// **'Installation'**
  String get siteCompareInstall;

  /// No description provided for @siteYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get siteYes;

  /// No description provided for @siteNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get siteNo;

  /// No description provided for @siteOutOfStockShort.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get siteOutOfStockShort;

  /// No description provided for @siteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get siteRemove;

  /// No description provided for @siteShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get siteShare;

  /// No description provided for @siteLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get siteLinkCopied;

  /// No description provided for @siteInstallNote.
  ///
  /// In en, this message translates to:
  /// **'Installation price: {price}. Installation is chosen during checkout.'**
  String siteInstallNote(String price);

  /// No description provided for @siteSimilarProducts.
  ///
  /// In en, this message translates to:
  /// **'Similar products'**
  String get siteSimilarProducts;

  /// No description provided for @siteCompanyReplyFrom.
  ///
  /// In en, this message translates to:
  /// **'Company reply · {name}'**
  String siteCompanyReplyFrom(String name);

  /// No description provided for @siteViewOnMap.
  ///
  /// In en, this message translates to:
  /// **'View on Map'**
  String get siteViewOnMap;

  /// No description provided for @siteReviewsAll.
  ///
  /// In en, this message translates to:
  /// **'Show all reviews ({count})'**
  String siteReviewsAll(int count);

  /// No description provided for @siteProductPicture.
  ///
  /// In en, this message translates to:
  /// **'Picture {number}'**
  String siteProductPicture(int number);

  /// No description provided for @siteProductGone.
  ///
  /// In en, this message translates to:
  /// **'This product is no longer available'**
  String get siteProductGone;

  /// No description provided for @siteCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get siteCustomer;

  /// No description provided for @siteOrdersProducts.
  ///
  /// In en, this message translates to:
  /// **'Products ({count})'**
  String siteOrdersProducts(int count);

  /// No description provided for @siteOrdersServices.
  ///
  /// In en, this message translates to:
  /// **'Services ({count})'**
  String siteOrdersServices(int count);

  /// No description provided for @siteOrdersSearch.
  ///
  /// In en, this message translates to:
  /// **'Search your orders'**
  String get siteOrdersSearch;

  /// No description provided for @siteOrdersActive.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get siteOrdersActive;

  /// No description provided for @siteOrdersDone.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get siteOrdersDone;

  /// No description provided for @siteOrdersNone.
  ///
  /// In en, this message translates to:
  /// **'No orders here.'**
  String get siteOrdersNone;

  /// No description provided for @siteRequestTitleNumber.
  ///
  /// In en, this message translates to:
  /// **'Service request #{id}'**
  String siteRequestTitleNumber(String id);

  /// No description provided for @siteCheckoutUnitLine.
  ///
  /// In en, this message translates to:
  /// **'Unit price: {price} · Quantity: {quantity}'**
  String siteCheckoutUnitLine(String price, int quantity);

  /// No description provided for @siteCheckoutSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal: {price}'**
  String siteCheckoutSubtotal(String price);

  /// No description provided for @siteCheckoutInstallNote.
  ///
  /// In en, this message translates to:
  /// **'Installation by a certified technician is available for {price}.'**
  String siteCheckoutInstallNote(String price);

  /// No description provided for @siteCheckoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm order • {price}'**
  String siteCheckoutConfirm(String price);

  /// No description provided for @siteCheckoutFrom.
  ///
  /// In en, this message translates to:
  /// **'Order from {name}'**
  String siteCheckoutFrom(String name);

  /// No description provided for @siteEditOrder.
  ///
  /// In en, this message translates to:
  /// **'Edit order details'**
  String get siteEditOrder;

  /// No description provided for @siteRequestCityPlace.
  ///
  /// In en, this message translates to:
  /// **'City and location'**
  String get siteRequestCityPlace;

  /// No description provided for @siteChatsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search chats'**
  String get siteChatsSearch;

  /// No description provided for @siteChatsUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get siteChatsUnread;

  /// No description provided for @siteChatsNoneHere.
  ///
  /// In en, this message translates to:
  /// **'No chats here.'**
  String get siteChatsNoneHere;

  /// No description provided for @siteChatReadByCompany.
  ///
  /// In en, this message translates to:
  /// **'Read by the company'**
  String get siteChatReadByCompany;

  /// No description provided for @siteChatSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get siteChatSent;

  /// No description provided for @siteTermsNone.
  ///
  /// In en, this message translates to:
  /// **'The terms and conditions have not been published yet.'**
  String get siteTermsNone;

  /// No description provided for @siteTermsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String siteTermsVersion(int version);

  /// No description provided for @siteTermsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {date}'**
  String siteTermsUpdated(String date);

  /// No description provided for @siteTermsAgree.
  ///
  /// In en, this message translates to:
  /// **'I agree to the'**
  String get siteTermsAgree;

  /// No description provided for @siteTermsRequired.
  ///
  /// In en, this message translates to:
  /// **'You must accept the terms and conditions to create an account.'**
  String get siteTermsRequired;

  /// No description provided for @siteTermsGateSub.
  ///
  /// In en, this message translates to:
  /// **'To continue, read the terms and conditions and accept them.'**
  String get siteTermsGateSub;

  /// No description provided for @siteTermsGateCheck.
  ///
  /// In en, this message translates to:
  /// **'I have read the terms and conditions and I accept them'**
  String get siteTermsGateCheck;

  /// No description provided for @siteTermsGateAccept.
  ///
  /// In en, this message translates to:
  /// **'I accept and continue'**
  String get siteTermsGateAccept;

  /// No description provided for @siteTermsGateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your acceptance. Check your connection and try again.'**
  String get siteTermsGateFailed;

  /// No description provided for @backToTop.
  ///
  /// In en, this message translates to:
  /// **'Back to the top'**
  String get backToTop;

  /// No description provided for @jumpToLatest.
  ///
  /// In en, this message translates to:
  /// **'Go to the latest messages'**
  String get jumpToLatest;

  /// No description provided for @jumpToLatestNew.
  ///
  /// In en, this message translates to:
  /// **'{count} new messages, go to the latest'**
  String jumpToLatestNew(int count);

  /// No description provided for @pushKindAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Platform announcements'**
  String get pushKindAnnouncements;

  /// No description provided for @pushKindAnnouncementsHint.
  ///
  /// In en, this message translates to:
  /// **'Offers and news from the platform team'**
  String get pushKindAnnouncementsHint;

  /// No description provided for @siteHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get siteHowTitle;

  /// No description provided for @siteHowIntro.
  ///
  /// In en, this message translates to:
  /// **'Sudan ICT Marketplace brings tech companies together in one place: you choose, order from the company directly and pay it by bank transfer.'**
  String get siteHowIntro;

  /// No description provided for @siteHowForCustomers.
  ///
  /// In en, this message translates to:
  /// **'For customers'**
  String get siteHowForCustomers;

  /// No description provided for @siteHowForCompanies.
  ///
  /// In en, this message translates to:
  /// **'For companies'**
  String get siteHowForCompanies;

  /// No description provided for @siteHowOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Order in four steps'**
  String get siteHowOrderTitle;

  /// No description provided for @siteHowSellTitle.
  ///
  /// In en, this message translates to:
  /// **'Sell your products and services on the platform'**
  String get siteHowSellTitle;

  /// No description provided for @siteHowQuestions.
  ///
  /// In en, this message translates to:
  /// **'Common questions'**
  String get siteHowQuestions;

  /// No description provided for @siteHowShop.
  ///
  /// In en, this message translates to:
  /// **'Start shopping'**
  String get siteHowShop;

  /// No description provided for @siteHowCompanyPanel.
  ///
  /// In en, this message translates to:
  /// **'Have an account? Company panel'**
  String get siteHowCompanyPanel;

  /// No description provided for @siteHowChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose what you need'**
  String get siteHowChooseTitle;

  /// No description provided for @siteHowChooseText.
  ///
  /// In en, this message translates to:
  /// **'Browse the tech companies\' products and services, and compare prices and warranty.'**
  String get siteHowChooseText;

  /// No description provided for @siteHowPayTitle.
  ///
  /// In en, this message translates to:
  /// **'Order and pay by transfer'**
  String get siteHowPayTitle;

  /// No description provided for @siteHowPayText.
  ///
  /// In en, this message translates to:
  /// **'Transfer the amount to the company\'s bank account and upload a photo of the receipt with the order.'**
  String get siteHowPayText;

  /// No description provided for @siteHowConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'The company confirms and prepares'**
  String get siteHowConfirmTitle;

  /// No description provided for @siteHowConfirmText.
  ///
  /// In en, this message translates to:
  /// **'The company checks the receipt and prepares your order; you follow up with it in the chat.'**
  String get siteHowConfirmText;

  /// No description provided for @siteHowReceiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Get your order'**
  String get siteHowReceiveTitle;

  /// No description provided for @siteHowReceiveText.
  ///
  /// In en, this message translates to:
  /// **'Collect it from the company or have it delivered, with installation if you asked for it.'**
  String get siteHowReceiveText;

  /// No description provided for @siteHowJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Register your company'**
  String get siteHowJoinTitle;

  /// No description provided for @siteHowJoinText.
  ///
  /// In en, this message translates to:
  /// **'Send a join request on sictm.net; the platform team reviews it and contacts you.'**
  String get siteHowJoinText;

  /// No description provided for @siteHowStoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your store'**
  String get siteHowStoreTitle;

  /// No description provided for @siteHowStoreText.
  ///
  /// In en, this message translates to:
  /// **'Sign in to the company panel and add your products, services, prices and bank account.'**
  String get siteHowStoreText;

  /// No description provided for @siteHowOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Receive orders'**
  String get siteHowOrdersTitle;

  /// No description provided for @siteHowOrdersText.
  ///
  /// In en, this message translates to:
  /// **'Each order reaches you with its transfer receipt and an instant notification. Check the receipt and confirm the payment.'**
  String get siteHowOrdersText;

  /// No description provided for @siteHowDeliverTitle.
  ///
  /// In en, this message translates to:
  /// **'Prepare and deliver'**
  String get siteHowDeliverTitle;

  /// No description provided for @siteHowDeliverText.
  ///
  /// In en, this message translates to:
  /// **'Update the order until it is delivered, and send a technician for installation if the customer asked for it.'**
  String get siteHowDeliverText;

  /// No description provided for @siteHowQPayTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment and receipt'**
  String get siteHowQPayTitle;

  /// No description provided for @siteHowQPayText.
  ///
  /// In en, this message translates to:
  /// **'You pay by bank transfer straight to the company\'s account, then upload a photo of the receipt. The payment stays \"awaiting confirmation\" until the company checks it.'**
  String get siteHowQPayText;

  /// No description provided for @siteHowQServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Services and technicians'**
  String get siteHowQServicesTitle;

  /// No description provided for @siteHowQServicesText.
  ///
  /// In en, this message translates to:
  /// **'Request a service such as installation or maintenance from its page. The company then agrees the price and visit time with you and sends a technician. You pay with a transfer receipt, before the visit or after the work, as agreed.'**
  String get siteHowQServicesText;

  /// No description provided for @siteHowQCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancelling an order'**
  String get siteHowQCancelTitle;

  /// No description provided for @siteHowQCancelText.
  ///
  /// In en, this message translates to:
  /// **'Before the order goes out for delivery you can ask to cancel it, saying why, and the company decides. If it accepts, it returns your money.'**
  String get siteHowQCancelText;

  /// No description provided for @siteHowQWarrantyTitle.
  ///
  /// In en, this message translates to:
  /// **'Warranty and condition'**
  String get siteHowQWarrantyTitle;

  /// No description provided for @siteHowQWarrantyText.
  ///
  /// In en, this message translates to:
  /// **'A product\'s condition (new, used or refurbished) and its warranty are shown on its page before you order.'**
  String get siteHowQWarrantyText;

  /// No description provided for @siteHowQProblemTitle.
  ///
  /// In en, this message translates to:
  /// **'If something goes wrong'**
  String get siteHowQProblemTitle;

  /// No description provided for @siteHowQProblemText.
  ///
  /// In en, this message translates to:
  /// **'Message the company in the chat, or send a report to the platform team and follow its answer.'**
  String get siteHowQProblemText;

  /// No description provided for @siteHowQProblemLink.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get siteHowQProblemLink;

  /// No description provided for @visitMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get visitMorning;

  /// No description provided for @visitAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get visitAfternoon;

  /// No description provided for @visitEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get visitEvening;

  /// No description provided for @visitLabel.
  ///
  /// In en, this message translates to:
  /// **'{day}, {period}'**
  String visitLabel(Object day, Object period);

  /// No description provided for @visitTitle.
  ///
  /// In en, this message translates to:
  /// **'Technician\'s visit'**
  String get visitTitle;

  /// No description provided for @visitPickDay.
  ///
  /// In en, this message translates to:
  /// **'Choose the visit day'**
  String get visitPickDay;

  /// No description provided for @visitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get visitConfirm;

  /// No description provided for @visitSuggestTitle.
  ///
  /// In en, this message translates to:
  /// **'A good time for the technician'**
  String get visitSuggestTitle;

  /// No description provided for @visitSuggestButton.
  ///
  /// In en, this message translates to:
  /// **'Suggest a time that suits you'**
  String get visitSuggestButton;

  /// No description provided for @visitChangeSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Change the suggested time'**
  String get visitChangeSuggestion;

  /// No description provided for @visitSuggestSent.
  ///
  /// In en, this message translates to:
  /// **'Your suggested time was sent to the company.'**
  String get visitSuggestSent;

  /// No description provided for @visitSuggestedWaiting.
  ///
  /// In en, this message translates to:
  /// **'You suggested: {time}. Waiting for the company to fix the time.'**
  String visitSuggestedWaiting(Object time);

  /// No description provided for @visitNone.
  ///
  /// In en, this message translates to:
  /// **'No time yet. The company fixes it and lets you know; you can suggest a time that suits you.'**
  String get visitNone;

  /// No description provided for @visitCheckoutTitle.
  ///
  /// In en, this message translates to:
  /// **'A good time for the technician to visit (optional)'**
  String get visitCheckoutTitle;

  /// No description provided for @visitCheckoutNote.
  ///
  /// In en, this message translates to:
  /// **'The company fixes the final time and lets you know.'**
  String get visitCheckoutNote;

  /// No description provided for @visitNotFixed.
  ///
  /// In en, this message translates to:
  /// **'Not fixed yet'**
  String get visitNotFixed;

  /// No description provided for @visitCustomerSuggested.
  ///
  /// In en, this message translates to:
  /// **'The customer suggested: {time}'**
  String visitCustomerSuggested(Object time);

  /// No description provided for @visitFix.
  ///
  /// In en, this message translates to:
  /// **'Fix the time'**
  String get visitFix;

  /// No description provided for @visitMove.
  ///
  /// In en, this message translates to:
  /// **'Change the time'**
  String get visitMove;

  /// No description provided for @visitFixedDone.
  ///
  /// In en, this message translates to:
  /// **'The time is fixed; the customer and the technician were told.'**
  String get visitFixedDone;

  /// No description provided for @visitFixedCustomerChat.
  ///
  /// In en, this message translates to:
  /// **'The technician\'s visit to install your order: {time}.'**
  String visitFixedCustomerChat(Object time);

  /// No description provided for @visitMovedCustomerChat.
  ///
  /// In en, this message translates to:
  /// **'The technician\'s visit moved to: {time}.'**
  String visitMovedCustomerChat(Object time);

  /// No description provided for @visitFixedTechnicianChat.
  ///
  /// In en, this message translates to:
  /// **'Visit time: {time}.'**
  String visitFixedTechnicianChat(Object time);

  /// No description provided for @visitMovedTechnicianChat.
  ///
  /// In en, this message translates to:
  /// **'The visit moved to: {time}.'**
  String visitMovedTechnicianChat(Object time);

  /// No description provided for @techSortVisit.
  ///
  /// In en, this message translates to:
  /// **'Soonest visit'**
  String get techSortVisit;

  /// No description provided for @techVisitOn.
  ///
  /// In en, this message translates to:
  /// **'Visit: {time}'**
  String techVisitOn(Object time);

  /// No description provided for @techVisitNotFixed.
  ///
  /// In en, this message translates to:
  /// **'Not fixed by the company yet'**
  String get techVisitNotFixed;

  /// No description provided for @siteGuideSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search for anything'**
  String get siteGuideSearchTitle;

  /// No description provided for @siteGuideSearchText.
  ///
  /// In en, this message translates to:
  /// **'Type a product, a brand or a company name.'**
  String get siteGuideSearchText;

  /// No description provided for @siteGuideProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get siteGuideProductsTitle;

  /// No description provided for @siteGuideProductsText.
  ///
  /// In en, this message translates to:
  /// **'Compare prices, order straight from the company and pay by bank transfer.'**
  String get siteGuideProductsText;

  /// No description provided for @siteGuideServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Need a service?'**
  String get siteGuideServicesTitle;

  /// No description provided for @siteGuideServicesText.
  ///
  /// In en, this message translates to:
  /// **'Pick the service and send your request to a company that offers it.'**
  String get siteGuideServicesText;

  /// No description provided for @siteGuideCompaniesTitle.
  ///
  /// In en, this message translates to:
  /// **'Meet the companies'**
  String get siteGuideCompaniesTitle;

  /// No description provided for @siteGuideCompaniesText.
  ///
  /// In en, this message translates to:
  /// **'See their ratings, their products and the cities they serve.'**
  String get siteGuideCompaniesText;

  /// No description provided for @siteGuideAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse without an account'**
  String get siteGuideAccountTitle;

  /// No description provided for @siteGuideAccountText.
  ///
  /// In en, this message translates to:
  /// **'You only need one to buy, request a service or message a company.'**
  String get siteGuideAccountText;

  /// No description provided for @siteGuideSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip all'**
  String get siteGuideSkip;

  /// No description provided for @siteGuideBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get siteGuideBack;

  /// No description provided for @siteGuideNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get siteGuideNext;

  /// No description provided for @siteGuideShow.
  ///
  /// In en, this message translates to:
  /// **'Show the guide'**
  String get siteGuideShow;

  /// No description provided for @siteGuideCount.
  ///
  /// In en, this message translates to:
  /// **'{step} of {total}'**
  String siteGuideCount(int step, int total);

  /// No description provided for @pushGroupOrders.
  ///
  /// In en, this message translates to:
  /// **'Your orders'**
  String get pushGroupOrders;

  /// No description provided for @pushGroupMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages and replies'**
  String get pushGroupMessages;

  /// No description provided for @pushGroupNews.
  ///
  /// In en, this message translates to:
  /// **'News and offers'**
  String get pushGroupNews;

  /// No description provided for @pushGroupCount.
  ///
  /// In en, this message translates to:
  /// **'{on} of {total} on'**
  String pushGroupCount(int on, int total);

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountMine.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccountMine;

  /// No description provided for @deleteAccountNow.
  ///
  /// In en, this message translates to:
  /// **'Deleted at once'**
  String get deleteAccountNow;

  /// No description provided for @deleteAccountNow1.
  ///
  /// In en, this message translates to:
  /// **'Your account, email and profile'**
  String get deleteAccountNow1;

  /// No description provided for @deleteAccountNow2.
  ///
  /// In en, this message translates to:
  /// **'Favorites and notifications'**
  String get deleteAccountNow2;

  /// No description provided for @deleteAccountNow3.
  ///
  /// In en, this message translates to:
  /// **'Your name on your reviews (the review stays, with no name)'**
  String get deleteAccountNow3;

  /// No description provided for @deleteAccountLater.
  ///
  /// In en, this message translates to:
  /// **'Deleted after 90 days'**
  String get deleteAccountLater;

  /// No description provided for @deleteAccountLater1.
  ///
  /// In en, this message translates to:
  /// **'Your name, phone and address on past orders'**
  String get deleteAccountLater1;

  /// No description provided for @deleteAccountLater2.
  ///
  /// In en, this message translates to:
  /// **'Receipt pictures'**
  String get deleteAccountLater2;

  /// No description provided for @deleteAccountLater3.
  ///
  /// In en, this message translates to:
  /// **'Conversations, reports and the usage record'**
  String get deleteAccountLater3;

  /// No description provided for @deleteAccountWhy.
  ///
  /// In en, this message translates to:
  /// **'We keep them this long to follow up on warranty and prevent fraud.'**
  String get deleteAccountWhy;

  /// No description provided for @deleteAccountStays.
  ///
  /// In en, this message translates to:
  /// **'Stays in the company\'s records'**
  String get deleteAccountStays;

  /// No description provided for @deleteAccountStays1.
  ///
  /// In en, this message translates to:
  /// **'The order number, product, price and date, without your name.'**
  String get deleteAccountStays1;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountForever.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. If you make a new account, your past orders do not come back.'**
  String get deleteAccountForever;

  /// No description provided for @deleteAccountSure.
  ///
  /// In en, this message translates to:
  /// **'I understand my account will be deleted for good'**
  String get deleteAccountSure;

  /// No description provided for @deleteAccountDo.
  ///
  /// In en, this message translates to:
  /// **'Delete my account for good'**
  String get deleteAccountDo;

  /// No description provided for @deleteAccountDoGoogle.
  ///
  /// In en, this message translates to:
  /// **'Confirm with Google and delete'**
  String get deleteAccountDoGoogle;

  /// No description provided for @deleteAccountDone.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted. You can keep browsing as a visitor.'**
  String get deleteAccountDone;

  /// No description provided for @deleteAccountOpenWork.
  ///
  /// In en, this message translates to:
  /// **'You have an order that is not finished. Finish or cancel it first, then delete your account.'**
  String get deleteAccountOpenWork;

  /// No description provided for @deleteAccountWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'The password is not correct.'**
  String get deleteAccountWrongPassword;

  /// No description provided for @deleteAccountWrongGoogle.
  ///
  /// In en, this message translates to:
  /// **'Choose the same Google account you signed in with.'**
  String get deleteAccountWrongGoogle;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'The account was not deleted. Check your connection and try again.'**
  String get deleteAccountFailed;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @chatOptions.
  ///
  /// In en, this message translates to:
  /// **'Conversation options'**
  String get chatOptions;

  /// No description provided for @chatBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get chatBlock;

  /// No description provided for @chatUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get chatUnblock;

  /// No description provided for @chatBlockConfirm.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String chatBlockConfirm(String name);

  /// No description provided for @chatBlockExplain.
  ///
  /// In en, this message translates to:
  /// **'Neither of you will be able to message the other. Earlier messages stay visible, and you can unblock at any time.'**
  String get chatBlockExplain;

  /// No description provided for @chatBlockExplainCompany.
  ///
  /// In en, this message translates to:
  /// **'Neither of you will be able to message the other, except in the conversation of an order that is not over yet. Earlier messages stay visible, and you can unblock at any time.'**
  String get chatBlockExplainCompany;

  /// No description provided for @chatBlockOrderGoesOn.
  ///
  /// In en, this message translates to:
  /// **'Your order continues, and you may be contacted by phone.'**
  String get chatBlockOrderGoesOn;

  /// No description provided for @chatBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked.'**
  String get chatBlocked;

  /// No description provided for @chatUnblocked.
  ///
  /// In en, this message translates to:
  /// **'Unblocked.'**
  String get chatUnblocked;

  /// No description provided for @chatBlockFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the change. Please try again.'**
  String get chatBlockFailed;

  /// No description provided for @chatBlockedByYou.
  ///
  /// In en, this message translates to:
  /// **'You blocked this person.'**
  String get chatBlockedByYou;

  /// No description provided for @chatCannotSend.
  ///
  /// In en, this message translates to:
  /// **'Messages cannot be sent in this conversation.'**
  String get chatCannotSend;

  /// No description provided for @swCancelRefund.
  ///
  /// In en, this message translates to:
  /// **'You sent a payment receipt. Contact the company to get your money back.'**
  String get swCancelRefund;

  /// No description provided for @swAgreement.
  ///
  /// In en, this message translates to:
  /// **'Agreement with the company'**
  String get swAgreement;

  /// No description provided for @swAgreementCompany.
  ///
  /// In en, this message translates to:
  /// **'Agreement with the customer'**
  String get swAgreementCompany;

  /// No description provided for @swAgreedPrice.
  ///
  /// In en, this message translates to:
  /// **'Agreed price'**
  String get swAgreedPrice;

  /// No description provided for @swPaymentTime.
  ///
  /// In en, this message translates to:
  /// **'When it is paid'**
  String get swPaymentTime;

  /// No description provided for @swBefore.
  ///
  /// In en, this message translates to:
  /// **'Before the visit'**
  String get swBefore;

  /// No description provided for @swAfter.
  ///
  /// In en, this message translates to:
  /// **'After the work is done'**
  String get swAfter;

  /// No description provided for @swAgreementHint.
  ///
  /// In en, this message translates to:
  /// **'If this does not suit you, message the company or cancel the request before the work starts.'**
  String get swAgreementHint;

  /// No description provided for @swSuggestedTime.
  ///
  /// In en, this message translates to:
  /// **'The time you suggested'**
  String get swSuggestedTime;

  /// No description provided for @swPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get swPayment;

  /// No description provided for @swPayCompany.
  ///
  /// In en, this message translates to:
  /// **'Pay the company'**
  String get swPayCompany;

  /// No description provided for @swPayHint.
  ///
  /// In en, this message translates to:
  /// **'Transfer the amount to one of the company’s accounts, then upload a picture of the receipt.'**
  String get swPayHint;

  /// No description provided for @swRefused.
  ///
  /// In en, this message translates to:
  /// **'The company could not confirm your receipt. Check the transfer and send a new one.'**
  String get swRefused;

  /// No description provided for @swConfirmed.
  ///
  /// In en, this message translates to:
  /// **'The company confirmed your payment.'**
  String get swConfirmed;

  /// No description provided for @swSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Your receipt arrived and the company is checking it.'**
  String get swSubmitted;

  /// No description provided for @swPayLater.
  ///
  /// In en, this message translates to:
  /// **'You pay here after the work is done.'**
  String get swPayLater;

  /// No description provided for @swReceiptFailed.
  ///
  /// In en, this message translates to:
  /// **'The receipt could not be sent. Please try again.'**
  String get swReceiptFailed;

  /// No description provided for @swReceiptChat.
  ///
  /// In en, this message translates to:
  /// **'I sent the payment receipt for “{name}”.'**
  String swReceiptChat(String name);

  /// No description provided for @swSave.
  ///
  /// In en, this message translates to:
  /// **'Save the agreement'**
  String get swSave;

  /// No description provided for @swSaved.
  ///
  /// In en, this message translates to:
  /// **'Agreement saved. The customer was told.'**
  String get swSaved;

  /// No description provided for @swSavedNotTold.
  ///
  /// In en, this message translates to:
  /// **'Agreement saved, but the message did not reach the customer. Tell them in the chat.'**
  String get swSavedNotTold;

  /// No description provided for @swSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The agreement could not be saved. The request may have changed.'**
  String get swSaveFailed;

  /// No description provided for @swPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the agreed price.'**
  String get swPriceInvalid;

  /// No description provided for @swPickTechnician.
  ///
  /// In en, this message translates to:
  /// **'Choose the technician'**
  String get swPickTechnician;

  /// No description provided for @swTechnician.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get swTechnician;

  /// No description provided for @swLocked.
  ///
  /// In en, this message translates to:
  /// **'The customer sent the receipt, so the price and payment time cannot change.'**
  String get swLocked;

  /// No description provided for @swChatIntro.
  ///
  /// In en, this message translates to:
  /// **'Details of your request “{name}”:'**
  String swChatIntro(String name);

  /// No description provided for @swChatBefore.
  ///
  /// In en, this message translates to:
  /// **'Price: {price}, paid before the visit.'**
  String swChatBefore(String price);

  /// No description provided for @swChatAfter.
  ///
  /// In en, this message translates to:
  /// **'Price: {price}, paid after the work is done.'**
  String swChatAfter(String price);

  /// No description provided for @swChatVisit.
  ///
  /// In en, this message translates to:
  /// **'Visit time: {time}.'**
  String swChatVisit(String time);

  /// No description provided for @swChatTechnician.
  ///
  /// In en, this message translates to:
  /// **'Technician: {name}.'**
  String swChatTechnician(String name);

  /// No description provided for @swCompanyWaitBefore.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the customer’s receipt. Work starts only after the payment is confirmed.'**
  String get swCompanyWaitBefore;

  /// No description provided for @swCompanyWaitAfter.
  ///
  /// In en, this message translates to:
  /// **'The customer pays after the work is done.'**
  String get swCompanyWaitAfter;

  /// No description provided for @swCompanyRefused.
  ///
  /// In en, this message translates to:
  /// **'You refused the receipt. Waiting for a new one from the customer.'**
  String get swCompanyRefused;

  /// No description provided for @swConfirmPay.
  ///
  /// In en, this message translates to:
  /// **'Confirm payment'**
  String get swConfirmPay;

  /// No description provided for @swRefuse.
  ///
  /// In en, this message translates to:
  /// **'Refuse the receipt'**
  String get swRefuse;

  /// No description provided for @swPayConfirmedDone.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed.'**
  String get swPayConfirmedDone;

  /// No description provided for @swPayRefusedDone.
  ///
  /// In en, this message translates to:
  /// **'Receipt refused. The customer can send another.'**
  String get swPayRefusedDone;

  /// No description provided for @swPayAnswerFailed.
  ///
  /// In en, this message translates to:
  /// **'The payment could not be updated.'**
  String get swPayAnswerFailed;

  /// No description provided for @swChatConfirmed.
  ///
  /// In en, this message translates to:
  /// **'The payment for “{name}” is confirmed. Thank you.'**
  String swChatConfirmed(String name);

  /// No description provided for @swChatRefused.
  ///
  /// In en, this message translates to:
  /// **'We could not confirm the receipt for “{name}”. Check the transfer and send a new one from the request page.'**
  String swChatRefused(String name);

  /// No description provided for @swTagConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed'**
  String get swTagConfirmed;

  /// No description provided for @swTagWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation'**
  String get swTagWaiting;

  /// No description provided for @swTechSection.
  ///
  /// In en, this message translates to:
  /// **'Service requests'**
  String get swTechSection;

  /// No description provided for @swTechTitle.
  ///
  /// In en, this message translates to:
  /// **'Service request'**
  String get swTechTitle;

  /// No description provided for @swTechStart.
  ///
  /// In en, this message translates to:
  /// **'I started the work'**
  String get swTechStart;

  /// No description provided for @swTechDone.
  ///
  /// In en, this message translates to:
  /// **'I finished the work'**
  String get swTechDone;

  /// No description provided for @swTechDoneAsk.
  ///
  /// In en, this message translates to:
  /// **'Did you finish the work? This cannot be undone.'**
  String get swTechDoneAsk;

  /// No description provided for @swTechWait.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the customer’s payment. You can start once it is confirmed.'**
  String get swTechWait;

  /// No description provided for @swTechPayAfter.
  ///
  /// In en, this message translates to:
  /// **'The customer pays the company after the work is done.'**
  String get swTechPayAfter;

  /// No description provided for @notifApplicationRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your company request was not accepted'**
  String get notifApplicationRejectedTitle;

  /// No description provided for @notifApplicationRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'The request of “{company}” to join was not accepted. Open “Register your company” on sictm.net to read why.'**
  String notifApplicationRejectedBody(String company);

  /// No description provided for @notifServiceAssignedTitle.
  ///
  /// In en, this message translates to:
  /// **'New service request for you'**
  String get notifServiceAssignedTitle;

  /// No description provided for @notifServiceAssignedBody.
  ///
  /// In en, this message translates to:
  /// **'The company assigned you “{product}”.'**
  String notifServiceAssignedBody(String product);

  /// No description provided for @notifServiceDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Service completed'**
  String get notifServiceDoneTitle;

  /// No description provided for @notifServiceDoneBody.
  ///
  /// In en, this message translates to:
  /// **'The technician finished “{product}”.'**
  String notifServiceDoneBody(String product);

  /// No description provided for @notifServiceJobCancelledBody.
  ///
  /// In en, this message translates to:
  /// **'The service request “{product}” was cancelled.'**
  String notifServiceJobCancelledBody(String product);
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
