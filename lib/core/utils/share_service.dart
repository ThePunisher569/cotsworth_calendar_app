import 'package:share_plus/share_plus.dart';

/// Platform share sheet abstraction backed by `share_plus`, with test override support.
abstract final class ShareService {
  static Future<void> Function(String text, {String? subject})?
  testShareOverride;

  static Future<void> shareText(String text, {String? subject}) async {
    if (testShareOverride != null) {
      await testShareOverride!(text, subject: subject);
      return;
    }
    try {
      await SharePlus.instance.share(ShareParams(text: text, subject: subject));
    } catch (_) {
      // Fall back quietly if platform lacks a share target (e.g. headless test).
    }
  }
}
