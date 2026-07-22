import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLocalizations {
  final Locale locale;
  late Map<String, String> _localizedStrings;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  Future<bool> load() async {
    // Load the language JSON file from the "lib/core/localization" folder
    String jsonString = await rootBundle.loadString(
      'lib/core/localization/${locale.languageCode}.json',
    );
    Map<String, dynamic> jsonMap = json.decode(jsonString);

    _localizedStrings = jsonMap.map((key, value) {
      return MapEntry(key, value.toString());
    });

    return true;
  }

  // Getters for keys
  String get appTitle => _localizedStrings['appTitle'] ?? '';
  String get appSubtitle => _localizedStrings['appSubtitle'] ?? '';
  String get usernameLabel => _localizedStrings['usernameLabel'] ?? '';
  String get usernameHint => _localizedStrings['usernameHint'] ?? '';
  String get passwordLabel => _localizedStrings['passwordLabel'] ?? '';
  String get passwordHint => _localizedStrings['passwordHint'] ?? '';
  String get signIn => _localizedStrings['signIn'] ?? '';
  String get forgotPassword => _localizedStrings['forgotPassword'] ?? '';
  String get noAccount => _localizedStrings['noAccount'] ?? '';
  String get signUp => _localizedStrings['signUp'] ?? '';
   String get signUpTitle => _localizedStrings['signUpTitle'] ?? '';
  String get signUpSubtitle => _localizedStrings['signUpSubtitle'] ?? '';
  String get fullNameLabel => _localizedStrings['fullNameLabel'] ?? '';
  String get fullNameHint => _localizedStrings['fullNameHint'] ?? '';
  String get contactNumberLabel => _localizedStrings['contactNumberLabel'] ?? '';
  String get contactNumberHint => _localizedStrings['contactNumberHint'] ?? '';
  String get addressLabel => _localizedStrings['addressLabel'] ?? '';
  String get addressHint => _localizedStrings['addressHint'] ?? '';
  String get createPasswordLabel => _localizedStrings['createPasswordLabel'] ?? '';
  String get createPasswordHint => _localizedStrings['createPasswordHint'] ?? '';
  String get confirmPasswordLabel => _localizedStrings['confirmPasswordLabel'] ?? '';
  String get confirmPasswordHint => _localizedStrings['confirmPasswordHint'] ?? '';
  String get passwordsDoNotMatch => _localizedStrings['passwordsDoNotMatch'] ?? '';
  String get signUpButton => _localizedStrings['signUpButton'] ?? '';
  String get haveAccount => _localizedStrings['haveAccount'] ?? '';
  String get loginLink => _localizedStrings['loginLink'] ?? '';
  String get forgotPasswordTitle => _localizedStrings['forgotPasswordTitle'] ?? '';
  String get forgotPasswordSubtitle => _localizedStrings['forgotPasswordSubtitle'] ?? '';
  String get emailOrUsernameLabel => _localizedStrings['emailOrUsernameLabel'] ?? '';
  String get emailOrUsernameHint => _localizedStrings['emailOrUsernameHint'] ?? '';
  String get sendResetLink => _localizedStrings['sendResetLink'] ?? '';

 
    String get backToLogin => _localizedStrings['backToLogin'] ?? '';

  // Home Screen
  String get homeSearchHint => _localizedStrings['homeSearchHint'] ?? '';
  String get homeBannerTitle => _localizedStrings['homeBannerTitle'] ?? '';
  String get homeBannerSubtitle =>
      _localizedStrings['homeBannerSubtitle'] ?? '';
  String get homeCategories => _localizedStrings['homeCategories'] ?? '';
  String get homePopularDishes => _localizedStrings['homePopularDishes'] ?? '';
  String get homeSeeAll => _localizedStrings['homeSeeAll'] ?? '';
  String get homeCatBurger => _localizedStrings['homeCatBurger'] ?? '';
  String get homeCatPizza => _localizedStrings['homeCatPizza'] ?? '';
  String get homeCatDrink => _localizedStrings['homeCatDrink'] ?? '';
  String get homeCatSushi => _localizedStrings['homeCatSushi'] ?? '';
  String get homeCatPasta => _localizedStrings['homeCatPasta'] ?? '';
  String get homeDish1Name => _localizedStrings['homeDish1Name'] ?? '';
  String get homeDish1Category => _localizedStrings['homeDish1Category'] ?? '';
  String get homeDish2Name => _localizedStrings['homeDish2Name'] ?? '';
  String get homeDish2Category => _localizedStrings['homeDish2Category'] ?? '';
  String get homeDish3Name => _localizedStrings['homeDish3Name'] ?? '';
  String get homeDish3Category => _localizedStrings['homeDish3Category'] ?? '';
  String get homeDish4Name => _localizedStrings['homeDish4Name'] ?? '';
  String get homeDish4Category => _localizedStrings['homeDish4Category'] ?? '';
  String get homeDish5Name => _localizedStrings['homeDish5Name'] ?? '';
  String get homeDish5Category => _localizedStrings['homeDish5Category'] ?? '';
  String get homeDish6Name => _localizedStrings['homeDish6Name'] ?? '';
  String get homeDish6Category => _localizedStrings['homeDish6Category'] ?? '';
  String get homeDish7Name => _localizedStrings['homeDish7Name'] ?? '';
  String get homeDish7Category => _localizedStrings['homeDish7Category'] ?? '';
  String get homeDish8Name => _localizedStrings['homeDish8Name'] ?? '';
  String get homeDish8Category => _localizedStrings['homeDish8Category'] ?? '';
  String get homeProfile => _localizedStrings['homeProfile'] ?? '';
  String get homeSettings => _localizedStrings['homeSettings'] ?? '';
  String get homeLogout => _localizedStrings['homeLogout'] ?? '';
  String get homeProcessingOrders => _localizedStrings['homeProcessingOrders'] ?? '';
  String get splashLoading => _localizedStrings['splashLoading'] ?? '';
  String get homeConfirmLogoutTitle =>
      _localizedStrings['homeConfirmLogoutTitle'] ?? '';
  String get homeConfirmLogoutMessage =>
      _localizedStrings['homeConfirmLogoutMessage'] ?? '';
  String get homeCancel => _localizedStrings['homeCancel'] ?? '';
  String get loginSuccessMessage =>
      _localizedStrings['loginSuccessMessage'] ?? '';
  String get signUpSuccessMessage =>
      _localizedStrings['signUpSuccessMessage'] ?? '';
  String get adminSignUpSuccessMessage =>
      _localizedStrings['adminSignUpSuccessMessage'] ?? '';

  // Settings Screen
  String get settingsTitle => _localizedStrings['settingsTitle'] ?? '';
  String get settingsTheme => _localizedStrings['settingsTheme'] ?? '';
  String get settingsLanguage => _localizedStrings['settingsLanguage'] ?? '';
  String get settingsLocalStorage =>
      _localizedStrings['settingsLocalStorage'] ?? '';
  String get settingsAbout => _localizedStrings['settingsAbout'] ?? '';
  String get settingsPrivacy => _localizedStrings['settingsPrivacy'] ?? '';
  String get settingsTerms => _localizedStrings['settingsTerms'] ?? '';
  String get themeLight => _localizedStrings['themeLight'] ?? '';
  String get themeDark => _localizedStrings['themeDark'] ?? '';
  String get themeSystem => _localizedStrings['themeSystem'] ?? '';
  String get languageEnglish => _localizedStrings['languageEnglish'] ?? '';
  String get languageHindi => _localizedStrings['languageHindi'] ?? '';
  String get languageTamil => _localizedStrings['languageTamil'] ?? '';
  String get localStorageTitle => _localizedStrings['localStorageTitle'] ?? '';
  String get localStorageEmpty => _localizedStrings['localStorageEmpty'] ?? '';
  String get localStorageData => _localizedStrings['localStorageData'] ?? '';
  String get close => _localizedStrings['close'] ?? '';
  String get aboutPageComingSoon =>
      _localizedStrings['aboutPageComingSoon'] ?? '';
  String get privacyPolicyComingSoon =>
      _localizedStrings['privacyPolicyComingSoon'] ?? '';
  String get termsConditionsComingSoon =>
      _localizedStrings['termsConditionsComingSoon'] ?? '';
  String get settingsChangePassword =>
      _localizedStrings['settingsChangePassword'] ?? '';
  String get changePasswordCurrentPassword =>
      _localizedStrings['changePasswordCurrentPassword'] ?? '';
  String get changePasswordNewPassword =>
      _localizedStrings['changePasswordNewPassword'] ?? '';
  String get changePasswordIncorrectOld =>
      _localizedStrings['changePasswordIncorrectOld'] ?? '';
  String get changePasswordSuccess =>
      _localizedStrings['changePasswordSuccess'] ?? '';
  String get changePasswordSubmit =>
      _localizedStrings['changePasswordSubmit'] ?? '';

  // OTP Screen
  String get verifyOtpTitle => _localizedStrings['verifyOtpTitle'] ?? '';
  String get verifyOtpSubtitle => _localizedStrings['verifyOtpSubtitle'] ?? '';
  String get otpLabel => _localizedStrings['otpLabel'] ?? '';
  String get otpHint => _localizedStrings['otpHint'] ?? '';
  String get verifyOtp => _localizedStrings['verifyOtp'] ?? '';

  // Reset Password Screen
  String get resetPasswordTitle =>
      _localizedStrings['resetPasswordTitle'] ?? '';
  String get resetPasswordSubtitle =>
      _localizedStrings['resetPasswordSubtitle'] ?? '';
  String get newPasswordLabel => _localizedStrings['newPasswordLabel'] ?? '';
  String get newPasswordHint => _localizedStrings['newPasswordHint'] ?? '';
  String get confirmNewPasswordLabel =>
      _localizedStrings['confirmNewPasswordLabel'] ?? '';
  String get confirmNewPasswordHint =>
      _localizedStrings['confirmNewPasswordHint'] ?? '';
  String get resetPassword => _localizedStrings['resetPassword'] ?? '';
  String get passwordResetSuccess =>
      _localizedStrings['passwordResetSuccess'] ?? '';
  String get otpVerificationSuccess =>
      _localizedStrings['otpVerificationSuccess'] ?? '';
  String get forgotPasswordSuccess =>
      _localizedStrings['forgotPasswordSuccess'] ?? '';

  String get alreadyHaveAccount => _localizedStrings['alreadyHaveAccount'] ?? '';

  String get login => _localizedStrings['login'] ?? '';

  // Generic getter
    String get checkoutTitle => _localizedStrings['checkoutTitle'] ?? '';
  String get checkoutDeliveryAddress => _localizedStrings['checkoutDeliveryAddress'] ?? '';
  String get checkoutPaymentMethod => _localizedStrings['checkoutPaymentMethod'] ?? '';
  String get checkoutOrderReview => _localizedStrings['checkoutOrderReview'] ?? '';
  String get checkoutDeliveryTo => _localizedStrings['checkoutDeliveryTo'] ?? '';
  String get checkoutOrderPlaced => _localizedStrings['checkoutOrderPlaced'] ?? '';
  String get checkoutContinue => _localizedStrings['checkoutContinue'] ?? '';
  String get checkoutBack => _localizedStrings['checkoutBack'] ?? '';
  String get checkoutAddress => _localizedStrings['checkoutAddress'] ?? '';
  String get checkoutPayment => _localizedStrings['checkoutPayment'] ?? '';
  String get checkoutConfirm => _localizedStrings['checkoutConfirm'] ?? '';
  String get homeOrderSummary => _localizedStrings['homeOrderSummary'] ?? '';
  String get homeTotalOrders => _localizedStrings['homeTotalOrders'] ?? '';
  String get homeTotalSpent => _localizedStrings['homeTotalSpent'] ?? '';
  String get homeDelivered => _localizedStrings['homeDelivered'] ?? '';
  String get homeProcessing => _localizedStrings['homeProcessing'] ?? '';
  String get homeCancelled => _localizedStrings['homeCancelled'] ?? '';
  String get homeRecommended => _localizedStrings['homeRecommended'] ?? '';
  String get homeTopMenuItem => _localizedStrings['homeTopMenuItem'] ?? '';
  String get homeMoreMenuItems => _localizedStrings['homeMoreMenuItems'] ?? '';
  String get homeLoadingOrders => _localizedStrings['homeLoadingOrders'] ?? '';
  String get homeError => _localizedStrings['homeError'] ?? '';
  String get cartCancel => _localizedStrings['cartCancel'] ?? '';
  String get cartClear => _localizedStrings['cartClear'] ?? '';
  String get cartClearTitle => _localizedStrings['cartClearTitle'] ?? '';
  String get cartClearMessage => _localizedStrings['cartClearMessage'] ?? '';
  String get cartCheckout => _localizedStrings['cartCheckout'] ?? '';
  String get menuBucket => _localizedStrings['menuBucket'] ?? '';
  String get menuBucketEmpty => _localizedStrings['menuBucketEmpty'] ?? '';
  String get menuNoItems => _localizedStrings['menuNoItems'] ?? '';
  String get restSelectTitle => _localizedStrings['restSelectTitle'] ?? '';
  String get restNoFound => _localizedStrings['restNoFound'] ?? '';
  String get restDetailTitle => _localizedStrings['restDetailTitle'] ?? '';
  String get restLinkAnother => _localizedStrings['restLinkAnother'] ?? '';
  String get restUnlink => _localizedStrings['restUnlink'] ?? '';
  String get restNoLinked => _localizedStrings['restNoLinked'] ?? '';
  String get restNoAddress => _localizedStrings['restNoAddress'] ?? '';
  String get profileName => _localizedStrings['profileName'] ?? '';
  String get profileEmail => _localizedStrings['profileEmail'] ?? '';
  String get profilePhone => _localizedStrings['profilePhone'] ?? '';
  String get profileAddress => _localizedStrings['profileAddress'] ?? '';
  String get profileNoAddress => _localizedStrings['profileNoAddress'] ?? '';

    String get homeGuest => _localizedStrings['homeGuest'] ?? '';
  String get homeRestaurant => _localizedStrings['homeRestaurant'] ?? '';
  String get homeHi => _localizedStrings['homeHi'] ?? '';
  String get homeOrderPrefix => _localizedStrings['homeOrderPrefix'] ?? '';
  String get homeItemsPrefix => _localizedStrings['homeItemsPrefix'] ?? '';
  String get homeAdd => _localizedStrings['homeAdd'] ?? '';

    String get menuSearchHint => _localizedStrings['menuSearchHint'] ?? '';
  String get menuTitle => _localizedStrings['menuTitle'] ?? '';
  String get menuSmartSearch => _localizedStrings['menuSmartSearch'] ?? '';
  String get menuRetry => _localizedStrings['menuRetry'] ?? '';
  String get menuLoadError => _localizedStrings['menuLoadError'] ?? '';
  String get menuViewCart => _localizedStrings['menuViewCart'] ?? '';
  String get menuItemTaken => _localizedStrings['menuItemTaken'] ?? '';
  String get orderFilterAll => _localizedStrings['orderFilterAll'] ?? '';
  String get orderFilterDelivered => _localizedStrings['orderFilterDelivered'] ?? '';
  String get orderFilterPending => _localizedStrings['orderFilterPending'] ?? '';
  String get orderFilterProcessing => _localizedStrings['orderFilterProcessing'] ?? '';
  String get orderFilterCancelled => _localizedStrings['orderFilterCancelled'] ?? '';
  String get orderNoOrdersYet => _localizedStrings['orderNoOrdersYet'] ?? '';
  String get orderHistoryEmptyDesc => _localizedStrings['orderHistoryEmptyDesc'] ?? '';
  String get orderStatusOrdered => _localizedStrings['orderStatusOrdered'] ?? '';
  String get orderViewDetails => _localizedStrings['orderViewDetails'] ?? '';
  String get orderHistoryTitle => _localizedStrings['orderHistoryTitle'] ?? '';
  String get profileAccount => _localizedStrings['profileAccount'] ?? '';
  String get profileAppearance => _localizedStrings['profileAppearance'] ?? '';
  String get profileSupportLegal => _localizedStrings['profileSupportLegal'] ?? '';
  String get profileSettings => _localizedStrings['profileSettings'] ?? '';
  String get restAddressLabel => _localizedStrings['restAddressLabel'] ?? '';
  String get restTypeLabel => _localizedStrings['restTypeLabel'] ?? '';
  String get restContactLabel => _localizedStrings['restContactLabel'] ?? '';
  String get restHoursLabel => _localizedStrings['restHoursLabel'] ?? '';
  String get restSearchHint => _localizedStrings['restSearchHint'] ?? '';
  String get checkoutCheckout => _localizedStrings['checkoutCheckout'] ?? '';
  String get checkoutNoValidItems => _localizedStrings['checkoutNoValidItems'] ?? '';
  String get checkoutVerifyAddress => _localizedStrings['checkoutVerifyAddress'] ?? '';
  String get checkoutDeliveredSoon => _localizedStrings['checkoutDeliveredSoon'] ?? '';
  String get checkoutMissingDetails => _localizedStrings['checkoutMissingDetails'] ?? '';
  String get cartEmptyDesc => _localizedStrings['cartEmptyDesc'] ?? '';
  String get cartOrderPlaced => _localizedStrings['cartOrderPlaced'] ?? '';
  String get cartOrderSummary => _localizedStrings['cartOrderSummary'] ?? '';
  String get cartContinue => _localizedStrings['cartContinue'] ?? '';
  String get cartContinueShopping => _localizedStrings['cartContinueShopping'] ?? '';
  String get cartEmptyTitle => _localizedStrings['cartEmptyTitle'] ?? '';
  String get cartDeliveredSoon => _localizedStrings['cartDeliveredSoon'] ?? '';
  String get cartPlaceOrder => _localizedStrings['cartPlaceOrder'] ?? '';

    String get profilePersonalInfo => _localizedStrings['profilePersonalInfo'] ?? '';
  String get profileRestaurantDetail => _localizedStrings['profileRestaurantDetail'] ?? '';
  String get profileNotifications => _localizedStrings['profileNotifications'] ?? '';
  String get profileAbout => _localizedStrings['profileAbout'] ?? '';
  String get cartSubtotal => _localizedStrings['cartSubtotal'] ?? '';
  String get cartDeliveryFee => _localizedStrings['cartDeliveryFee'] ?? '';
  String get cartTotal => _localizedStrings['cartTotal'] ?? '';
  String get checkoutFullName => _localizedStrings['checkoutFullName'] ?? '';
  String get checkoutPhoneNumber =>
      _localizedStrings['checkoutPhoneNumber'] ?? '';
  String get checkoutNotAvailable =>
      _localizedStrings['checkoutNotAvailable'] ?? '';
  String get checkoutAddressNotAvailable =>
      _localizedStrings['checkoutAddressNotAvailable'] ?? '';
  String get checkoutUpi => _localizedStrings['checkoutUpi'] ?? '';
  String get checkoutUpiDesc => _localizedStrings['checkoutUpiDesc'] ?? '';
  String get checkoutCod => _localizedStrings['checkoutCod'] ?? '';
  String get checkoutCodDesc => _localizedStrings['checkoutCodDesc'] ?? '';
  String get checkoutUpiSelectedNote =>
      _localizedStrings['checkoutUpiSelectedNote'] ?? '';
  String get checkoutCodSelectedNote =>
      _localizedStrings['checkoutCodSelectedNote'] ?? '';
  String get checkoutTotalAmount =>
      _localizedStrings['checkoutTotalAmount'] ?? '';
  String get checkoutNext => _localizedStrings['checkoutNext'] ?? '';
  String get checkoutPlaceOrderNow =>
      _localizedStrings['checkoutPlaceOrderNow'] ?? '';
  String get checkoutPlacingOrder =>
      _localizedStrings['checkoutPlacingOrder'] ?? '';
  String get checkoutAddressLabel =>
      _localizedStrings['checkoutAddressLabel'] ?? '';
  String get orderItemsLabel => _localizedStrings['orderItemsLabel'] ?? '';
  String get orderDetailTitle => _localizedStrings['orderDetailTitle'] ?? '';
  String get orderDetailQuantityPrefix =>
      _localizedStrings['orderDetailQuantityPrefix'] ?? '';
  String get orderDetailDeliveryAddress =>
      _localizedStrings['orderDetailDeliveryAddress'] ?? '';
  String get orderDetailTotalAmount =>
      _localizedStrings['orderDetailTotalAmount'] ?? '';
  String get orderDetailReorder => _localizedStrings['orderDetailReorder'] ?? '';
  String get orderDetailNoItems => _localizedStrings['orderDetailNoItems'] ?? '';
  String get adminUsers => _localizedStrings['adminUsers'] ?? '';
  String get adminPanelTitle => _localizedStrings['adminPanelTitle'] ?? '';
  String get adminPanelSubtitle => _localizedStrings['adminPanelSubtitle'] ?? '';
  String get adminMenu => _localizedStrings['adminMenu'] ?? '';
  String get menuManagementTitle => _localizedStrings['menuManagementTitle'] ?? '';
  String get menuAddItem => _localizedStrings['menuAddItem'] ?? '';
  String get menuEditItem => _localizedStrings['menuEditItem'] ?? '';
  String get menuDeleteItemTitle => _localizedStrings['menuDeleteItemTitle'] ?? '';
  String get menuDeleteItemMessage => _localizedStrings['menuDeleteItemMessage'] ?? '';
  String get menuGenerateWithAi => _localizedStrings['menuGenerateWithAi'] ?? '';
  String get menuEmptyTitle => _localizedStrings['menuEmptyTitle'] ?? '';
  String get menuEmptySubtitle => _localizedStrings['menuEmptySubtitle'] ?? '';
  String get menuFoodName => _localizedStrings['menuFoodName'] ?? '';
  String get menuFoodCategory => _localizedStrings['menuFoodCategory'] ?? '';
  String get menuCost => _localizedStrings['menuCost'] ?? '';
  String get menuImageUrl => _localizedStrings['menuImageUrl'] ?? '';
  String get menuDescription => _localizedStrings['menuDescription'] ?? '';
  String get menuIsAvailable => _localizedStrings['menuIsAvailable'] ?? '';
  String get menuSave => _localizedStrings['menuSave'] ?? '';
  String get menuCancel => _localizedStrings['menuCancel'] ?? '';
  String get menuDelete => _localizedStrings['menuDelete'] ?? '';
  String get menuFieldRequired => _localizedStrings['menuFieldRequired'] ?? '';

  String translate(String key) {
    return _localizedStrings[key] ?? key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    // Include all your supported language codes here
    return ['en', 'hi', 'ta'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    AppLocalizations localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
