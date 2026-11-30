import 'package:flutter_test/flutter_test.dart';

import 'package:cotsworth_calendar_app/core/l10n/numeral_formatter.dart';
import 'package:cotsworth_calendar_app/features/settings/domain/entities/app_settings.dart';

void main() {
  group('NumeralFormatter', () {
    test(
      'formats ASCII digits into Devanagari, Arabic-Indic, and Perso-Arabic',
      () {
        expect(
          NumeralFormatter.format(
            '13 / 28 — 2026',
            localeCode: AppLocaleCode.mr,
            script: NumeralScript.localeNative,
          ),
          equals('१३ / २८ — २०२६'),
        );
        expect(
          NumeralFormatter.format(
            '13 / 28 — 2026',
            localeCode: AppLocaleCode.ar,
            script: NumeralScript.localeNative,
          ),
          equals('١٣ / ٢٨ — ٢٠٢٦'),
        );
        expect(
          NumeralFormatter.format(
            '13 / 28 — 2026',
            localeCode: AppLocaleCode.ur,
            script: NumeralScript.localeNative,
          ),
          equals('۱۳ / ۲۸ — ۲۰۲۶'),
        );
      },
    );

    test('keeps Western digits unchanged for Western-digit locales', () {
      for (final loc in const [
        AppLocaleCode.en,
        AppLocaleCode.pt,
        AppLocaleCode.fr,
        AppLocaleCode.zh,
      ]) {
        expect(
          NumeralFormatter.formatInt(
            2026,
            localeCode: loc,
            script: NumeralScript.localeNative,
          ),
          equals('2026'),
        );
      }
    });

    test('normalizes native digits back to Western ASCII when Western script selected', () {
      expect(
        NumeralFormatter.format(
          '२८ ٢٠٢٦ ۲۰۲۶',
          localeCode: AppLocaleCode.ar,
          script: NumeralScript.western,
        ),
        equals('28 2026 2026'),
      );
    });
  });
}
