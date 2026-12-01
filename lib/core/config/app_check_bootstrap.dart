import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

import 'app_env.dart';

/// Configures Firebase App Check attestation providers per platform without
/// blocking app startup when optional debug/desktop tokens are omitted.
abstract final class AppCheckBootstrap {
  /// Returns whether App Check activation should be attempted on the given
  /// platform and key configuration.
  static bool shouldActivate({
    required bool isConfigured,
    required bool isWeb,
    required TargetPlatform platform,
    required String recaptchaSiteKey,
    String webDebugToken = '',
    String windowsDebugToken = '',
  }) {
    if (!isConfigured) return false;
    if (isWeb) {
      return recaptchaSiteKey.isNotEmpty || webDebugToken.isNotEmpty;
    }
    return switch (platform) {
      TargetPlatform.android ||
      TargetPlatform.iOS ||
      TargetPlatform.macOS => true,
      TargetPlatform.windows => windowsDebugToken.isNotEmpty,
      TargetPlatform.linux || TargetPlatform.fuchsia => false,
    };
  }

  /// Activates Firebase App Check after [Firebase.initializeApp] succeeds.
  static Future<void> activateIfConfigured({
    required bool isConfigured,
    String recaptchaSiteKey = AppEnv.recaptchaEnterpriseSiteKey,
    String webDebugToken = AppEnv.appCheckWebDebugToken,
    String windowsDebugToken = AppEnv.appCheckWindowsDebugToken,
    bool useDebugProviders = kDebugMode || AppEnv.appCheckDebugEnabled,
  }) async {
    if (!shouldActivate(
      isConfigured: isConfigured,
      isWeb: kIsWeb,
      platform: defaultTargetPlatform,
      recaptchaSiteKey: recaptchaSiteKey,
      webDebugToken: webDebugToken,
      windowsDebugToken: windowsDebugToken,
    )) {
      return;
    }

    try {
      final WebProvider? webProvider = kIsWeb
          ? (webDebugToken.isNotEmpty
                ? WebDebugProvider(debugToken: webDebugToken)
                : ReCaptchaEnterpriseProvider(recaptchaSiteKey))
          : null;

      await FirebaseAppCheck.instance.activate(
        providerWeb: webProvider,
        providerAndroid: useDebugProviders
            ? const AndroidDebugProvider()
            : const AndroidPlayIntegrityProvider(),
        providerApple: useDebugProviders
            ? const AppleDebugProvider()
            : const AppleAppAttestWithDeviceCheckFallbackProvider(),
        providerWindows: windowsDebugToken.isNotEmpty
            ? WindowsDebugProvider(debugToken: windowsDebugToken)
            : const WindowsDebugProvider(),
      );
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Firebase App Check activation skipped: $error');
      }
    }
  }
}
