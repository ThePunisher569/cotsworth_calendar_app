/// Legal, Privacy, and Open-Source License documents displayed inside
/// [LegalInfoDialog] and reachable from Settings & AppFooter.
abstract final class LegalContent {
  static const String lastUpdated = 'November 29, 2026';

  static const String developerName = 'Aatif (ThePunisher569)';
  static const String githubProfileUrl =
      'https://www.github.com/thepunisher569';
  static const String repoUrl =
      'https://github.com/ThePunisher569/cotsworth_calendar_app';
  static const String supportEmailPrimary = 'aatifmo635@outlook.com';
  static const String supportEmailSecondary = 'aatifmo635@gmail.com';

  static const List<({String heading, String body})> termsSections = [
    (
      heading: '1. Acceptance of Terms',
      body: 'By accessing or using the Cotsworth Calendar App (13-Months Calendar), you agree to be bound by these Terms & Conditions. The application is provided as a cross-platform date planning, perpetual 13x28 conversion, and lunar/natural cycle visualization utility across Android, iOS, and Web.',
    ),
    (
      heading: '2. Informational Nature of Astronomical & Weather Data',
      body: 'Lunar phase angles, solar daylight transitions, Indian festival / Purnima markers, and meteorological forecasts retrieved from Open-Meteo are provided for informational and scheduling convenience only. They must not be relied upon for aviation, navigation, medical, religious decree, or safety-critical decisions.',
    ),
    (
      heading: '3. Accounts, Guest Mode & User Content',
      body: 'You may use Temporary Guest Mode locally on your device or create a Firebase Email/Password account to synchronize your settings and calendar preferences. You remain solely responsible for maintaining the confidentiality of your credentials and the accuracy of any custom labels or schedule data you create.',
    ),
    (
      heading: '4. Intercalary Dates & UTC Conversions',
      body: 'All Gregorian-to-Cotsworth date conversions—including Leap Day (following June 28 in Gregorian leap years) and Year Day (following December 28)—are calculated deterministically in UTC. Always verify external calendar exports (.json / .ics) before distributing critical third-party invitations.',
    ),
    (
      heading: '5. Disclaimer of Warranties & Limitation of Liability',
      body: 'The software is distributed strictly on an "AS IS" and "AS AVAILABLE" basis without warranties of any kind, whether express, implied, or statutory. In no event shall the author (Aatif / ThePunisher569) or contributors be liable for any indirect, incidental, or consequential damages arising from use of the app.',
    ),
  ];

  static const List<({String heading, String body})> privacySections = [
    (
      heading: '1. Authentication & Identity Data',
      body: 'When you register or sign in with Firebase Authentication (Email/Password), we process your email address, display name, and Firebase UID strictly to authenticate your session. Temporary Guest sessions run locally without requiring personal identifiers.',
    ),
    (
      heading: '2. Cloud Firestore Per-User Storage',
      body: 'Cloud-synced settings and profile metadata are scoped exclusively inside Firestore under users/{uid} (including users/{uid}/settings/preferences). Strict security rules prevent unauthenticated or cross-user access. Hardware-specific settings (motion, grid density, haptics, web hover) never leave your device and remain in SharedPreferences / Hive.',
    ),
    (
      heading: '3. Optional Location & Live Weather Queries',
      body: 'Location access is requested only on app launch (if enabled) or when you tap Refresh/Sync Sky, and is used locally to calculate moon tilt angle and request weather conditions from Open-Meteo. We do not sell, broker, or track your location history; you may switch to Manual City mode at any time in Settings.',
    ),
    (
      heading: '4. Optional Firebase AI Logic & On-Device Processing',
      body: 'Smart habit briefings and quick-add suggestions can be toggled off completely in Settings. When enabled with Hybrid On-Device Inference preferred, processing prioritizes local heuristics before consulting cloud AI endpoints.',
    ),
    (
      heading: '5. Your Rights: Export, Cache Clearing & Account Deletion',
      body: 'You can export your preferences and converter records, clear offline Hive/SharedPreferences caches, or permanently delete your Firebase account and Firestore records directly from Settings or your Profile screen at any time.',
    ),
  ];

  static const List<({String heading, String body})> licenseSections = [
    (
      heading: 'Open-Source License (Apache License 2.0)',
      body: 'Copyright © 2026 Aatif (ThePunisher569)\nSource Repository: https://www.github.com/thepunisher569\n\nLicensed under the Apache License, Version 2.0 (the "License"); you may not use this file except in compliance with the License. You may obtain a copy of the License at:\nhttp://www.apache.org/licenses/LICENSE-2.0',
    ),
    (
      heading: 'Grant of Permissions & Redistribution',
      body: 'Subject to the terms and conditions of Apache License 2.0, each contributor grants you a perpetual, worldwide, non-exclusive, no-charge, royalty-free copyright and patent license to reproduce, prepare Derivative Works of, publicly display, perform, sublicense, and distribute the Work and such Derivative Works in Source or Object form, provided that copyright notices and LICENSE attributions remain intact.',
    ),
    (
      heading: 'Third-Party Packages & Attribution',
      body: 'This application incorporates open-source Flutter packages including flutter_bloc, equatable, google_fonts (IBM Plex Sans), lottie, hive_flutter, shared_preferences, geolocator, permission_handler, url_launcher, and Firebase FlutterFire plugins. Tap "View Open-Source Packages" below to inspect complete package licenses.',
    ),
  ];
}
