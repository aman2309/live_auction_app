import 'package:flutter/material.dart';
import 'l10n.dart';

class AppLocalizations {
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    _AppLocalizationsDelegate(),
    DefaultMaterialLocalizations.delegate,
    DefaultWidgetsLocalizations.delegate,
  ];

  static const supportedLocales = L10n.locales;

  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const _localizedValues = {
    'en': {
      'appTitle': 'Live Auction',
      'login': 'Login',
      'register': 'Register',
      'email': 'Email',
      'password': 'Password',
      'forgotPassword': 'Forgot Password?',
      'noAccount': "Don't have an account?",
      'hasAccount': 'Already have an account?',
      'placeBid': 'Place Bid',
      'currentBid': 'Current Bid',
      'timeRemaining': 'Time Remaining',
      'createAuction': 'Create Auction',
      'myAuctions': 'My Auctions',
      'profile': 'Profile',
      'logout': 'Logout',
      'notifications': 'Notifications',
      'noAuctions': 'No auctions available',
      'bidPlaced': 'Bid placed successfully',
      'auctionCreated': 'Auction created successfully',
    },
    'ar': {
      'appTitle': 'المزاد المباشر',
      'login': 'تسجيل الدخول',
      'register': 'إنشاء حساب',
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'forgotPassword': 'نسيت كلمة المرور؟',
      'noAccount': 'ليس لديك حساب؟',
      'hasAccount': 'لديك حساب بالفعل؟',
      'placeBid': 'تقديم عرض',
      'currentBid': 'العرض الحالي',
      'timeRemaining': 'الوقت المتبقي',
      'createAuction': 'إنشاء مزاد',
      'myAuctions': 'مزادي',
      'profile': 'الملف الشخصي',
      'logout': 'تسجيل الخروج',
      'notifications': 'الإشعارات',
      'noAuctions': 'لا توجد مزادات متاحة',
      'bidPlaced': 'تم تقديم العرض بنجاح',
      'auctionCreated': 'تم إنشاء المزاد بنجاح',
    },
  };

  Map<String, String> get _values =>
      _localizedValues[locale.languageCode] ?? _localizedValues['en']!;

  String translate(String key) => _values[key] ?? key;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      L10n.locales.any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
