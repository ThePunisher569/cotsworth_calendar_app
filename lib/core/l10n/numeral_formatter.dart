import '../../features/settings/domain/entities/app_settings.dart';

/// Multi-script digit formatter transforming ASCII `0–9` numerals into
/// script-native digits when [NumeralScript.localeNative] is selected.
abstract final class NumeralFormatter {
  static const List<String> _devanagari = [
    '०',
    '१',
    '२',
    '३',
    '४',
    '५',
    '६',
    '७',
    '८',
    '९',
  ];

  static const List<String> _arabicIndic = [
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];

  static const List<String> _urduPersoArabic = [
    '۰',
    '۱',
    '۲',
    '۳',
    '۴',
    '۵',
    '۶',
    '۷',
    '۸',
    '۹',
  ];

  /// Formats [input] digits using [localeCode] and [script].
  ///
  /// When [NumeralScript.western] is chosen, native Arabic-Indic, Perso-Arabic,
  /// or Devanagari digits returned by platform `intl` formatters are normalized
  /// back to ASCII `0–9`.
  static String format(
    String input, {
    required AppLocaleCode localeCode,
    required NumeralScript script,
  }) {
    if (script == NumeralScript.western) {
      return _normalizeToWestern(input);
    }
    final List<String>? mapping = switch (localeCode) {
      AppLocaleCode.mr => _devanagari,
      AppLocaleCode.ar => _arabicIndic,
      AppLocaleCode.ur => _urduPersoArabic,
      _ => null,
    };
    if (mapping == null) return _normalizeToWestern(input);

    final out = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= 48 && rune <= 57) {
        out.write(mapping[rune - 48]);
      } else {
        out.writeCharCode(rune);
      }
    }
    return out.toString();
  }

  static String _normalizeToWestern(String input) {
    final out = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= 0x0966 && rune <= 0x096F) {
        out.writeCharCode(48 + (rune - 0x0966));
      } else if (rune >= 0x0660 && rune <= 0x0669) {
        out.writeCharCode(48 + (rune - 0x0660));
      } else if (rune >= 0x06F0 && rune <= 0x06F9) {
        out.writeCharCode(48 + (rune - 0x06F0));
      } else {
        out.writeCharCode(rune);
      }
    }
    return out.toString();
  }

  /// Convenience wrapper formatting an integer [value].
  static String formatInt(
    int value, {
    required AppLocaleCode localeCode,
    required NumeralScript script,
  }) => format('$value', localeCode: localeCode, script: script);
}
