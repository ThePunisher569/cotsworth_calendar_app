import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/utils/app_constants.dart';
import '../../l10n/app_localizations.dart';

/// Identifies each supported distribution target in [PlatformDownloadsDialog].
enum AppDistributionPlatform { web, android, ios, windows, macos, linux }

/// Dialog presenting direct multi-platform downloads and the canonical
/// Firebase Hosting Web App share link, hiding whichever platform the user
/// is already running on.
class PlatformDownloadsDialog extends StatelessWidget {
  const PlatformDownloadsDialog({
    super.key,
    this.overrideIsWeb,
    this.overrideTargetPlatform,
    this.onLaunchUrl,
    this.onCopyUrl,
  });

  final bool? overrideIsWeb;
  final TargetPlatform? overrideTargetPlatform;
  final Future<bool> Function(Uri uri)? onLaunchUrl;
  final Future<void> Function(String text)? onCopyUrl;

  /// Opens [PlatformDownloadsDialog] using Material adaptive presentation.
  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => const PlatformDownloadsDialog(),
    );
  }

  /// Resolves the active platform so it can be hidden from redundant entries.
  AppDistributionPlatform _activePlatform() {
    if (overrideIsWeb ?? kIsWeb) {
      return AppDistributionPlatform.web;
    }
    final platform = overrideTargetPlatform ?? defaultTargetPlatform;
    return switch (platform) {
      TargetPlatform.android => AppDistributionPlatform.android,
      TargetPlatform.iOS => AppDistributionPlatform.ios,
      TargetPlatform.windows => AppDistributionPlatform.windows,
      TargetPlatform.macOS => AppDistributionPlatform.macos,
      TargetPlatform.linux => AppDistributionPlatform.linux,
      TargetPlatform.fuchsia => AppDistributionPlatform.android,
    };
  }

  Future<void> _launch(BuildContext context, Uri uri) async {
    try {
      if (onLaunchUrl != null) {
        await onLaunchUrl!(uri);
      } else {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      // Best-effort launch across desktop/web runners.
    }
  }

  Future<void> _copyWebLink(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final copiedText = AppLocalizations.of(context).platformWebLinkCopied;
    if (onCopyUrl != null) {
      await onCopyUrl!(AppConstants.webAppUrl);
    } else {
      await Clipboard.setData(
        const ClipboardData(text: AppConstants.webAppUrl),
      );
    }
    if (!context.mounted) return;
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(copiedText),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final active = _activePlatform();
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final trailingArrow = Icon(
      isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
    );

    final allTargets =
        <
          ({
            AppDistributionPlatform platform,
            IconData icon,
            String label,
            String subtitle,
            String url,
          })
        >[
          (
            platform: AppDistributionPlatform.web,
            icon: Icons.public_rounded,
            label: l10n.platformOpenWeb,
            subtitle: AppConstants.webAppUrl,
            url: AppConstants.webAppUrl,
          ),
          (
            platform: AppDistributionPlatform.android,
            icon: Icons.android_rounded,
            label: l10n.platformDownloadAndroid,
            subtitle: 'GitHub Release (.apk)',
            url: AppConstants.githubReleasesUrl,
          ),
          (
            platform: AppDistributionPlatform.ios,
            icon: Icons.phone_iphone_rounded,
            label: l10n.platformDownloadIos,
            subtitle: 'IPA Release',
            url: AppConstants.githubReleasesUrl,
          ),
          (
            platform: AppDistributionPlatform.windows,
            icon: Icons.window_rounded,
            label: l10n.platformDownloadWindows,
            subtitle: 'Windows x64 (.zip)',
            url: AppConstants.githubReleasesUrl,
          ),
          (
            platform: AppDistributionPlatform.macos,
            icon: Icons.laptop_mac_rounded,
            label: l10n.platformDownloadMacos,
            subtitle: 'macOS (.zip / .dmg)',
            url: AppConstants.githubReleasesUrl,
          ),
          (
            platform: AppDistributionPlatform.linux,
            icon: Icons.terminal_rounded,
            label: l10n.platformDownloadLinux,
            subtitle: 'Linux x64 (.tar.gz)',
            url: AppConstants.githubReleasesUrl,
          ),
        ];

    final visibleTargets = allTargets
        .where((entry) => entry.platform != active)
        .toList(growable: false);

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.devices_rounded, color: colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(l10n.platformDownloadsTitle)),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.platformDownloadsSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withAlpha(110),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SelectableText(
                      AppConstants.webAppUrl,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          key: const Key('copy_web_app_link_button'),
                          onPressed: () => _copyWebLink(context),
                          icon: const Icon(Icons.copy_rounded, size: 17),
                          label: Text(l10n.platformCopyWebLink),
                        ),
                        OutlinedButton.icon(
                          key: const Key('open_web_intro_button'),
                          onPressed: () => _launch(
                            context,
                            Uri.parse(AppConstants.introWebUrl),
                          ),
                          icon: const Icon(Icons.open_in_new_rounded, size: 17),
                          label: Text(l10n.platformOpenIntroWeb),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              for (final item in visibleTargets)
                ListTile(
                  key: Key('download_option_${item.platform.name}'),
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: Icon(item.icon, color: colorScheme.primary),
                  title: Text(item.label),
                  subtitle: Text(item.subtitle),
                  trailing: trailingArrow,
                  onTap: () => _launch(context, Uri.parse(item.url)),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionClose),
        ),
      ],
    );
  }
}
