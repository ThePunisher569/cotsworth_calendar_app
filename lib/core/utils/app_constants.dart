/// Canonical public production URLs, Firebase Hosting metadata, and release
/// endpoint constants used across the application UI.
abstract final class AppConstants {
  /// Public Firebase Hosting root URL for the 13-Months Cotsworth Calendar Web App.
  static const String webAppUrl = 'https://cotsworth-calendar-app.web.app';

  /// Secondary Firebase Hosting domain mirror.
  static const String firebaseMirrorUrl =
      'https://cotsworth-calendar-app.firebaseapp.com';

  /// Public showcase & introduction landing page hosted alongside the app.
  static const String introWebUrl = '$webAppUrl/intro.html';

  /// Firebase Hosting project identifier.
  static const String firebaseProjectId = 'cotsworth-calendar-app';

  /// Multi-platform release manifest served at `/releases/manifest.json`.
  static const String releaseManifestUrl = '$webAppUrl/releases/manifest.json';

  /// GitHub Releases page hosting native desktop and mobile installers.
  static const String githubReleasesUrl =
      'https://github.com/ThePunisher569/cotsworth_calendar_app/releases';

  /// Direct GitHub Releases latest download base URL.
  static const String githubLatestReleaseBaseUrl =
      '$githubReleasesUrl/latest/download';

  /// Canonical human-readable application title.
  static const String appDisplayName = '13-Months Calendar · Cotsworth';
}
