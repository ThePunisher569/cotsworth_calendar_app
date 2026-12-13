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

    test('firebase.json sets COOP same-origin, COEP require-corp, and non-immutable wasm caching', () {
      final json = jsonDecode(
        File('firebase.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final hosting = json['hosting'] as Map<String, dynamic>;
      final rules = (hosting['headers'] as List).cast<Map<String, dynamic>>();

      Map<String, String> headersFor(String source) {
        final rule = rules.firstWhere((r) => r['source'] == source);
        final list = (rule['headers'] as List).cast<Map<String, dynamic>>();
        return {for (final h in list) h['key'] as String: h['value'] as String};
      }

      final globalHeaders = headersFor('**');
      expect(globalHeaders['Cross-Origin-Opener-Policy'], 'same-origin');
      expect(globalHeaders['Cross-Origin-Embedder-Policy'], 'require-corp');
      expect(globalHeaders['Cross-Origin-Resource-Policy'], 'same-origin');

      final assetRule = rules.firstWhere(
        (r) => (r['source'] as String).contains('wasm|css'),
      );
      final assetHeaders = {
        for (final h
            in (assetRule['headers'] as List).cast<Map<String, dynamic>>())
          h['key'] as String: h['value'] as String,
      };
      expect(assetHeaders['Cross-Origin-Resource-Policy'], 'cross-origin');
      expect(assetHeaders['Access-Control-Allow-Origin'], '*');

      final entryRule = rules.firstWhere(
        (r) => (r['source'] as String).contains('main.dart.wasm'),
      );
      expect(
        entryRule['source'] as String,
        allOf(
          contains('firebase-messaging-sw.js'),
          contains('main.dart.js'),
          contains('main.dart.mjs'),
          contains('main.dart.wasm'),
        ),
      );
    });

    test(
      'firebase.json sets COOP same-origin, COEP require-corp, and non-immutable wasm caching',
      () {
        final json =
            jsonDecode(File('firebase.json').readAsStringSync())
                as Map<String, dynamic>;
        final hosting = json['hosting'] as Map<String, dynamic>;
        final rules = (hosting['headers'] as List).cast<Map<String, dynamic>>();

        Map<String, String> headersFor(String source) {
          final rule = rules.firstWhere((r) => r['source'] == source);
          final list = (rule['headers'] as List).cast<Map<String, dynamic>>();
          return {
            for (final h in list) h['key'] as String: h['value'] as String,
          };
        }

        final globalHeaders = headersFor('**');
        expect(globalHeaders['Cross-Origin-Opener-Policy'], 'same-origin');
        expect(globalHeaders['Cross-Origin-Embedder-Policy'], 'require-corp');
        expect(globalHeaders['Cross-Origin-Resource-Policy'], 'same-origin');

        final assetRule = rules.firstWhere(
          (r) => (r['source'] as String).contains('wasm|css'),
        );
        final assetHeaders = {
          for (final h
              in (assetRule['headers'] as List).cast<Map<String, dynamic>>())
            h['key'] as String: h['value'] as String,
        };
        expect(assetHeaders['Cross-Origin-Resource-Policy'], 'cross-origin');
        expect(assetHeaders['Access-Control-Allow-Origin'], '*');

        final entryRule = rules.firstWhere(
          (r) => (r['source'] as String).contains('main.dart.wasm'),
        );
        expect(
          entryRule['source'] as String,
          allOf(
            contains('firebase-messaging-sw.js'),
            contains('main.dart.js'),
            contains('main.dart.mjs'),
            contains('main.dart.wasm'),
          ),
        );
      },
    );
  });
}
