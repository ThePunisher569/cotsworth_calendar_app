import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ARB Completeness & Domain Purity', () {
    const locales = ['en', 'ur', 'ar', 'pt', 'fr', 'zh', 'mr'];

    test('all 7 ARB files share identical keys and placeholder signatures', () {
      final enFile = File('lib/l10n/app_en.arb');
      expect(enFile.existsSync(), isTrue);
      final enMap =
          jsonDecode(enFile.readAsStringSync()) as Map<String, dynamic>;
      final templateKeys = enMap.keys.where((k) => !k.startsWith('@')).toSet();

      final placeholderRegex = RegExp(r'\{(\w+)\}');
      final expectedPlaceholders = <String, Set<String>>{
        for (final key in templateKeys)
          key: placeholderRegex
              .allMatches('${enMap[key]}')
              .map((m) => m.group(1)!)
              .toSet(),
      };

      for (final loc in locales) {
        final file = File('lib/l10n/app_$loc.arb');
        expect(file.existsSync(), isTrue, reason: 'Missing ARB for $loc');
        final map = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
        final locKeys = map.keys.where((k) => !k.startsWith('@')).toSet();

        expect(
          locKeys.difference(templateKeys),
          isEmpty,
          reason: '$loc has extra keys not in template',
        );
        expect(
          templateKeys.difference(locKeys),
          isEmpty,
          reason: '$loc is missing template keys',
        );

        for (final key in templateKeys) {
          final val = map[key];
          expect(val, isA<String>(), reason: '$loc.$key must be a string');
          expect(
            (val as String).trim(),
            isNotEmpty,
            reason: '$loc.$key must not be empty',
          );
          final actualPlaceholders = placeholderRegex
              .allMatches(val)
              .map((m) => m.group(1)!)
              .toSet();
          expect(
            actualPlaceholders,
            equals(expectedPlaceholders[key]),
            reason: 'Placeholder mismatch for $loc.$key',
          );
        }
      }
    });

    test('lib/core/calendar_engine remains 100% pure Dart', () {
      final engineDir = Directory('lib/core/calendar_engine');
      expect(engineDir.existsSync(), isTrue);
      final dartFiles = engineDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'));

      for (final file in dartFiles) {
        final src = file.readAsStringSync();
        expect(src.contains('package:flutter/'), isFalse, reason: file.path);
        expect(
          src.contains('package:material_ui/'),
          isFalse,
          reason: file.path,
        );
        expect(src.contains('app_localizations'), isFalse, reason: file.path);
        expect(src.contains('firebase_'), isFalse, reason: file.path);
      }
    });
  });
}
