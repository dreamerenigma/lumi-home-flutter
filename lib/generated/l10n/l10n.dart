// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `LumiHome`
  String get appName {
    return Intl.message('LumiHome', name: 'appName', desc: '', args: []);
  }

  /// `Create in`
  String get createIn {
    return Intl.message('Create in', name: 'createIn', desc: '', args: []);
  }

  /// `Home`
  String get home {
    return Intl.message('Home', name: 'home', desc: '', args: []);
  }

  /// `Journal`
  String get journals {
    return Intl.message('Journal', name: 'journals', desc: '', args: []);
  }

  /// `Add`
  String get add {
    return Intl.message('Add', name: 'add', desc: '', args: []);
  }

  /// `Plant`
  String get plants {
    return Intl.message('Plant', name: 'plants', desc: '', args: []);
  }

  /// `Profile`
  String get profile {
    return Intl.message('Profile', name: 'profile', desc: '', args: []);
  }

  /// `No Data Found!`
  String get noDataFound {
    return Intl.message(
      'No Data Found!',
      name: 'noDataFound',
      desc: '',
      args: [],
    );
  }

  /// `Something went wrong.`
  String get wentWrong {
    return Intl.message(
      'Something went wrong.',
      name: 'wentWrong',
      desc: '',
      args: [],
    );
  }

  /// `The phone number you entered is not a valid number in your country. Make sure you enter a phone number that is linked to an active SIM card. We do not support landline or VoIP numbers.`
  String get enteredNotValidNumber {
    return Intl.message(
      'The phone number you entered is not a valid number in your country. Make sure you enter a phone number that is linked to an active SIM card. We do not support landline or VoIP numbers.',
      name: 'enteredNotValidNumber',
      desc: '',
      args: [],
    );
  }

  /// `Please return to the previous screen and enter a valid number in full international format:`
  String get returnPreviousScreen {
    return Intl.message(
      'Please return to the previous screen and enter a valid number in full international format:',
      name: 'returnPreviousScreen',
      desc: '',
      args: [],
    );
  }

  /// `Select a country from the list of suggested countries. This will automatically fill in the country code.`
  String get listSuggestedCountries {
    return Intl.message(
      'Select a country from the list of suggested countries. This will automatically fill in the country code.',
      name: 'listSuggestedCountries',
      desc: '',
      args: [],
    );
  }

  /// `Enter your phone number. Do not enter 0 before the phone number.`
  String get doNotEnterZero {
    return Intl.message(
      'Enter your phone number. Do not enter 0 before the phone number.',
      name: 'doNotEnterZero',
      desc: '',
      args: [],
    );
  }

  /// `For example, the correct phone number for Russia is +7 (926) 456-78-90.`
  String get correctPhoneNumYourCountry {
    return Intl.message(
      'For example, the correct phone number for Russia is +7 (926) 456-78-90.',
      name: 'correctPhoneNumYourCountry',
      desc: '',
      args: [],
    );
  }

  /// `For more detailed information, please read our `
  String get moreDetailedInfo {
    return Intl.message(
      'For more detailed information, please read our ',
      name: 'moreDetailedInfo',
      desc: '',
      args: [],
    );
  }

  /// `article in FAQ`
  String get articleFaq {
    return Intl.message(
      'article in FAQ',
      name: 'articleFaq',
      desc: '',
      args: [],
    );
  }

  /// `There is no answer to my question here`
  String get thereNoAnswerMyQuestion {
    return Intl.message(
      'There is no answer to my question here',
      name: 'thereNoAnswerMyQuestion',
      desc: '',
      args: [],
    );
  }

  /// `Connecting...`
  String get connected {
    return Intl.message('Connecting...', name: 'connected', desc: '', args: []);
  }

  /// `Problem detected`
  String get problemDetected {
    return Intl.message(
      'Problem detected',
      name: 'problemDetected',
      desc: '',
      args: [],
    );
  }

  /// `Back`
  String get back {
    return Intl.message('Back', name: 'back', desc: '', args: []);
  }

  /// `Clear`
  String get clear {
    return Intl.message('Clear', name: 'clear', desc: '', args: []);
  }

  /// `Select language`
  String get selectLanguage {
    return Intl.message(
      'Select language',
      name: 'selectLanguage',
      desc: '',
      args: [],
    );
  }

  /// `Languages`
  String get languages {
    return Intl.message('Languages', name: 'languages', desc: '', args: []);
  }

  /// `Afrikaans`
  String get africanLanguage {
    return Intl.message(
      'Afrikaans',
      name: 'africanLanguage',
      desc: '',
      args: [],
    );
  }

  /// `Arab`
  String get arabianLanguage {
    return Intl.message('Arab', name: 'arabianLanguage', desc: '', args: []);
  }

  /// `Bulgarian`
  String get bulgarianLanguage {
    return Intl.message(
      'Bulgarian',
      name: 'bulgarianLanguage',
      desc: '',
      args: [],
    );
  }

  /// `Bengal`
  String get bengalianLanguage {
    return Intl.message(
      'Bengal',
      name: 'bengalianLanguage',
      desc: '',
      args: [],
    );
  }

  /// `Catalan`
  String get catalianLanguage {
    return Intl.message(
      'Catalan',
      name: 'catalianLanguage',
      desc: '',
      args: [],
    );
  }

  /// `Czech`
  String get czechLanguage {
    return Intl.message('Czech', name: 'czechLanguage', desc: '', args: []);
  }

  /// `Danish`
  String get danianLanguage {
    return Intl.message('Danish', name: 'danianLanguage', desc: '', args: []);
  }

  /// `Greek`
  String get greekLanguage {
    return Intl.message('Greek', name: 'greekLanguage', desc: '', args: []);
  }

  /// `Russian`
  String get russianLanguage {
    return Intl.message('Russian', name: 'russianLanguage', desc: '', args: []);
  }

  /// `English`
  String get englishLanguage {
    return Intl.message('English', name: 'englishLanguage', desc: '', args: []);
  }

  /// `Spanish`
  String get spanishLanguage {
    return Intl.message('Spanish', name: 'spanishLanguage', desc: '', args: []);
  }

  /// `German`
  String get deutschLanguage {
    return Intl.message('German', name: 'deutschLanguage', desc: '', args: []);
  }

  /// `French`
  String get frenchLanguage {
    return Intl.message('French', name: 'frenchLanguage', desc: '', args: []);
  }

  /// `Italian`
  String get italianLanguage {
    return Intl.message('Italian', name: 'italianLanguage', desc: '', args: []);
  }

  /// `Portuguese`
  String get portugueseLanguage {
    return Intl.message(
      'Portuguese',
      name: 'portugueseLanguage',
      desc: '',
      args: [],
    );
  }

  /// `Select theme`
  String get selectTheme {
    return Intl.message(
      'Select theme',
      name: 'selectTheme',
      desc: '',
      args: [],
    );
  }

  /// `Default`
  String get system {
    return Intl.message('Default', name: 'system', desc: '', args: []);
  }

  /// `Light`
  String get light {
    return Intl.message('Light', name: 'light', desc: '', args: []);
  }

  /// `Dark`
  String get dark {
    return Intl.message('Dark', name: 'dark', desc: '', args: []);
  }

  /// `Blue`
  String get blueColor {
    return Intl.message('Blue', name: 'blueColor', desc: '', args: []);
  }

  /// `Red`
  String get redColor {
    return Intl.message('Red', name: 'redColor', desc: '', args: []);
  }

  /// `Green`
  String get greenColor {
    return Intl.message('Green', name: 'greenColor', desc: '', args: []);
  }

  /// `Orange`
  String get orangeColor {
    return Intl.message('Orange', name: 'orangeColor', desc: '', args: []);
  }

  /// `Select color scheme`
  String get selectColorScheme {
    return Intl.message(
      'Select color scheme',
      name: 'selectColorScheme',
      desc: '',
      args: [],
    );
  }

  /// `Light`
  String get lightNotify {
    return Intl.message('Light', name: 'lightNotify', desc: '', args: []);
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `OK`
  String get ok {
    return Intl.message('OK', name: 'ok', desc: '', args: []);
  }

  /// `Font size`
  String get fontSize {
    return Intl.message('Font size', name: 'fontSize', desc: '', args: []);
  }

  /// `Select font`
  String get selectFont {
    return Intl.message('Select font', name: 'selectFont', desc: '', args: []);
  }

  /// `Small`
  String get small {
    return Intl.message('Small', name: 'small', desc: '', args: []);
  }

  /// `Average`
  String get average {
    return Intl.message('Average', name: 'average', desc: '', args: []);
  }

  /// `Big`
  String get big {
    return Intl.message('Big', name: 'big', desc: '', args: []);
  }

  /// `No Internet Connection`
  String get noInternetConnection {
    return Intl.message(
      'No Internet Connection',
      name: 'noInternetConnection',
      desc: '',
      args: [],
    );
  }

  /// `Please check your internet settings and try again.`
  String get checkInternetSettings {
    return Intl.message(
      'Please check your internet settings and try again.',
      name: 'checkInternetSettings',
      desc: '',
      args: [],
    );
  }

  /// `Load more`
  String get loadMore {
    return Intl.message('Load more', name: 'loadMore', desc: '', args: []);
  }

  /// `Password confirmation is required.`
  String get passwordConfirmationRequired {
    return Intl.message(
      'Password confirmation is required.',
      name: 'passwordConfirmationRequired',
      desc: '',
      args: [],
    );
  }

  /// `Invalid email address.`
  String get invalidEmailAddress {
    return Intl.message(
      'Invalid email address.',
      name: 'invalidEmailAddress',
      desc: '',
      args: [],
    );
  }

  /// `Password is required.`
  String get passwordIsRequired {
    return Intl.message(
      'Password is required.',
      name: 'passwordIsRequired',
      desc: '',
      args: [],
    );
  }

  /// `Password must be at least 6 characters long.`
  String get passwordLeastSixCharactersLong {
    return Intl.message(
      'Password must be at least 6 characters long.',
      name: 'passwordLeastSixCharactersLong',
      desc: '',
      args: [],
    );
  }

  /// `Password must contain at least one uppercase letter.`
  String get passwordLeastOneUppercaseLetter {
    return Intl.message(
      'Password must contain at least one uppercase letter.',
      name: 'passwordLeastOneUppercaseLetter',
      desc: '',
      args: [],
    );
  }

  /// `Password must contain at least one number.`
  String get passwordLeastOneNumber {
    return Intl.message(
      'Password must contain at least one number.',
      name: 'passwordLeastOneNumber',
      desc: '',
      args: [],
    );
  }

  /// `Password must contain at least one special character.`
  String get passwordLeastOneSpecialCharacter {
    return Intl.message(
      'Password must contain at least one special character.',
      name: 'passwordLeastOneSpecialCharacter',
      desc: '',
      args: [],
    );
  }

  /// `Passwords do not match.`
  String get passwordsDoNotMatch {
    return Intl.message(
      'Passwords do not match.',
      name: 'passwordsDoNotMatch',
      desc: '',
      args: [],
    );
  }

  /// `Phone number is required.`
  String get phoneNumberIsRequired {
    return Intl.message(
      'Phone number is required.',
      name: 'phoneNumberIsRequired',
      desc: '',
      args: [],
    );
  }

  /// `Invalid phone number format (10 digits required).`
  String get invalidPhoneNumberFormat {
    return Intl.message(
      'Invalid phone number format (10 digits required).',
      name: 'invalidPhoneNumberFormat',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'es'),
      Locale.fromSubtags(languageCode: 'ru'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
