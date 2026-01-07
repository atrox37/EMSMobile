import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'EMS IoT'**
  String get appTitle;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @captcha.
  ///
  /// In en, this message translates to:
  /// **'Captcha'**
  String get captcha;

  /// No description provided for @agreeToTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms of Service and Privacy Policy'**
  String get agreeToTerms;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @devices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devices;

  /// No description provided for @deviceDetail.
  ///
  /// In en, this message translates to:
  /// **'Device Detail'**
  String get deviceDetail;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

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

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @signal.
  ///
  /// In en, this message translates to:
  /// **'Signal'**
  String get signal;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @empty.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get empty;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @loginSuccess.
  ///
  /// In en, this message translates to:
  /// **'Login success'**
  String get loginSuccess;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed'**
  String get loginFailed;

  /// No description provided for @tokenSaved.
  ///
  /// In en, this message translates to:
  /// **'Token saved'**
  String get tokenSaved;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @station.
  ///
  /// In en, this message translates to:
  /// **'Station'**
  String get station;

  /// No description provided for @warning.
  ///
  /// In en, this message translates to:
  /// **'Alarm'**
  String get warning;

  /// No description provided for @todaySavings.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Savings'**
  String get todaySavings;

  /// No description provided for @totalSavings.
  ///
  /// In en, this message translates to:
  /// **'Total Savings'**
  String get totalSavings;

  /// No description provided for @stationStatus.
  ///
  /// In en, this message translates to:
  /// **'Station Status'**
  String get stationStatus;

  /// No description provided for @normal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get normal;

  /// No description provided for @fault.
  ///
  /// In en, this message translates to:
  /// **'Fault'**
  String get fault;

  /// No description provided for @alarm.
  ///
  /// In en, this message translates to:
  /// **'Alarm'**
  String get alarm;

  /// No description provided for @pvPower.
  ///
  /// In en, this message translates to:
  /// **'PV Power'**
  String get pvPower;

  /// No description provided for @storagePower.
  ///
  /// In en, this message translates to:
  /// **'Storage Power'**
  String get storagePower;

  /// No description provided for @todayCharge.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Charge'**
  String get todayCharge;

  /// No description provided for @todayDischarge.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Discharge'**
  String get todayDischarge;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get level;

  /// No description provided for @device.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get device;

  /// No description provided for @keyword.
  ///
  /// In en, this message translates to:
  /// **'Keyword'**
  String get keyword;

  /// No description provided for @severe.
  ///
  /// In en, this message translates to:
  /// **'Severe'**
  String get severe;

  /// No description provided for @warningLevel.
  ///
  /// In en, this message translates to:
  /// **'Alarm'**
  String get warningLevel;

  /// No description provided for @normalLevel.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get normalLevel;

  /// No description provided for @userInfo.
  ///
  /// In en, this message translates to:
  /// **'User Info'**
  String get userInfo;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @introduction.
  ///
  /// In en, this message translates to:
  /// **'Introduction'**
  String get introduction;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @stationNameOrDeviceSN.
  ///
  /// In en, this message translates to:
  /// **'Station name'**
  String get stationNameOrDeviceSN;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @followed.
  ///
  /// In en, this message translates to:
  /// **'Followed'**
  String get followed;

  /// No description provided for @comprehensiveSort.
  ///
  /// In en, this message translates to:
  /// **'Comprehensive Sort'**
  String get comprehensiveSort;

  /// No description provided for @dailyGeneration.
  ///
  /// In en, this message translates to:
  /// **'Daily Generation'**
  String get dailyGeneration;

  /// No description provided for @realTimePower.
  ///
  /// In en, this message translates to:
  /// **'Real-time Power'**
  String get realTimePower;

  /// No description provided for @todayGeneration.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Generation'**
  String get todayGeneration;

  /// No description provided for @installedCapacity.
  ///
  /// In en, this message translates to:
  /// **'Installed Capacity'**
  String get installedCapacity;

  /// No description provided for @stationDetail.
  ///
  /// In en, this message translates to:
  /// **'Station Detail'**
  String get stationDetail;

  /// No description provided for @basicInfo.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get basicInfo;

  /// No description provided for @stationName.
  ///
  /// In en, this message translates to:
  /// **'Station Name'**
  String get stationName;

  /// No description provided for @stationType.
  ///
  /// In en, this message translates to:
  /// **'Station Type'**
  String get stationType;

  /// No description provided for @storageInstalledCapacity.
  ///
  /// In en, this message translates to:
  /// **'Storage Installed Capacity'**
  String get storageInstalledCapacity;

  /// No description provided for @countryRegion.
  ///
  /// In en, this message translates to:
  /// **'Country (Region)'**
  String get countryRegion;

  /// No description provided for @timezone.
  ///
  /// In en, this message translates to:
  /// **'Timezone'**
  String get timezone;

  /// No description provided for @stationAddress.
  ///
  /// In en, this message translates to:
  /// **'Station Address'**
  String get stationAddress;

  /// No description provided for @organizationName.
  ///
  /// In en, this message translates to:
  /// **'Organization Name'**
  String get organizationName;

  /// No description provided for @gridConnectionType.
  ///
  /// In en, this message translates to:
  /// **'Grid Connection Type'**
  String get gridConnectionType;

  /// No description provided for @gridConnectionTime.
  ///
  /// In en, this message translates to:
  /// **'Grid Connection Time'**
  String get gridConnectionTime;

  /// No description provided for @constructionTime.
  ///
  /// In en, this message translates to:
  /// **'Construction Time'**
  String get constructionTime;

  /// No description provided for @accessTime.
  ///
  /// In en, this message translates to:
  /// **'Access Time'**
  String get accessTime;

  /// No description provided for @ownerInfo.
  ///
  /// In en, this message translates to:
  /// **'Owner Information'**
  String get ownerInfo;

  /// No description provided for @ownerPhone.
  ///
  /// In en, this message translates to:
  /// **'Owner Phone'**
  String get ownerPhone;

  /// No description provided for @userName.
  ///
  /// In en, this message translates to:
  /// **'User Name'**
  String get userName;

  /// No description provided for @otherInfo.
  ///
  /// In en, this message translates to:
  /// **'Other Information'**
  String get otherInfo;

  /// No description provided for @dealerInstallerOrgCode.
  ///
  /// In en, this message translates to:
  /// **'Dealer/Installer Organization Code'**
  String get dealerInstallerOrgCode;

  /// No description provided for @installerUserName.
  ///
  /// In en, this message translates to:
  /// **'Installer User Name'**
  String get installerUserName;

  /// No description provided for @installerPhone.
  ///
  /// In en, this message translates to:
  /// **'Installer Phone Number'**
  String get installerPhone;

  /// No description provided for @shippingZipCode.
  ///
  /// In en, this message translates to:
  /// **'Shipping Zip Code'**
  String get shippingZipCode;

  /// No description provided for @shippingAddress.
  ///
  /// In en, this message translates to:
  /// **'Shipping Address'**
  String get shippingAddress;

  /// No description provided for @remarks1.
  ///
  /// In en, this message translates to:
  /// **'Remarks 1'**
  String get remarks1;

  /// No description provided for @realTimeWarnings.
  ///
  /// In en, this message translates to:
  /// **'Real Time Warnings'**
  String get realTimeWarnings;

  /// No description provided for @deviceType.
  ///
  /// In en, this message translates to:
  /// **'Device Type'**
  String get deviceType;

  /// No description provided for @yesterdayRevenue.
  ///
  /// In en, this message translates to:
  /// **'Yesterday\'s Revenue'**
  String get yesterdayRevenue;

  /// No description provided for @monthlyRevenue.
  ///
  /// In en, this message translates to:
  /// **'Monthly Revenue'**
  String get monthlyRevenue;

  /// No description provided for @cumulativeRevenue.
  ///
  /// In en, this message translates to:
  /// **'Cumulative Revenue'**
  String get cumulativeRevenue;

  /// No description provided for @updatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated at'**
  String get updatedAt;

  /// No description provided for @curveAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Curve Analysis'**
  String get curveAnalysis;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @chargeAmount.
  ///
  /// In en, this message translates to:
  /// **'Charge Amount'**
  String get chargeAmount;

  /// No description provided for @dischargeAmount.
  ///
  /// In en, this message translates to:
  /// **'Discharge Amount'**
  String get dischargeAmount;

  /// No description provided for @energyStorageActivePower.
  ///
  /// In en, this message translates to:
  /// **'Energy Storage Active Power'**
  String get energyStorageActivePower;

  /// No description provided for @gridPower.
  ///
  /// In en, this message translates to:
  /// **'Grid Power'**
  String get gridPower;

  /// No description provided for @loadPower.
  ///
  /// In en, this message translates to:
  /// **'Load Power'**
  String get loadPower;

  /// No description provided for @soc.
  ///
  /// In en, this message translates to:
  /// **'SOC'**
  String get soc;

  /// No description provided for @usageStatement.
  ///
  /// In en, this message translates to:
  /// **'Usage Statement'**
  String get usageStatement;

  /// No description provided for @appShare.
  ///
  /// In en, this message translates to:
  /// **'App Share'**
  String get appShare;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
