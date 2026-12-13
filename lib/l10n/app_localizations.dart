import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ur.dart';
import 'app_localizations_zh.dart';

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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
    Locale('mr'),
    Locale('pt'),
    Locale('ur'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'13-Months Calendar'**
  String get appTitle;

  /// No description provided for @appSubtitleShort.
  ///
  /// In en, this message translates to:
  /// **'13 × 28 Cycle'**
  String get appSubtitleShort;

  /// No description provided for @homeHeading.
  ///
  /// In en, this message translates to:
  /// **'Cotsworth 13-Months Calendar'**
  String get homeHeading;

  /// No description provided for @homeSubheading.
  ///
  /// In en, this message translates to:
  /// **'12 Months + Sol · 28-Day Fixed & Lunar Cycle Aligned'**
  String get homeSubheading;

  /// No description provided for @monthJan.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get monthJan;

  /// No description provided for @monthFeb.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get monthFeb;

  /// No description provided for @monthMar.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get monthMar;

  /// No description provided for @monthApr.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get monthApr;

  /// No description provided for @monthMay.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get monthMay;

  /// No description provided for @monthJun.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get monthJun;

  /// No description provided for @monthSol.
  ///
  /// In en, this message translates to:
  /// **'Sol'**
  String get monthSol;

  /// No description provided for @monthJul.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get monthJul;

  /// No description provided for @monthAug.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get monthAug;

  /// No description provided for @monthSep.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get monthSep;

  /// No description provided for @monthOct.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get monthOct;

  /// No description provided for @monthNov.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get monthNov;

  /// No description provided for @monthDec.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get monthDec;

  /// No description provided for @monthJanShort.
  ///
  /// In en, this message translates to:
  /// **'Jan'**
  String get monthJanShort;

  /// No description provided for @monthFebShort.
  ///
  /// In en, this message translates to:
  /// **'Feb'**
  String get monthFebShort;

  /// No description provided for @monthMarShort.
  ///
  /// In en, this message translates to:
  /// **'Mar'**
  String get monthMarShort;

  /// No description provided for @monthAprShort.
  ///
  /// In en, this message translates to:
  /// **'Apr'**
  String get monthAprShort;

  /// No description provided for @monthMayShort.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get monthMayShort;

  /// No description provided for @monthJunShort.
  ///
  /// In en, this message translates to:
  /// **'Jun'**
  String get monthJunShort;

  /// No description provided for @monthSolShort.
  ///
  /// In en, this message translates to:
  /// **'Sol'**
  String get monthSolShort;

  /// No description provided for @monthJulShort.
  ///
  /// In en, this message translates to:
  /// **'Jul'**
  String get monthJulShort;

  /// No description provided for @monthAugShort.
  ///
  /// In en, this message translates to:
  /// **'Aug'**
  String get monthAugShort;

  /// No description provided for @monthSepShort.
  ///
  /// In en, this message translates to:
  /// **'Sep'**
  String get monthSepShort;

  /// No description provided for @monthOctShort.
  ///
  /// In en, this message translates to:
  /// **'Oct'**
  String get monthOctShort;

  /// No description provided for @monthNovShort.
  ///
  /// In en, this message translates to:
  /// **'Nov'**
  String get monthNovShort;

  /// No description provided for @monthDecShort.
  ///
  /// In en, this message translates to:
  /// **'Dec'**
  String get monthDecShort;

  /// No description provided for @yearDay.
  ///
  /// In en, this message translates to:
  /// **'Year Day'**
  String get yearDay;

  /// No description provided for @leapDay.
  ///
  /// In en, this message translates to:
  /// **'Leap Day'**
  String get leapDay;

  /// No description provided for @intercalaryNoWeekday.
  ///
  /// In en, this message translates to:
  /// **'Intercalary Day • Outside 7-day week'**
  String get intercalaryNoWeekday;

  /// No description provided for @blankDay.
  ///
  /// In en, this message translates to:
  /// **'Blank Day'**
  String get blankDay;

  /// No description provided for @weekdaySunShort.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekdaySunShort;

  /// No description provided for @weekdayMonShort.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayMonShort;

  /// No description provided for @weekdayTueShort.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayTueShort;

  /// No description provided for @weekdayWedShort.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayWedShort;

  /// No description provided for @weekdayThuShort.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayThuShort;

  /// No description provided for @weekdayFriShort.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayFriShort;

  /// No description provided for @weekdaySatShort.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdaySatShort;

  /// No description provided for @weekdaySunFull.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get weekdaySunFull;

  /// No description provided for @weekdayMonFull.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get weekdayMonFull;

  /// No description provided for @weekdayTueFull.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get weekdayTueFull;

  /// No description provided for @weekdayWedFull.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get weekdayWedFull;

  /// No description provided for @weekdayThuFull.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get weekdayThuFull;

  /// No description provided for @weekdayFriFull.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get weekdayFriFull;

  /// No description provided for @weekdaySatFull.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get weekdaySatFull;

  /// No description provided for @weekdaySunInitial.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get weekdaySunInitial;

  /// No description provided for @weekdayMonInitial.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get weekdayMonInitial;

  /// No description provided for @weekdayTueInitial.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get weekdayTueInitial;

  /// No description provided for @weekdayWedInitial.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get weekdayWedInitial;

  /// No description provided for @weekdayThuInitial.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get weekdayThuInitial;

  /// No description provided for @weekdayFriInitial.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get weekdayFriInitial;

  /// No description provided for @weekdaySatInitial.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get weekdaySatInitial;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navConverter.
  ///
  /// In en, this message translates to:
  /// **'Converter'**
  String get navConverter;

  /// No description provided for @navYearOverview.
  ///
  /// In en, this message translates to:
  /// **'Year Overview'**
  String get navYearOverview;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @actionToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get actionToday;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get actionDismiss;

  /// No description provided for @themeSwitchToLight.
  ///
  /// In en, this message translates to:
  /// **'Switch to Light Mode'**
  String get themeSwitchToLight;

  /// No description provided for @themeSwitchToDark.
  ///
  /// In en, this message translates to:
  /// **'Switch to Dark Mode'**
  String get themeSwitchToDark;

  /// No description provided for @themeLightLabel.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get themeLightLabel;

  /// No description provided for @themeDarkLabel.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get themeDarkLabel;

  /// No description provided for @motionOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Motion On'**
  String get motionOnLabel;

  /// No description provided for @motionOffLabel.
  ///
  /// In en, this message translates to:
  /// **'Motion Off'**
  String get motionOffLabel;

  /// No description provided for @motionReduceLabel.
  ///
  /// In en, this message translates to:
  /// **'Reduce Motion'**
  String get motionReduceLabel;

  /// No description provided for @motionEnableTooltip.
  ///
  /// In en, this message translates to:
  /// **'Enable Animations'**
  String get motionEnableTooltip;

  /// No description provided for @navMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Navigation Menu'**
  String get navMenuTooltip;

  /// No description provided for @profileAndAccount.
  ///
  /// In en, this message translates to:
  /// **'Profile & Account'**
  String get profileAndAccount;

  /// No description provided for @monthNumberOf13.
  ///
  /// In en, this message translates to:
  /// **'Month {number} of 13'**
  String monthNumberOf13(String number);

  /// No description provided for @gregorianLabel.
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get gregorianLabel;

  /// No description provided for @pickCotsworthMonth.
  ///
  /// In en, this message translates to:
  /// **'Select Cotsworth Month'**
  String get pickCotsworthMonth;

  /// No description provided for @prevMonthTooltip.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get prevMonthTooltip;

  /// No description provided for @nextMonthTooltip.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonthTooltip;

  /// No description provided for @prevYearTooltip.
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get prevYearTooltip;

  /// No description provided for @nextYearTooltip.
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get nextYearTooltip;

  /// No description provided for @leapYearBadge.
  ///
  /// In en, this message translates to:
  /// **'Leap Year'**
  String get leapYearBadge;

  /// No description provided for @dayDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Date & 28-Day Cycle Details'**
  String get dayDetailsTitle;

  /// No description provided for @cotsworthDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Cotsworth Date'**
  String get cotsworthDateLabel;

  /// No description provided for @gregorianEquivalentLabel.
  ///
  /// In en, this message translates to:
  /// **'Gregorian Equivalent'**
  String get gregorianEquivalentLabel;

  /// No description provided for @yearProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'YEAR PROGRESS'**
  String get yearProgressLabel;

  /// No description provided for @dayOfYearLabel.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of {total}'**
  String dayOfYearLabel(String day, String total);

  /// No description provided for @copyBothButton.
  ///
  /// In en, this message translates to:
  /// **'Copy Both'**
  String get copyBothButton;

  /// No description provided for @copiedBothDatesSnack.
  ///
  /// In en, this message translates to:
  /// **'Copied both dates'**
  String get copiedBothDatesSnack;

  /// No description provided for @copiedToClipboardSnack.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboardSnack;

  /// No description provided for @openInConverter.
  ///
  /// In en, this message translates to:
  /// **'Open in Converter'**
  String get openInConverter;

  /// No description provided for @actualCalendarDateHeader.
  ///
  /// In en, this message translates to:
  /// **'Actual Calendar Date'**
  String get actualCalendarDateHeader;

  /// No description provided for @fixedCalendarDateHeader.
  ///
  /// In en, this message translates to:
  /// **'13-Months Calendar Date'**
  String get fixedCalendarDateHeader;

  /// No description provided for @fullMoonBadge.
  ///
  /// In en, this message translates to:
  /// **'Full Moon · Purnima'**
  String get fullMoonBadge;

  /// No description provided for @fullMoonHighlightSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Illuminated {percent}% · Peak Lunar Cycle'**
  String fullMoonHighlightSubtitle(String percent);

  /// No description provided for @cycleWeek1Title.
  ///
  /// In en, this message translates to:
  /// **'New Moon · Renewal'**
  String get cycleWeek1Title;

  /// No description provided for @cycleWeek2Title.
  ///
  /// In en, this message translates to:
  /// **'Waxing · Rising'**
  String get cycleWeek2Title;

  /// No description provided for @cycleWeek3Title.
  ///
  /// In en, this message translates to:
  /// **'Full Moon · Peak'**
  String get cycleWeek3Title;

  /// No description provided for @cycleWeek4Title.
  ///
  /// In en, this message translates to:
  /// **'Waning · Reflection'**
  String get cycleWeek4Title;

  /// No description provided for @cycleIntercalaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Outside 28-day cycle · Global holiday'**
  String get cycleIntercalaryLabel;

  /// No description provided for @liveLocalSkyNight.
  ///
  /// In en, this message translates to:
  /// **'LIVE LOCAL SKY · NIGHT'**
  String get liveLocalSkyNight;

  /// No description provided for @selectedDayLunarTitle.
  ///
  /// In en, this message translates to:
  /// **'SELECTED DAY LUNAR CYCLE'**
  String get selectedDayLunarTitle;

  /// No description provided for @illuminationPct.
  ///
  /// In en, this message translates to:
  /// **'{percent}% illuminated'**
  String illuminationPct(String percent);

  /// No description provided for @pctLit.
  ///
  /// In en, this message translates to:
  /// **'{percent}% lit'**
  String pctLit(String percent);

  /// No description provided for @sunsetAt.
  ///
  /// In en, this message translates to:
  /// **'Sunset {time}'**
  String sunsetAt(String time);

  /// No description provided for @sunriseAt.
  ///
  /// In en, this message translates to:
  /// **'Sunrise {time}'**
  String sunriseAt(String time);

  /// No description provided for @moonAltDeg.
  ///
  /// In en, this message translates to:
  /// **'Alt {deg}°'**
  String moonAltDeg(String deg);

  /// No description provided for @defaultSkyHint.
  ///
  /// In en, this message translates to:
  /// **'Default Sky · Tap to enable GPS'**
  String get defaultSkyHint;

  /// No description provided for @syncingLabel.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get syncingLabel;

  /// No description provided for @enableLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Enable Location'**
  String get enableLocationLabel;

  /// No description provided for @refreshSkyLabel.
  ///
  /// In en, this message translates to:
  /// **'Refresh Sky'**
  String get refreshSkyLabel;

  /// No description provided for @autoSolarOn.
  ///
  /// In en, this message translates to:
  /// **'Auto Solar: On'**
  String get autoSolarOn;

  /// No description provided for @autoSolarOff.
  ///
  /// In en, this message translates to:
  /// **'Auto Solar: Off'**
  String get autoSolarOff;

  /// No description provided for @converterTitle.
  ///
  /// In en, this message translates to:
  /// **'Gregorian ↔ Cotsworth Converter'**
  String get converterTitle;

  /// No description provided for @converterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Instant bidirectional conversion with leap-year validation'**
  String get converterSubtitle;

  /// No description provided for @dirGregToCots.
  ///
  /// In en, this message translates to:
  /// **'Gregorian → Cotsworth'**
  String get dirGregToCots;

  /// No description provided for @dirCotsToGreg.
  ///
  /// In en, this message translates to:
  /// **'Cotsworth → Gregorian'**
  String get dirCotsToGreg;

  /// No description provided for @swapDirectionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Swap direction'**
  String get swapDirectionTooltip;

  /// No description provided for @gregorianDateFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Gregorian Date (YYYY-MM-DD)'**
  String get gregorianDateFieldLabel;

  /// No description provided for @chooseDateTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pick from calendar'**
  String get chooseDateTooltip;

  /// No description provided for @cotsworthInputHeading.
  ///
  /// In en, this message translates to:
  /// **'COTSWORTH DATE INPUT'**
  String get cotsworthInputHeading;

  /// No description provided for @yearLabel.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get yearLabel;

  /// No description provided for @dayTypeRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get dayTypeRegular;

  /// No description provided for @dayTypeLeapDayNote.
  ///
  /// In en, this message translates to:
  /// **'Leap Day only exists on Gregorian leap years.'**
  String get dayTypeLeapDayNote;

  /// No description provided for @monthLabel.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get monthLabel;

  /// No description provided for @day1To28Label.
  ///
  /// In en, this message translates to:
  /// **'Day (1–28)'**
  String get day1To28Label;

  /// No description provided for @convertedResultHeader.
  ///
  /// In en, this message translates to:
  /// **'CONVERTED RESULT'**
  String get convertedResultHeader;

  /// No description provided for @copyResultButton.
  ///
  /// In en, this message translates to:
  /// **'Copy Result'**
  String get copyResultButton;

  /// No description provided for @viewOnCalendarButton.
  ///
  /// In en, this message translates to:
  /// **'View on Calendar'**
  String get viewOnCalendarButton;

  /// No description provided for @recentConversions.
  ///
  /// In en, this message translates to:
  /// **'Recent Conversions'**
  String get recentConversions;

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearHistory;

  /// No description provided for @errEnterGregDate.
  ///
  /// In en, this message translates to:
  /// **'Enter a Gregorian date in YYYY-MM-DD format.'**
  String get errEnterGregDate;

  /// No description provided for @errInvalidCalendarDate.
  ///
  /// In en, this message translates to:
  /// **'Invalid calendar date (e.g. Feb 29 in a non-leap year).'**
  String get errInvalidCalendarDate;

  /// No description provided for @errDateYearRange.
  ///
  /// In en, this message translates to:
  /// **'Date year must be between 1900 and 2100.'**
  String get errDateYearRange;

  /// No description provided for @errNotLeapYear.
  ///
  /// In en, this message translates to:
  /// **'Year {year} is not a leap year (Leap Day does not exist).'**
  String errNotLeapYear(String year);

  /// No description provided for @errInvalidCotsworthDate.
  ///
  /// In en, this message translates to:
  /// **'Invalid Cotsworth date selection.'**
  String get errInvalidCotsworthDate;

  /// No description provided for @splashPromo.
  ///
  /// In en, this message translates to:
  /// **'13 MONTHS · 28 DAYS · PERPETUAL PRECISION'**
  String get splashPromo;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Natural Lunar & Cycle Synchronized'**
  String get splashTagline;

  /// No description provided for @splashLoading.
  ///
  /// In en, this message translates to:
  /// **'Preparing celestial & 13-month engine...'**
  String get splashLoading;

  /// No description provided for @authSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Cotsworth Calendar'**
  String get authSignInTitle;

  /// No description provided for @authSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'13 Months · 28 Days · Natural Cycle Aligned'**
  String get authSignInSubtitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com or Guest'**
  String get authEmailHint;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Password or guest'**
  String get authPasswordHint;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get authForgotPassword;

  /// No description provided for @authSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authSignInButton;

  /// No description provided for @authSigningInButton.
  ///
  /// In en, this message translates to:
  /// **'Signing In...'**
  String get authSigningInButton;

  /// No description provided for @authCreateAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authCreateAccountButton;

  /// No description provided for @authOrDivider.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get authOrDivider;

  /// No description provided for @authAutoFill.
  ///
  /// In en, this message translates to:
  /// **'Auto-fill'**
  String get authAutoFill;

  /// No description provided for @authContinueGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as Temp Guest'**
  String get authContinueGuest;

  /// No description provided for @authResetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get authResetPasswordTitle;

  /// No description provided for @authResetPasswordDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered email address and Firebase will send a reset link.'**
  String get authResetPasswordDesc;

  /// No description provided for @authSendLinkButton.
  ///
  /// In en, this message translates to:
  /// **'Send Link'**
  String get authSendLinkButton;

  /// No description provided for @authRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get authRequired;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get authInvalidEmail;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sync your 13-month Cotsworth schedule across devices'**
  String get authRegisterSubtitle;

  /// No description provided for @authFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get authFullNameLabel;

  /// No description provided for @authEmailAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get authEmailAddressLabel;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authPasswordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authPasswordsDoNotMatch;

  /// No description provided for @authAlreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authAlreadyHaveAccount;

  /// No description provided for @authCreatingAccount.
  ///
  /// In en, this message translates to:
  /// **'Creating Account...'**
  String get authCreatingAccount;

  /// No description provided for @authSignOutButton.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get authSignOutButton;

  /// No description provided for @dialogLocalGuestStatus.
  ///
  /// In en, this message translates to:
  /// **'Local Temp Guest session'**
  String get dialogLocalGuestStatus;

  /// No description provided for @dialogVerifiedAccount.
  ///
  /// In en, this message translates to:
  /// **'Verified Firebase Email Account'**
  String get dialogVerifiedAccount;

  /// No description provided for @dialogWaitingVerification.
  ///
  /// In en, this message translates to:
  /// **'Waiting for email verification confirmation...'**
  String get dialogWaitingVerification;

  /// No description provided for @dialogEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Email not yet verified'**
  String get dialogEmailNotVerified;

  /// No description provided for @dialogProfileSettingsButton.
  ///
  /// In en, this message translates to:
  /// **'Profile & Account Settings'**
  String get dialogProfileSettingsButton;

  /// No description provided for @dialogSendVerificationEmail.
  ///
  /// In en, this message translates to:
  /// **'Send Verification Email'**
  String get dialogSendVerificationEmail;

  /// No description provided for @dialogResendVerificationEmail.
  ///
  /// In en, this message translates to:
  /// **'Resend Verification Email'**
  String get dialogResendVerificationEmail;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile & Account'**
  String get profileTitle;

  /// No description provided for @profileVerifiedBadge.
  ///
  /// In en, this message translates to:
  /// **'Verified Firebase Account'**
  String get profileVerifiedBadge;

  /// No description provided for @profileVerificationPending.
  ///
  /// In en, this message translates to:
  /// **'Verification Pending'**
  String get profileVerificationPending;

  /// No description provided for @profileWaitingConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation...'**
  String get profileWaitingConfirmation;

  /// No description provided for @profileGuestSession.
  ///
  /// In en, this message translates to:
  /// **'Guest Session'**
  String get profileGuestSession;

  /// No description provided for @profileResendShort.
  ///
  /// In en, this message translates to:
  /// **'Resend Email'**
  String get profileResendShort;

  /// No description provided for @profileEditSection.
  ///
  /// In en, this message translates to:
  /// **'EDIT PROFILE'**
  String get profileEditSection;

  /// No description provided for @profileDisplayNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get profileDisplayNameLabel;

  /// No description provided for @profileAccountEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Email'**
  String get profileAccountEmailLabel;

  /// No description provided for @profileEmailLockedHelper.
  ///
  /// In en, this message translates to:
  /// **'Account email cannot be edited.'**
  String get profileEmailLockedHelper;

  /// No description provided for @profileGuestEditNotice.
  ///
  /// In en, this message translates to:
  /// **'Sign out and register an email account to customize your cloud profile.'**
  String get profileGuestEditNotice;

  /// No description provided for @profileUpdateButton.
  ///
  /// In en, this message translates to:
  /// **'Update Profile'**
  String get profileUpdateButton;

  /// No description provided for @profileSavingButton.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get profileSavingButton;

  /// No description provided for @profileActionsSection.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT ACTIONS'**
  String get profileActionsSection;

  /// No description provided for @profileClearGuestButton.
  ///
  /// In en, this message translates to:
  /// **'Clear Guest Session'**
  String get profileClearGuestButton;

  /// No description provided for @profileDeleteAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Delete Account Permanently'**
  String get profileDeleteAccountButton;

  /// No description provided for @profileDeleteDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account Permanently?'**
  String get profileDeleteDialogTitle;

  /// No description provided for @profileClearGuestDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Guest Session?'**
  String get profileClearGuestDialogTitle;

  /// No description provided for @profileDeleteGuestBody.
  ///
  /// In en, this message translates to:
  /// **'This ends your current temporary Guest session and returns to Sign In.'**
  String get profileDeleteGuestBody;

  /// No description provided for @profileDeleteFirebaseBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your Firebase account and cloud profile. Enter your current password if re-authentication is required.'**
  String get profileDeleteFirebaseBody;

  /// No description provided for @profileDeleteCurrentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Password (optional unless prompted)'**
  String get profileDeleteCurrentPasswordLabel;

  /// No description provided for @profileClearSessionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear Session'**
  String get profileClearSessionConfirm;

  /// No description provided for @profileDeleteForeverConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete Forever'**
  String get profileDeleteForeverConfirm;

  /// No description provided for @settingsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsPageTitle;

  /// No description provided for @settingsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Customize calendar display, lunar sync, localization, and platform preferences.'**
  String get settingsPageSubtitle;

  /// No description provided for @settingsAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account & Cloud Sync'**
  String get settingsAccountSection;

  /// No description provided for @settingsAccountSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced to cloud profile preferences'**
  String get settingsAccountSynced;

  /// No description provided for @settingsAccountLocal.
  ///
  /// In en, this message translates to:
  /// **'Saved locally on device (Guest / Offline)'**
  String get settingsAccountLocal;

  /// No description provided for @settingsGuestBanner.
  ///
  /// In en, this message translates to:
  /// **'Temporary Guest Mode is active. Sign out and create a Firebase account to enable cross-device sync.'**
  String get settingsGuestBanner;

  /// No description provided for @settingsClearCacheCount.
  ///
  /// In en, this message translates to:
  /// **'Clear Local Cache ({count})'**
  String settingsClearCacheCount(String count);

  /// No description provided for @settingsExportData.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get settingsExportData;

  /// No description provided for @settingsManageAccount.
  ///
  /// In en, this message translates to:
  /// **'Profile & Delete Account'**
  String get settingsManageAccount;

  /// No description provided for @settingsDisplaySection.
  ///
  /// In en, this message translates to:
  /// **'Calendar & Date Display'**
  String get settingsDisplaySection;

  /// No description provided for @settingsDisplaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'13×28 cell metadata, Sol naming, festivals & share format'**
  String get settingsDisplaySubtitle;

  /// No description provided for @settingsGregorianSubtitles.
  ///
  /// In en, this message translates to:
  /// **'Gregorian Dual-Date Subtitles'**
  String get settingsGregorianSubtitles;

  /// No description provided for @settingsGregorianSubtitlesDesc.
  ///
  /// In en, this message translates to:
  /// **'Display Gregorian month & day inside 7×4 tiles'**
  String get settingsGregorianSubtitlesDesc;

  /// No description provided for @settings24Hour.
  ///
  /// In en, this message translates to:
  /// **'24-Hour Clock'**
  String get settings24Hour;

  /// No description provided for @settings24HourDesc.
  ///
  /// In en, this message translates to:
  /// **'Use 24h time for sunrise, sunset & reminders'**
  String get settings24HourDesc;

  /// No description provided for @settingsFestivalsPurnima.
  ///
  /// In en, this message translates to:
  /// **'Indian Festivals & Purnima Markers'**
  String get settingsFestivalsPurnima;

  /// No description provided for @settingsFestivalsPurnimaDesc.
  ///
  /// In en, this message translates to:
  /// **'Highlight Full Moon & festival days'**
  String get settingsFestivalsPurnimaDesc;

  /// No description provided for @settingsIntercalaryCelebrate.
  ///
  /// In en, this message translates to:
  /// **'Year Day & Leap Day Celebrations'**
  String get settingsIntercalaryCelebrate;

  /// No description provided for @settingsIntercalaryCelebrateDesc.
  ///
  /// In en, this message translates to:
  /// **'Enable special intercalary banners & badges'**
  String get settingsIntercalaryCelebrateDesc;

  /// No description provided for @settingsCopyShareFormat.
  ///
  /// In en, this message translates to:
  /// **'Copy / Share Date Format'**
  String get settingsCopyShareFormat;

  /// No description provided for @settingsCustomSolInput.
  ///
  /// In en, this message translates to:
  /// **'Custom Month 7 (Sol) Display Name'**
  String get settingsCustomSolInput;

  /// No description provided for @settingsSkySection.
  ///
  /// In en, this message translates to:
  /// **'Sky, Lunar & Weather Header'**
  String get settingsSkySection;

  /// No description provided for @settingsSkySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Auto solar day/night switching, units & hemisphere'**
  String get settingsSkySubtitle;

  /// No description provided for @settingsAutoDaylight.
  ///
  /// In en, this message translates to:
  /// **'Auto Daylight Theme'**
  String get settingsAutoDaylight;

  /// No description provided for @settingsAutoDaylightDesc.
  ///
  /// In en, this message translates to:
  /// **'Switch between Light by day and Dark by night automatically'**
  String get settingsAutoDaylightDesc;

  /// No description provided for @settingsLocationSource.
  ///
  /// In en, this message translates to:
  /// **'Location Source'**
  String get settingsLocationSource;

  /// No description provided for @settingsManualCityLabel.
  ///
  /// In en, this message translates to:
  /// **'Manual City Name'**
  String get settingsManualCityLabel;

  /// No description provided for @settingsManualCityHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Pune, London, Tokyo'**
  String get settingsManualCityHint;

  /// No description provided for @settingsTemperatureUnit.
  ///
  /// In en, this message translates to:
  /// **'Temperature Unit'**
  String get settingsTemperatureUnit;

  /// No description provided for @settingsLunarHemisphere.
  ///
  /// In en, this message translates to:
  /// **'Lunar Hemisphere Orientation'**
  String get settingsLunarHemisphere;

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance & Performance'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsAppearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Theme strategy, color palettes, grid density & 60 FPS motion'**
  String get settingsAppearanceSubtitle;

  /// No description provided for @settingsThemeMode.
  ///
  /// In en, this message translates to:
  /// **'Theme Mode'**
  String get settingsThemeMode;

  /// No description provided for @settingsColorPalette.
  ///
  /// In en, this message translates to:
  /// **'Color Palette Preset'**
  String get settingsColorPalette;

  /// No description provided for @settingsGridDensity.
  ///
  /// In en, this message translates to:
  /// **'Calendar Grid Density'**
  String get settingsGridDensity;

  /// No description provided for @settingsReducedMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduced Motion / 60 FPS Mode'**
  String get settingsReducedMotion;

  /// No description provided for @settingsReducedMotionDesc.
  ///
  /// In en, this message translates to:
  /// **'Minimize continuous Lottie/shader effects for smooth battery life'**
  String get settingsReducedMotionDesc;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In en, this message translates to:
  /// **'Language & Localization'**
  String get settingsLanguageSection;

  /// No description provided for @settingsLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Supports LTR & automatic RTL mirroring (Urdu, Arabic)'**
  String get settingsLanguageSubtitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get settingsLanguage;

  /// No description provided for @settingsRtlActive.
  ///
  /// In en, this message translates to:
  /// **'RTL Layout Enabled'**
  String get settingsRtlActive;

  /// No description provided for @settingsLtrActive.
  ///
  /// In en, this message translates to:
  /// **'LTR Layout Active'**
  String get settingsLtrActive;

  /// No description provided for @settingsNumeralScript.
  ///
  /// In en, this message translates to:
  /// **'Numeral Script'**
  String get settingsNumeralScript;

  /// No description provided for @settingsTrackersAiSection.
  ///
  /// In en, this message translates to:
  /// **'Trackers & Firebase AI Logic'**
  String get settingsTrackersAiSection;

  /// No description provided for @settingsTrackersAiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'28-day habit cycle grouping & on-device hybrid AI'**
  String get settingsTrackersAiSubtitle;

  /// No description provided for @settingsCycleGrouping.
  ///
  /// In en, this message translates to:
  /// **'4-Week Cycle Grouping'**
  String get settingsCycleGrouping;

  /// No description provided for @settingsCycleGroupingDesc.
  ///
  /// In en, this message translates to:
  /// **'Group 28-day trackers into four 7-day sprints'**
  String get settingsCycleGroupingDesc;

  /// No description provided for @settingsPreserveStreak.
  ///
  /// In en, this message translates to:
  /// **'Preserve Streaks on Intercalary Days'**
  String get settingsPreserveStreak;

  /// No description provided for @settingsPreserveStreakDesc.
  ///
  /// In en, this message translates to:
  /// **'Exclude Year Day & Leap Day from habit breaks'**
  String get settingsPreserveStreakDesc;

  /// No description provided for @settingsAiMaster.
  ///
  /// In en, this message translates to:
  /// **'AI Quick-Add & 28-Day Briefing'**
  String get settingsAiMaster;

  /// No description provided for @settingsAiMasterDesc.
  ///
  /// In en, this message translates to:
  /// **'Enable smart Firebase AI scheduling assistance'**
  String get settingsAiMasterDesc;

  /// No description provided for @settingsHybridAi.
  ///
  /// In en, this message translates to:
  /// **'Prefer On-Device Hybrid Inference'**
  String get settingsHybridAi;

  /// No description provided for @settingsHybridAiDesc.
  ///
  /// In en, this message translates to:
  /// **'Run local heuristics before cloud prompts'**
  String get settingsHybridAiDesc;

  /// No description provided for @settingsNotificationsSection.
  ///
  /// In en, this message translates to:
  /// **'Notifications & Reminders'**
  String get settingsNotificationsSection;

  /// No description provided for @settingsNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Event lead times, morning digest & special day alerts'**
  String get settingsNotificationsSubtitle;

  /// No description provided for @settingsDefaultReminder.
  ///
  /// In en, this message translates to:
  /// **'Default Event Reminder'**
  String get settingsDefaultReminder;

  /// No description provided for @settingsDailyDigest.
  ///
  /// In en, this message translates to:
  /// **'Daily Cotsworth Morning Digest'**
  String get settingsDailyDigest;

  /// No description provided for @settingsDailyDigestDesc.
  ///
  /// In en, this message translates to:
  /// **'Morning summary with Cotsworth & lunar phase'**
  String get settingsDailyDigestDesc;

  /// No description provided for @settingsSpecialAlerts.
  ///
  /// In en, this message translates to:
  /// **'Special Day Countdowns'**
  String get settingsSpecialAlerts;

  /// No description provided for @settingsSpecialAlertsDesc.
  ///
  /// In en, this message translates to:
  /// **'Purnima, festivals, Year Day & Leap Day alerts'**
  String get settingsSpecialAlertsDesc;

  /// No description provided for @settingsHelpLegalSection.
  ///
  /// In en, this message translates to:
  /// **'Help, About & Legal'**
  String get settingsHelpLegalSection;

  /// No description provided for @settingsHelpLegalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0.0+1 · Apache License 2.0'**
  String get settingsHelpLegalSubtitle;

  /// No description provided for @settingsHelpReportBug.
  ///
  /// In en, this message translates to:
  /// **'Help & Report a Bug'**
  String get settingsHelpReportBug;

  /// No description provided for @settingsAboutDeveloper.
  ///
  /// In en, this message translates to:
  /// **'About Developer'**
  String get settingsAboutDeveloper;

  /// No description provided for @platformAndroidTitle.
  ///
  /// In en, this message translates to:
  /// **'Android Device & Widget'**
  String get platformAndroidTitle;

  /// No description provided for @platformAndroidSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Material You, Home Widget sync & haptic tuning'**
  String get platformAndroidSubtitle;

  /// No description provided for @platformMaterialYou.
  ///
  /// In en, this message translates to:
  /// **'Material You Dynamic Color'**
  String get platformMaterialYou;

  /// No description provided for @platformMaterialYouDesc.
  ///
  /// In en, this message translates to:
  /// **'Adapt accents from Android 12+ wallpaper'**
  String get platformMaterialYouDesc;

  /// No description provided for @platformWidgetGreg.
  ///
  /// In en, this message translates to:
  /// **'Widget Gregorian Subtitle'**
  String get platformWidgetGreg;

  /// No description provided for @platformWidgetGregDesc.
  ///
  /// In en, this message translates to:
  /// **'Show dual Gregorian date on home widget'**
  String get platformWidgetGregDesc;

  /// No description provided for @platformWidgetStyle.
  ///
  /// In en, this message translates to:
  /// **'Home Screen Widget Style'**
  String get platformWidgetStyle;

  /// No description provided for @platformHaptics.
  ///
  /// In en, this message translates to:
  /// **'Haptic Feedback'**
  String get platformHaptics;

  /// No description provided for @platformHapticsDesc.
  ///
  /// In en, this message translates to:
  /// **'Subtle vibration on day & month navigation'**
  String get platformHapticsDesc;

  /// No description provided for @platformSwipeSensitivity.
  ///
  /// In en, this message translates to:
  /// **'Swipe Sensitivity ({value}x)'**
  String platformSwipeSensitivity(String value);

  /// No description provided for @platformForceSyncWidget.
  ///
  /// In en, this message translates to:
  /// **'Force Sync Widget'**
  String get platformForceSyncWidget;

  /// No description provided for @platformSystemPermissions.
  ///
  /// In en, this message translates to:
  /// **'System Permissions'**
  String get platformSystemPermissions;

  /// No description provided for @platformIosTitle.
  ///
  /// In en, this message translates to:
  /// **'iOS Device & WidgetKit'**
  String get platformIosTitle;

  /// No description provided for @platformIosSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Home/Lock Screen widgets, haptics & iOS permissions'**
  String get platformIosSubtitle;

  /// No description provided for @platformIosWidgetDesc.
  ///
  /// In en, this message translates to:
  /// **'Display dual Gregorian date inside WidgetKit'**
  String get platformIosWidgetDesc;

  /// No description provided for @platformIosHapticsDesc.
  ///
  /// In en, this message translates to:
  /// **'Taptic selection feedback across the 7×4 grid'**
  String get platformIosHapticsDesc;

  /// No description provided for @platformIosBadge.
  ///
  /// In en, this message translates to:
  /// **'App Icon Badge Count'**
  String get platformIosBadge;

  /// No description provided for @platformIosBadgeDesc.
  ///
  /// In en, this message translates to:
  /// **'Show active day number on iOS home icon'**
  String get platformIosBadgeDesc;

  /// No description provided for @platformIosRefreshWidget.
  ///
  /// In en, this message translates to:
  /// **'Refresh iOS Widget'**
  String get platformIosRefreshWidget;

  /// No description provided for @platformIosPermissions.
  ///
  /// In en, this message translates to:
  /// **'iOS Permissions'**
  String get platformIosPermissions;

  /// No description provided for @platformWebTitle.
  ///
  /// In en, this message translates to:
  /// **'Web App (PWA) & Workspace'**
  String get platformWebTitle;

  /// No description provided for @platformWebSubtitle.
  ///
  /// In en, this message translates to:
  /// **'PWA install, browser permissions, keyboard & IndexedDB cache'**
  String get platformWebSubtitle;

  /// No description provided for @platformDesktopTitle.
  ///
  /// In en, this message translates to:
  /// **'Desktop Workspace & Cache'**
  String get platformDesktopTitle;

  /// No description provided for @platformDesktopSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hover previews, side inspector & offline cache'**
  String get platformDesktopSubtitle;

  /// No description provided for @platformHoverPreviews.
  ///
  /// In en, this message translates to:
  /// **'Hover Previews'**
  String get platformHoverPreviews;

  /// No description provided for @platformHoverPreviewsDesc.
  ///
  /// In en, this message translates to:
  /// **'Subtle lift preview when hovering day cells'**
  String get platformHoverPreviewsDesc;

  /// No description provided for @platformSideInspector.
  ///
  /// In en, this message translates to:
  /// **'Side Inspector Panel'**
  String get platformSideInspector;

  /// No description provided for @platformSideInspectorDesc.
  ///
  /// In en, this message translates to:
  /// **'Show pinned day details pane on wide screens'**
  String get platformSideInspectorDesc;

  /// No description provided for @platformInstallPwa.
  ///
  /// In en, this message translates to:
  /// **'Install Web App (PWA)'**
  String get platformInstallPwa;

  /// No description provided for @platformRerequestLocation.
  ///
  /// In en, this message translates to:
  /// **'Re-request Location'**
  String get platformRerequestLocation;

  /// No description provided for @platformCheckWebUpdate.
  ///
  /// In en, this message translates to:
  /// **'Check for Web Update'**
  String get platformCheckWebUpdate;

  /// No description provided for @platformKeyboardShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Keyboard Shortcuts'**
  String get platformKeyboardShortcuts;

  /// No description provided for @platformClearOfflineCache.
  ///
  /// In en, this message translates to:
  /// **'Clear Offline Cache ({count} items)'**
  String platformClearOfflineCache(String count);

  /// No description provided for @platformClearLocalCacheItems.
  ///
  /// In en, this message translates to:
  /// **'Clear Local Cache ({count} items)'**
  String platformClearLocalCacheItems(String count);

  /// No description provided for @legalTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get legalTermsTitle;

  /// No description provided for @legalTermsShort.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get legalTermsShort;

  /// No description provided for @legalPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legalPrivacyTitle;

  /// No description provided for @legalPrivacyShort.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get legalPrivacyShort;

  /// No description provided for @legalLicenseTitle.
  ///
  /// In en, this message translates to:
  /// **'License Info'**
  String get legalLicenseTitle;

  /// No description provided for @legalLicenseShort.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get legalLicenseShort;

  /// No description provided for @legalLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated {date}'**
  String legalLastUpdated(String date);

  /// No description provided for @legalOpenSourcePackages.
  ///
  /// In en, this message translates to:
  /// **'View Open-Source Packages'**
  String get legalOpenSourcePackages;

  /// No description provided for @legalTermsS1Heading.
  ///
  /// In en, this message translates to:
  /// **'1. Acceptance of Terms'**
  String get legalTermsS1Heading;

  /// No description provided for @legalTermsS1Body.
  ///
  /// In en, this message translates to:
  /// **'By using the Cotsworth Calendar App (13-Months Calendar), you agree to these Terms & Conditions. The application is provided as a cross-platform 13×28 planning, conversion, and lunar cycle visualization utility across Android, iOS, and Web.'**
  String get legalTermsS1Body;

  /// No description provided for @legalTermsS2Heading.
  ///
  /// In en, this message translates to:
  /// **'2. Astronomical & Weather Disclaimer'**
  String get legalTermsS2Heading;

  /// No description provided for @legalTermsS2Body.
  ///
  /// In en, this message translates to:
  /// **'Lunar phases, solar daylight windows, festival/Purnima markers, and Open-Meteo weather forecasts are provided for informational convenience only and must not be relied upon for aviation, navigation, or safety-critical decisions.'**
  String get legalTermsS2Body;

  /// No description provided for @legalTermsS3Heading.
  ///
  /// In en, this message translates to:
  /// **'3. Accounts & Guest Mode'**
  String get legalTermsS3Heading;

  /// No description provided for @legalTermsS3Body.
  ///
  /// In en, this message translates to:
  /// **'You may use Temporary Guest Mode locally or register a Firebase account to sync preferences. You remain responsible for keeping your credentials confidential.'**
  String get legalTermsS3Body;

  /// No description provided for @legalTermsS4Heading.
  ///
  /// In en, this message translates to:
  /// **'4. Warranty Disclaimer'**
  String get legalTermsS4Heading;

  /// No description provided for @legalTermsS4Body.
  ///
  /// In en, this message translates to:
  /// **'Software is provided \"AS IS\" without warranty of any kind. Neither Aatif (ThePunisher569) nor contributors shall be liable for indirect or consequential damages.'**
  String get legalTermsS4Body;

  /// No description provided for @legalPrivacyS1Heading.
  ///
  /// In en, this message translates to:
  /// **'1. Identity & Firebase Authentication'**
  String get legalPrivacyS1Heading;

  /// No description provided for @legalPrivacyS1Body.
  ///
  /// In en, this message translates to:
  /// **'When registering or signing in via Firebase Email/Password, we store your email, display name, and Firebase UID solely for authentication. Temporary Guest Mode runs locally without personal data.'**
  String get legalPrivacyS1Body;

  /// No description provided for @legalPrivacyS2Heading.
  ///
  /// In en, this message translates to:
  /// **'2. Per-User Cloud Firestore Scope'**
  String get legalPrivacyS2Heading;

  /// No description provided for @legalPrivacyS2Body.
  ///
  /// In en, this message translates to:
  /// **'Cloud-synced settings are scoped strictly under users/{uid}/settings/preferences. Hardware preferences (motion, grid density, haptics, web hover) never leave your device.'**
  String legalPrivacyS2Body(Object uid);

  /// No description provided for @legalPrivacyS3Heading.
  ///
  /// In en, this message translates to:
  /// **'3. Location, Weather & User Rights'**
  String get legalPrivacyS3Heading;

  /// No description provided for @legalPrivacyS3Body.
  ///
  /// In en, this message translates to:
  /// **'Location is resolved only on app launch or manual Sync to compute local sky tilt and Open-Meteo weather (never sold). You can switch to Manual City, export data, or delete your account anytime.'**
  String get legalPrivacyS3Body;

  /// No description provided for @legalLicenseS1Heading.
  ///
  /// In en, this message translates to:
  /// **'Open-Source License (Apache License 2.0 / MIT Notice)'**
  String get legalLicenseS1Heading;

  /// No description provided for @legalLicenseS1Body.
  ///
  /// In en, this message translates to:
  /// **'Copyright © 2026 Aatif (ThePunisher569)\nGitHub: https://www.github.com/thepunisher569\n\nLicensed under Apache License 2.0. Permission is granted to use, reproduce, and distribute with copyright and license notices intact.'**
  String get legalLicenseS1Body;

  /// No description provided for @legalLicenseS2Heading.
  ///
  /// In en, this message translates to:
  /// **'MIT Notice & Third-Party Open-Source Attribution'**
  String get legalLicenseS2Heading;

  /// No description provided for @legalLicenseS2Body.
  ///
  /// In en, this message translates to:
  /// **'MIT Standard Clause (for MIT-licensed portions & third-party libraries): Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files, to deal in the Software without restriction, subject to the above copyright notice and this permission notice.\n\nTHE SOFTWARE IS PROVIDED \"AS IS\", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED.'**
  String get legalLicenseS2Body;

  /// No description provided for @footerBuiltBy.
  ///
  /// In en, this message translates to:
  /// **'Cotsworth Calendar • Built by Aatif'**
  String get footerBuiltBy;

  /// No description provided for @footerTermsShort.
  ///
  /// In en, this message translates to:
  /// **'T&C'**
  String get footerTermsShort;

  /// No description provided for @footerPrivacyShort.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get footerPrivacyShort;

  /// No description provided for @footerLicenseShort.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get footerLicenseShort;

  /// No description provided for @footerGitHubTooltip.
  ///
  /// In en, this message translates to:
  /// **'GitHub • @ThePunisher569'**
  String get footerGitHubTooltip;

  /// No description provided for @settingsIntroGuide.
  ///
  /// In en, this message translates to:
  /// **'App Introduction & Guide'**
  String get settingsIntroGuide;

  /// No description provided for @introTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to 13-Months Calendar'**
  String get introTitle;

  /// No description provided for @introSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discover how the perpetual 13×28 Cotsworth system simplifies planning, lunar rhythm, and clarity.'**
  String get introSubtitle;

  /// No description provided for @introSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get introSkip;

  /// No description provided for @introBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get introBack;

  /// No description provided for @introNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get introNext;

  /// No description provided for @introGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get introGetStarted;

  /// No description provided for @introOverviewTab.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get introOverviewTab;

  /// No description provided for @introOverviewHeading.
  ///
  /// In en, this message translates to:
  /// **'What You Are Seeing'**
  String get introOverviewHeading;

  /// No description provided for @introOverviewBody.
  ///
  /// In en, this message translates to:
  /// **'The Cotsworth International Fixed Calendar divides the year into 13 identical months of exactly 28 days (4 Sunday–Saturday weeks each). Month 7 is midsummer Sol, while Leap Day and Year Day sit peacefully outside the 7-day week.'**
  String get introOverviewBody;

  /// No description provided for @introOverviewStat1.
  ///
  /// In en, this message translates to:
  /// **'13 Months'**
  String get introOverviewStat1;

  /// No description provided for @introOverviewStat2.
  ///
  /// In en, this message translates to:
  /// **'28 Days Each'**
  String get introOverviewStat2;

  /// No description provided for @introOverviewStat3.
  ///
  /// In en, this message translates to:
  /// **'Every 1st = Sunday'**
  String get introOverviewStat3;

  /// No description provided for @introUseCasesTab.
  ///
  /// In en, this message translates to:
  /// **'Use Cases'**
  String get introUseCasesTab;

  /// No description provided for @introUseCasesHeading.
  ///
  /// In en, this message translates to:
  /// **'Practical Real-World Use Cases'**
  String get introUseCasesHeading;

  /// No description provided for @introUseCase1Title.
  ///
  /// In en, this message translates to:
  /// **'4-Week Sprint & Habit Cycles'**
  String get introUseCase1Title;

  /// No description provided for @introUseCase1Desc.
  ///
  /// In en, this message translates to:
  /// **'Plan projects, study blocks, and personal routines across equal 28-day grids with zero 30/31-day drift.'**
  String get introUseCase1Desc;

  /// No description provided for @introUseCase2Title.
  ///
  /// In en, this message translates to:
  /// **'Lunar Phase & Purnima Sync'**
  String get introUseCase2Title;

  /// No description provided for @introUseCase2Desc.
  ///
  /// In en, this message translates to:
  /// **'Track real-time celestial illumination tilted to your local sky, with animated Full Moon (Purnima) markers.'**
  String get introUseCase2Desc;

  /// No description provided for @introUseCase3Title.
  ///
  /// In en, this message translates to:
  /// **'Finance, Payroll & Operations'**
  String get introUseCase3Title;

  /// No description provided for @introUseCase3Desc.
  ///
  /// In en, this message translates to:
  /// **'Compare monthly budgets, sales, and payroll fairly—every month holds the exact same number of weekdays.'**
  String get introUseCase3Desc;

  /// No description provided for @introUseCase4Title.
  ///
  /// In en, this message translates to:
  /// **'Instant Dual-Calendar Bridge'**
  String get introUseCase4Title;

  /// No description provided for @introUseCase4Desc.
  ///
  /// In en, this message translates to:
  /// **'Convert any date (1900–2100) between Gregorian and Cotsworth and copy formatted dual dates in one tap.'**
  String get introUseCase4Desc;

  /// No description provided for @introAudienceTab.
  ///
  /// In en, this message translates to:
  /// **'Audience'**
  String get introAudienceTab;

  /// No description provided for @introAudienceHeading.
  ///
  /// In en, this message translates to:
  /// **'Who This App Is Built For'**
  String get introAudienceHeading;

  /// No description provided for @introAudience1Title.
  ///
  /// In en, this message translates to:
  /// **'Makers, Engineers & Project Leads'**
  String get introAudience1Title;

  /// No description provided for @introAudience1Desc.
  ///
  /// In en, this message translates to:
  /// **'Teams working in crisp 28-day cadences and standardized milestone cycles.'**
  String get introAudience1Desc;

  /// No description provided for @introAudience2Title.
  ///
  /// In en, this message translates to:
  /// **'Lunar, Wellness & Routine Trackers'**
  String get introAudience2Title;

  /// No description provided for @introAudience2Desc.
  ///
  /// In en, this message translates to:
  /// **'Individuals aligning mindfulness, fasting, wellness, or biological rhythms with moon cycles.'**
  String get introAudience2Desc;

  /// No description provided for @introAudience3Title.
  ///
  /// In en, this message translates to:
  /// **'Analysts, Educators & Planners'**
  String get introAudience3Title;

  /// No description provided for @introAudience3Desc.
  ///
  /// In en, this message translates to:
  /// **'Accounting, operations, and chronobiology enthusiasts seeking clean calendar symmetry.'**
  String get introAudience3Desc;

  /// No description provided for @introAudience4Title.
  ///
  /// In en, this message translates to:
  /// **'Global Multilingual Communities'**
  String get introAudience4Title;

  /// No description provided for @introAudience4Desc.
  ///
  /// In en, this message translates to:
  /// **'Designed natively for 7 languages including automatic RTL mirroring for Urdu and Arabic.'**
  String get introAudience4Desc;

  /// No description provided for @introBenefitsTab.
  ///
  /// In en, this message translates to:
  /// **'Benefits'**
  String get introBenefitsTab;

  /// No description provided for @introBenefitsHeading.
  ///
  /// In en, this message translates to:
  /// **'Key Benefits at a Glance'**
  String get introBenefitsHeading;

  /// No description provided for @introBenefit1Title.
  ///
  /// In en, this message translates to:
  /// **'Perpetual Weekday Stability'**
  String get introBenefit1Title;

  /// No description provided for @introBenefit1Desc.
  ///
  /// In en, this message translates to:
  /// **'Every date stays locked to the exact same day of the week across your entire life.'**
  String get introBenefit1Desc;

  /// No description provided for @introBenefit2Title.
  ///
  /// In en, this message translates to:
  /// **'Live Sky & Daylight Intelligence'**
  String get introBenefit2Title;

  /// No description provided for @introBenefit2Desc.
  ///
  /// In en, this message translates to:
  /// **'Switches smoothly between your selected day\'s local moon phase and live daytime weather themes.'**
  String get introBenefit2Desc;

  /// No description provided for @introBenefit3Title.
  ///
  /// In en, this message translates to:
  /// **'Offline Guest + Cloud Sync'**
  String get introBenefit3Title;

  /// No description provided for @introBenefit3Desc.
  ///
  /// In en, this message translates to:
  /// **'Start privately in local Guest Mode or sign in with Firebase to sync preferences safely.'**
  String get introBenefit3Desc;

  /// No description provided for @introBenefit4Title.
  ///
  /// In en, this message translates to:
  /// **'Smooth 60 FPS & Accessible'**
  String get introBenefit4Title;

  /// No description provided for @introBenefit4Desc.
  ///
  /// In en, this message translates to:
  /// **'Adaptive mobile, tablet, and desktop views with keyboard navigation and reduced-motion support.'**
  String get introBenefit4Desc;

  /// No description provided for @settingsImportData.
  ///
  /// In en, this message translates to:
  /// **'Import Data'**
  String get settingsImportData;

  /// No description provided for @settingsImportDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Settings & History (.json)'**
  String get settingsImportDialogTitle;

  /// No description provided for @settingsImportJsonLabel.
  ///
  /// In en, this message translates to:
  /// **'Paste exported JSON backup'**
  String get settingsImportJsonLabel;

  /// No description provided for @settingsImportPasteClipboard.
  ///
  /// In en, this message translates to:
  /// **'Paste Clipboard'**
  String get settingsImportPasteClipboard;

  /// No description provided for @settingsImportApply.
  ///
  /// In en, this message translates to:
  /// **'Import & Apply'**
  String get settingsImportApply;

  /// No description provided for @settingsImportInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Invalid backup JSON. Export from Settings first and paste the full bundle.'**
  String get settingsImportInvalidError;

  /// No description provided for @settingsImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Settings and converter history imported successfully.'**
  String get settingsImportSuccess;

  /// No description provided for @settingsLocationSuggestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Matching Locations'**
  String get settingsLocationSuggestionsTitle;

  /// No description provided for @settingsLocationApplied.
  ///
  /// In en, this message translates to:
  /// **'Sky location updated to {city}'**
  String settingsLocationApplied(String city);

  /// No description provided for @specialFullMoonEyebrow.
  ///
  /// In en, this message translates to:
  /// **'CELESTIAL FULL MOON · PURNIMA'**
  String get specialFullMoonEyebrow;

  /// No description provided for @specialFullMoonHeadline.
  ///
  /// In en, this message translates to:
  /// **'Peak Lunar Illumination'**
  String get specialFullMoonHeadline;

  /// No description provided for @specialFullMoonDescription.
  ///
  /// In en, this message translates to:
  /// **'At Full Moon, the lunar disc faces Earth at peak solar reflection ({percent}% illuminated), marking the brightest milestone of the 28-day natural cycle.'**
  String specialFullMoonDescription(String percent);

  /// No description provided for @specialMoonAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Moon Peak'**
  String get specialMoonAgeLabel;

  /// No description provided for @specialIntercalaryEyebrow.
  ///
  /// In en, this message translates to:
  /// **'GLOBAL INTERCALARY HOLIDAY'**
  String get specialIntercalaryEyebrow;

  /// No description provided for @specialYearDayDescription.
  ///
  /// In en, this message translates to:
  /// **'Year Day follows December 28 at the close of every Cotsworth year. Sitting outside the 7-day week guarantees every January 1 always starts on Sunday forever.'**
  String get specialYearDayDescription;

  /// No description provided for @specialLeapDayDescription.
  ///
  /// In en, this message translates to:
  /// **'Leap Day follows June 28 once every Gregorian leap year. Resting outside the 7-day week keeps Sol and every remaining month locked on Sunday–Saturday forever.'**
  String get specialLeapDayDescription;

  /// No description provided for @specialOutOfWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'Outside 7-Day Week'**
  String get specialOutOfWeekLabel;

  /// No description provided for @footerDownloadsShort.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get footerDownloadsShort;

  /// No description provided for @settingsPlatformDownloads.
  ///
  /// In en, this message translates to:
  /// **'Get Apps & Downloads'**
  String get settingsPlatformDownloads;

  /// No description provided for @platformDownloadsTitle.
  ///
  /// In en, this message translates to:
  /// **'Get Cotsworth Calendar'**
  String get platformDownloadsTitle;

  /// No description provided for @platformDownloadsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Run anywhere — live Web Wasm on Firebase Hosting or native builds across mobile and desktop.'**
  String get platformDownloadsSubtitle;

  /// No description provided for @platformCopyWebLink.
  ///
  /// In en, this message translates to:
  /// **'Copy Web App Link'**
  String get platformCopyWebLink;

  /// No description provided for @platformWebLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Web app link copied to clipboard'**
  String get platformWebLinkCopied;

  /// No description provided for @platformOpenIntroWeb.
  ///
  /// In en, this message translates to:
  /// **'Open Web Introduction Page'**
  String get platformOpenIntroWeb;

  /// No description provided for @platformOpenWeb.
  ///
  /// In en, this message translates to:
  /// **'Web App (Firebase Hosting)'**
  String get platformOpenWeb;

  /// No description provided for @platformDownloadAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android (APK)'**
  String get platformDownloadAndroid;

  /// No description provided for @platformDownloadIos.
  ///
  /// In en, this message translates to:
  /// **'iOS (IPA Archive)'**
  String get platformDownloadIos;

  /// No description provided for @platformDownloadWindows.
  ///
  /// In en, this message translates to:
  /// **'Windows (x64 Desktop)'**
  String get platformDownloadWindows;

  /// No description provided for @platformDownloadMacos.
  ///
  /// In en, this message translates to:
  /// **'macOS (Universal App)'**
  String get platformDownloadMacos;

  /// No description provided for @platformDownloadLinux.
  ///
  /// In en, this message translates to:
  /// **'Linux (x64 GTK Bundle)'**
  String get platformDownloadLinux;

  /// No description provided for @locationManualToast.
  ///
  /// In en, this message translates to:
  /// **'Your location is {location}. Please enable Precise Location to see live astronomical updates in your area.'**
  String locationManualToast(String location);

  /// No description provided for @locationUseGpsAction.
  ///
  /// In en, this message translates to:
  /// **'Use GPS'**
  String get locationUseGpsAction;

  /// No description provided for @locationDeniedToast.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied. Tap Retry to allow access or keep Manual City.'**
  String get locationDeniedToast;

  /// No description provided for @locationRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get locationRetryAction;

  /// No description provided for @locationDeniedForeverToast.
  ///
  /// In en, this message translates to:
  /// **'Location permission is permanently denied. Open App Settings to allow access.'**
  String get locationDeniedForeverToast;

  /// No description provided for @locationOpenSettingsAction.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get locationOpenSettingsAction;

  /// No description provided for @locationServiceDisabledToast.
  ///
  /// In en, this message translates to:
  /// **'GPS / Location Services are turned off. Enable GPS for live sky updates.'**
  String get locationServiceDisabledToast;

  /// No description provided for @locationEnableGpsAction.
  ///
  /// In en, this message translates to:
  /// **'Enable GPS'**
  String get locationEnableGpsAction;

  /// No description provided for @locationClearedToast.
  ///
  /// In en, this message translates to:
  /// **'Saved location cleared.'**
  String get locationClearedToast;

  /// No description provided for @locationWebPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable Browser Location Access'**
  String get locationWebPermissionTitle;

  /// No description provided for @locationWebPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Your browser blocked or disabled location access. Click the lock/settings icon in the address bar, set Location to Allow, and tap Sync GPS again.'**
  String get locationWebPermissionBody;

  /// No description provided for @locationSavedCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Location'**
  String get locationSavedCardTitle;

  /// No description provided for @locationNotSavedHint.
  ///
  /// In en, this message translates to:
  /// **'No saved location yet. Sync GPS or pick a city in Settings.'**
  String get locationNotSavedHint;

  /// No description provided for @locationSourceGpsBadge.
  ///
  /// In en, this message translates to:
  /// **'GPS'**
  String get locationSourceGpsBadge;

  /// No description provided for @locationSourceManualBadge.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get locationSourceManualBadge;

  /// No description provided for @locationSyncGpsButton.
  ///
  /// In en, this message translates to:
  /// **'Sync GPS'**
  String get locationSyncGpsButton;

  /// No description provided for @locationClearButton.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get locationClearButton;

  /// No description provided for @settingsSyncLocationButton.
  ///
  /// In en, this message translates to:
  /// **'Sync / Enable Location'**
  String get settingsSyncLocationButton;

  /// No description provided for @newMoonBadge.
  ///
  /// In en, this message translates to:
  /// **'New Moon · Amavasya'**
  String get newMoonBadge;

  /// No description provided for @newMoonHighlightSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Peak dark phase ({percent}% lit) — fresh lunar cycle reset.'**
  String newMoonHighlightSubtitle(String percent);

  /// No description provided for @specialNewMoonEyebrow.
  ///
  /// In en, this message translates to:
  /// **'CELESTIAL NEW MOON · AMAVASYA'**
  String get specialNewMoonEyebrow;

  /// No description provided for @specialNewMoonHeadline.
  ///
  /// In en, this message translates to:
  /// **'Lunar Cycle Origin'**
  String get specialNewMoonHeadline;

  /// No description provided for @specialNewMoonDescription.
  ///
  /// In en, this message translates to:
  /// **'At New Moon, the Moon aligns between Earth and Sun ({percent}% illuminated), beginning a new 29.5-day synodic renewal.'**
  String specialNewMoonDescription(String percent);

  /// No description provided for @moonriseAt.
  ///
  /// In en, this message translates to:
  /// **'Moonrise {time}'**
  String moonriseAt(String time);

  /// No description provided for @moonsetAt.
  ///
  /// In en, this message translates to:
  /// **'Moonset {time}'**
  String moonsetAt(String time);

  /// No description provided for @lunarRiseSetLabel.
  ///
  /// In en, this message translates to:
  /// **'Lunar Rise & Set'**
  String get lunarRiseSetLabel;

  /// No description provided for @converterModeDate.
  ///
  /// In en, this message translates to:
  /// **'Date Bridge'**
  String get converterModeDate;

  /// No description provided for @converterModePeriod.
  ///
  /// In en, this message translates to:
  /// **'Time Period'**
  String get converterModePeriod;

  /// No description provided for @periodStartDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Start Date (YYYY-MM-DD)'**
  String get periodStartDateLabel;

  /// No description provided for @periodEndDateLabel.
  ///
  /// In en, this message translates to:
  /// **'End Date (YYYY-MM-DD)'**
  String get periodEndDateLabel;

  /// No description provided for @periodPickStart.
  ///
  /// In en, this message translates to:
  /// **'Pick Start'**
  String get periodPickStart;

  /// No description provided for @periodPickEnd.
  ///
  /// In en, this message translates to:
  /// **'Pick End'**
  String get periodPickEnd;

  /// No description provided for @periodResultTitle.
  ///
  /// In en, this message translates to:
  /// **'DURATION BREAKDOWN'**
  String get periodResultTitle;

  /// No description provided for @periodTotalDays.
  ///
  /// In en, this message translates to:
  /// **'{count} Total Days'**
  String periodTotalDays(String count);

  /// No description provided for @periodCotsworthSection.
  ///
  /// In en, this message translates to:
  /// **'Cotsworth Fixed Cycle'**
  String get periodCotsworthSection;

  /// No description provided for @periodGregorianSection.
  ///
  /// In en, this message translates to:
  /// **'Gregorian Equivalent'**
  String get periodGregorianSection;

  /// No description provided for @periodMonths28Label.
  ///
  /// In en, this message translates to:
  /// **'Months (28d)'**
  String get periodMonths28Label;

  /// No description provided for @periodWeeks7Label.
  ///
  /// In en, this message translates to:
  /// **'Weeks (7d)'**
  String get periodWeeks7Label;

  /// No description provided for @periodDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get periodDaysLabel;

  /// No description provided for @periodIntercalaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Intercalary'**
  String get periodIntercalaryLabel;

  /// No description provided for @periodYearsLabel.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get periodYearsLabel;

  /// No description provided for @periodCalendarMonthsLabel.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get periodCalendarMonthsLabel;

  /// No description provided for @periodSwapDatesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Swap start and end dates'**
  String get periodSwapDatesTooltip;

  /// No description provided for @periodCopySummary.
  ///
  /// In en, this message translates to:
  /// **'Copy Duration Summary'**
  String get periodCopySummary;

  /// No description provided for @periodReversedNote.
  ///
  /// In en, this message translates to:
  /// **'End date precedes start date — showing absolute duration'**
  String get periodReversedNote;

  /// No description provided for @navTrackers.
  ///
  /// In en, this message translates to:
  /// **'Trackers'**
  String get navTrackers;

  /// No description provided for @actionShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get actionShare;

  /// No description provided for @trackerScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Goals, Habits & Trackers'**
  String get trackerScreenTitle;

  /// No description provided for @trackerScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Organize 28-day sprints, milestones, time logs & custom events across every Cotsworth month.'**
  String get trackerScreenSubtitle;

  /// No description provided for @trackerNewButton.
  ///
  /// In en, this message translates to:
  /// **'New Tracker'**
  String get trackerNewButton;

  /// No description provided for @trackerEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Tracker'**
  String get trackerEditTitle;

  /// No description provided for @trackerCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Tracker'**
  String get trackerCreateTitle;

  /// No description provided for @trackerViewWeek.
  ///
  /// In en, this message translates to:
  /// **'Weeks'**
  String get trackerViewWeek;

  /// No description provided for @trackerViewList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get trackerViewList;

  /// No description provided for @trackerViewTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get trackerViewTimeline;

  /// No description provided for @trackerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search title or notes...'**
  String get trackerSearchHint;

  /// No description provided for @trackerAllFilter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get trackerAllFilter;

  /// No description provided for @trackerSelectedDayHeader.
  ///
  /// In en, this message translates to:
  /// **'Selected Day Schedule'**
  String get trackerSelectedDayHeader;

  /// No description provided for @trackerNoItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'No trackers match right now'**
  String get trackerNoItemsTitle;

  /// No description provided for @trackerNoItemsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a goal, habit, time block, or event tied to the 28-day cycle.'**
  String get trackerNoItemsSubtitle;

  /// No description provided for @trackerSelectPrompt.
  ///
  /// In en, this message translates to:
  /// **'Select a tracker to inspect progress, log time, or share'**
  String get trackerSelectPrompt;

  /// No description provided for @trackerCatGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get trackerCatGoal;

  /// No description provided for @trackerCatHabit.
  ///
  /// In en, this message translates to:
  /// **'Habit'**
  String get trackerCatHabit;

  /// No description provided for @trackerCatTimeEstimate.
  ///
  /// In en, this message translates to:
  /// **'Time Log'**
  String get trackerCatTimeEstimate;

  /// No description provided for @trackerCatMilestone.
  ///
  /// In en, this message translates to:
  /// **'Milestone'**
  String get trackerCatMilestone;

  /// No description provided for @trackerCatSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get trackerCatSchedule;

  /// No description provided for @trackerCatEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get trackerCatEvent;

  /// No description provided for @trackerCatCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get trackerCatCustom;

  /// No description provided for @trackerCatCycle.
  ///
  /// In en, this message translates to:
  /// **'Cycle'**
  String get trackerCatCycle;

  /// No description provided for @trackerStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get trackerStatusPending;

  /// No description provided for @trackerStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get trackerStatusInProgress;

  /// No description provided for @trackerStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get trackerStatusCompleted;

  /// No description provided for @trackerStatusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get trackerStatusOverdue;

  /// No description provided for @trackerTitleFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get trackerTitleFieldLabel;

  /// No description provided for @trackerNotesFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes & Context'**
  String get trackerNotesFieldLabel;

  /// No description provided for @trackerCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get trackerCategoryLabel;

  /// No description provided for @trackerCustomTagLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom Tag (e.g. Study, Fitness)'**
  String get trackerCustomTagLabel;

  /// No description provided for @trackerStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get trackerStatusLabel;

  /// No description provided for @trackerStartDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get trackerStartDateLabel;

  /// No description provided for @trackerDeadlineLabel.
  ///
  /// In en, this message translates to:
  /// **'Target Deadline'**
  String get trackerDeadlineLabel;

  /// No description provided for @trackerEstMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated Duration (mins)'**
  String get trackerEstMinutesLabel;

  /// No description provided for @trackerLoggedProgress.
  ///
  /// In en, this message translates to:
  /// **'{logged}m logged of {est}m est.'**
  String trackerLoggedProgress(String logged, String est);

  /// No description provided for @trackerWeekBanner.
  ///
  /// In en, this message translates to:
  /// **'Week {week} · Days {range}'**
  String trackerWeekBanner(String week, String range);

  /// No description provided for @trackerMarkComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark Completed'**
  String get trackerMarkComplete;

  /// No description provided for @trackerReopenAction.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get trackerReopenAction;

  /// No description provided for @trackerLog15m.
  ///
  /// In en, this message translates to:
  /// **'+15m'**
  String get trackerLog15m;

  /// No description provided for @trackerLog30m.
  ///
  /// In en, this message translates to:
  /// **'+30m'**
  String get trackerLog30m;

  /// No description provided for @trackerLog1h.
  ///
  /// In en, this message translates to:
  /// **'+1h'**
  String get trackerLog1h;

  /// No description provided for @trackerAnalyticsButton.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get trackerAnalyticsButton;

  /// No description provided for @trackerDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this tracker?'**
  String get trackerDeleteConfirm;

  /// No description provided for @trackerShareHeader.
  ///
  /// In en, this message translates to:
  /// **'Cotsworth Tracker'**
  String get trackerShareHeader;

  /// No description provided for @settingsNotificationsEnableBtn.
  ///
  /// In en, this message translates to:
  /// **'Enable Notification Alerts'**
  String get settingsNotificationsEnableBtn;

  /// No description provided for @settingsNotificationsEnabledSnack.
  ///
  /// In en, this message translates to:
  /// **'Notification alerts enabled for Moonrise, Trackers & Year Day events.'**
  String get settingsNotificationsEnabledSnack;

  /// No description provided for @settingsNotificationsDeniedSnack.
  ///
  /// In en, this message translates to:
  /// **'Notification permission denied. Enable alerts in system or browser settings.'**
  String get settingsNotificationsDeniedSnack;

  /// No description provided for @moonriseAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Moonrise'**
  String get moonriseAlertTitle;

  /// No description provided for @trackerDeadlineAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Tracker Reminder'**
  String get trackerDeadlineAlertTitle;

  /// No description provided for @analyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Productivity & Analytics'**
  String get analyticsTitle;

  /// No description provided for @analyticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'KPI completion rates, category breakdown, 4-week cadence velocity & effort accuracy.'**
  String get analyticsSubtitle;

  /// No description provided for @analyticsExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get analyticsExportPdf;

  /// No description provided for @analyticsPdfReady.
  ///
  /// In en, this message translates to:
  /// **'Analytics PDF report generated'**
  String get analyticsPdfReady;

  /// No description provided for @analyticsKpiTotal.
  ///
  /// In en, this message translates to:
  /// **'Total Items'**
  String get analyticsKpiTotal;

  /// No description provided for @analyticsKpiCompletion.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get analyticsKpiCompletion;

  /// No description provided for @analyticsKpiOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get analyticsKpiOverdue;

  /// No description provided for @analyticsKpiAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Est Accuracy'**
  String get analyticsKpiAccuracy;

  /// No description provided for @analyticsCategoryChart.
  ///
  /// In en, this message translates to:
  /// **'Breakdown by Category'**
  String get analyticsCategoryChart;

  /// No description provided for @analyticsWeeklyChart.
  ///
  /// In en, this message translates to:
  /// **'Items per 7-Day Week'**
  String get analyticsWeeklyChart;

  /// No description provided for @analyticsEffortChart.
  ///
  /// In en, this message translates to:
  /// **'Estimated vs Logged Minutes'**
  String get analyticsEffortChart;

  /// No description provided for @analyticsNoChartData.
  ///
  /// In en, this message translates to:
  /// **'Add trackers to unlock visual analytics and effort comparisons.'**
  String get analyticsNoChartData;

  /// No description provided for @analyticsSortDeadline.
  ///
  /// In en, this message translates to:
  /// **'Sort: Deadline'**
  String get analyticsSortDeadline;

  /// No description provided for @analyticsSortPriority.
  ///
  /// In en, this message translates to:
  /// **'Sort: Priority'**
  String get analyticsSortPriority;

  /// No description provided for @analyticsSortUpdated.
  ///
  /// In en, this message translates to:
  /// **'Sort: Recent'**
  String get analyticsSortUpdated;

  /// No description provided for @analyticsWeekShort.
  ///
  /// In en, this message translates to:
  /// **'Wk {week}'**
  String analyticsWeekShort(String week);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'en',
    'fr',
    'mr',
    'pt',
    'ur',
    'zh',
  ].contains(locale.languageCode);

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
    case 'fr':
      return AppLocalizationsFr();
    case 'mr':
      return AppLocalizationsMr();
    case 'pt':
      return AppLocalizationsPt();
    case 'ur':
      return AppLocalizationsUr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
