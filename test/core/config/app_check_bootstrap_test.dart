import 'dart:convert';
import 'dart:io';

import 'package:cotsworth_calendar_app/core/config/app_check_bootstrap.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppCheckBootstrap.shouldActivate', () {
    test('returns false when Firebase is not configured', () {
      expect(
        AppCheckBootstrap.shouldActivate(
          isConfigured: false,
          isWeb: true,
          platform: TargetPlatform.android,
          recaptchaSiteKey: 'test-site-key',
        ),
        isFalse,
      );
    });

    test(
      'Web activates only when reCAPTCHA site key or debug token is set',
      () {
        expect(
          AppCheckBootstrap.shouldActivate(
            isConfigured: true,
            isWeb: true,
            platform: TargetPlatform.linux,
            recaptchaSiteKey: '',
          ),
          isFalse,
        );
        expect(
          AppCheckBootstrap.shouldActivate(
            isConfigured: true,
            isWeb: true,
            platform: TargetPlatform.windows,
            recaptchaSiteKey: 'site-key-123',
          ),
          isTrue,
        );
        expect(
          AppCheckBootstrap.shouldActivate(
            isConfigured: true,
            isWeb: true,
            platform: TargetPlatform.macOS,
            recaptchaSiteKey: '',
            webDebugToken: 'debug-token-abc',
          ),
          isTrue,
        );
      },
    );

    test('Mobile and Apple desktop activate when configured', () {
      for (final p in <TargetPlatform>[
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      ]) {
        expect(
          AppCheckBootstrap.shouldActivate(
            isConfigured: true,
            isWeb: false,
            platform: p,
            recaptchaSiteKey: '',
          ),
          isTrue,
        );
      }
    });

    test(
      'Windows activates only with debug token and Linux stays disabled',
      () {
        expect(
          AppCheckBootstrap.shouldActivate(
            isConfigured: true,
            isWeb: false,
            platform: TargetPlatform.windows,
            recaptchaSiteKey: '',
          ),
          isFalse,
        );
        expect(
          AppCheckBootstrap.shouldActivate(
            isConfigured: true,
            isWeb: false,
            platform: TargetPlatform.windows,
            recaptchaSiteKey: '',
            windowsDebugToken: 'win-debug-token',
          ),
          isTrue,
        );
        expect(
          AppCheckBootstrap.shouldActivate(
            isConfigured: true,
            isWeb: false,
            platform: TargetPlatform.linux,
            recaptchaSiteKey: 'site-key-123',
          ),
          isFalse,
        );
      },
    );

    test(
      'firebase.json declares firestore.rules and firestore.indexes.json',
      () {
        expect(File('firestore.rules').existsSync(), isTrue);
        expect(File('firestore.indexes.json').existsSync(), isTrue);
        final json = jsonDecode(
          File('firebase.json').readAsStringSync(),
        ) as Map<String, dynamic>;
        expect(
          (json['firestore'] as Map<String, dynamic>)['rules'],
          'firestore.rules',
        );
        expect(
          (json['firestore'] as Map<String, dynamic>)['indexes'],
          'firestore.indexes.json',
        );
        expect(json.containsKey('storage'), isFalse);
      },
    );
  });
}
