import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

import '../../../../core/l10n/numeral_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/app_settings.dart';
import 'settings_section_card.dart';

/// Platform-gated hardware & OS configuration controls for Android, iOS, and Web.
///
/// Accepts optional [isWebOverride] and [platformOverride] so widget tests can
/// deterministically verify Android, iOS, and Web branches.
class PlatformSettingsSection extends StatelessWidget {
  const PlatformSettingsSection({
    super.key,
    required this.settings,
    required this.cachedEntryCount,
    required this.onChanged,
    required this.onClearCache,
    this.onSyncWidgetOrSky,
    this.onOpenAppSettings,
    this.isWebOverride,
    this.platformOverride,
  });

  final AppSettings settings;
  final int cachedEntryCount;
  final ValueChanged<AppSettings> onChanged;
  final VoidCallback onClearCache;
  final VoidCallback? onSyncWidgetOrSky;
  final VoidCallback? onOpenAppSettings;
  final bool? isWebOverride;
  final TargetPlatform? platformOverride;

  bool get _isWeb => isWebOverride ?? kIsWeb;
  TargetPlatform get _platform => platformOverride ?? defaultTargetPlatform;

  Future<void> _openOsAppSettings(BuildContext context) async {
    if (onOpenAppSettings != null) {
      onOpenAppSettings!();
      return;
    }
    if (_isWeb ||
        (_platform != TargetPlatform.android &&
            _platform != TargetPlatform.iOS)) {
      return;
    }
    try {
      await ph.openAppSettings();
    } catch (_) {
      // Safely ignore on unsupported targets or test bindings.
    }
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  void _showKeyboardShortcutsDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Web & Desktop Shortcuts'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ShortcutRow(keys: '← / →', description: 'Previous / Next Month'),
            _ShortcutRow(keys: 'T', description: 'Jump to Today'),
            _ShortcutRow(
              keys: 'PgUp / PgDn',
              description: 'Scroll Calendar Page',
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isWeb) {
      return _buildWebSection(context);
    }
    if (_platform == TargetPlatform.android) {
      return _buildAndroidSection(context);
    }
    if (_platform == TargetPlatform.iOS) {
      return _buildIosSection(context);
    }
    // Desktop native fallback (Windows / macOS / Linux) reuses safe desktop controls
    return _buildWebSection(context, desktopNative: true);
  }

  Widget _buildAndroidSection(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final sensStr = NumeralFormatter.format(
      settings.swipeSensitivity.toStringAsFixed(1),
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );
    final countStr = NumeralFormatter.formatInt(
      cachedEntryCount,
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );

    return SettingsSectionCard(
      key: const Key('platform_section_android'),
      title: l10n.platformAndroidTitle,
      subtitle: l10n.platformAndroidSubtitle,
      icon: Icons.android_rounded,
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.platformMaterialYou),
          subtitle: Text(l10n.platformMaterialYouDesc),
          value: settings.useMaterialYou,
          onChanged: (v) => onChanged(settings.copyWith(useMaterialYou: v)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.platformWidgetGreg),
          subtitle: Text(l10n.platformWidgetGregDesc),
          value: settings.showWidgetGregorianSubtitle,
          onChanged: (v) =>
              onChanged(settings.copyWith(showWidgetGregorianSubtitle: v)),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.platformWidgetStyle),
            const SizedBox(height: 6),
            DropdownButtonFormField<WidgetThemeStyle>(
              initialValue: settings.widgetThemeStyle,
              isExpanded: true,
              onChanged: (v) {
                if (v != null) {
                  onChanged(settings.copyWith(widgetThemeStyle: v));
                }
              },
              items: WidgetThemeStyle.values
                  .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                  .toList(),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.platformHaptics),
          subtitle: Text(l10n.platformHapticsDesc),
          value: settings.hapticsEnabled,
          onChanged: (v) => onChanged(settings.copyWith(hapticsEnabled: v)),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.platformSwipeSensitivity(sensStr),
          style: theme.textTheme.bodyMedium,
        ),
        Slider(
          value: settings.swipeSensitivity,
          min: 0.5,
          max: 2.0,
          divisions: 6,
          onChanged: (v) => onChanged(settings.copyWith(swipeSensitivity: v)),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () {
                onSyncWidgetOrSky?.call();
                _showSnack(context, l10n.platformForceSyncWidget);
              },
              icon: const Icon(Icons.sync_rounded, size: 18),
              label: Text(l10n.platformForceSyncWidget),
            ),
            OutlinedButton.icon(
              onPressed: () => _openOsAppSettings(context),
              icon: const Icon(Icons.settings_applications_outlined, size: 18),
              label: Text(l10n.platformSystemPermissions),
            ),
            OutlinedButton.icon(
              onPressed: onClearCache,
              icon: const Icon(Icons.cleaning_services_outlined, size: 18),
              label: Text(l10n.platformClearLocalCacheItems(countStr)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildIosSection(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final countStr = NumeralFormatter.formatInt(
      cachedEntryCount,
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );

    return SettingsSectionCard(
      key: const Key('platform_section_ios'),
      title: l10n.platformIosTitle,
      subtitle: l10n.platformIosSubtitle,
      icon: Icons.phone_iphone_rounded,
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.platformWidgetGreg),
          subtitle: Text(l10n.platformIosWidgetDesc),
          value: settings.showWidgetGregorianSubtitle,
          onChanged: (v) =>
              onChanged(settings.copyWith(showWidgetGregorianSubtitle: v)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.platformHaptics),
          subtitle: Text(l10n.platformIosHapticsDesc),
          value: settings.hapticsEnabled,
          onChanged: (v) => onChanged(settings.copyWith(hapticsEnabled: v)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.platformIosBadge),
          subtitle: Text(l10n.platformIosBadgeDesc),
          value: settings.showBadgeCount,
          onChanged: (v) => onChanged(settings.copyWith(showBadgeCount: v)),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () {
                onSyncWidgetOrSky?.call();
                _showSnack(context, l10n.platformIosRefreshWidget);
              },
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(l10n.platformIosRefreshWidget),
            ),
            OutlinedButton.icon(
              onPressed: () => _openOsAppSettings(context),
              icon: const Icon(Icons.security_rounded, size: 18),
              label: Text(l10n.platformIosPermissions),
            ),
            OutlinedButton.icon(
              onPressed: onClearCache,
              icon: const Icon(Icons.cleaning_services_outlined, size: 18),
              label: Text(l10n.platformClearLocalCacheItems(countStr)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWebSection(BuildContext context, {bool desktopNative = false}) {
    final l10n = AppLocalizations.of(context);
    final countStr = NumeralFormatter.formatInt(
      cachedEntryCount,
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );

    return SettingsSectionCard(
      key: const Key('platform_section_web'),
      title: desktopNative ? l10n.platformDesktopTitle : l10n.platformWebTitle,
      subtitle: desktopNative
          ? l10n.platformDesktopSubtitle
          : l10n.platformWebSubtitle,
      icon: Icons.language_rounded,
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.platformHoverPreviews),
          subtitle: Text(l10n.platformHoverPreviewsDesc),
          value: settings.enableWebHoverPreviews,
          onChanged: (v) =>
              onChanged(settings.copyWith(enableWebHoverPreviews: v)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.platformSideInspector),
          subtitle: Text(l10n.platformSideInspectorDesc),
          value: settings.enableSideInspectorPanel,
          onChanged: (v) =>
              onChanged(settings.copyWith(enableSideInspectorPanel: v)),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (!desktopNative) ...[
              OutlinedButton.icon(
                onPressed: () => _showSnack(context, l10n.platformInstallPwa),
                icon: const Icon(Icons.install_desktop_rounded, size: 18),
                label: Text(l10n.platformInstallPwa),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  onSyncWidgetOrSky?.call();
                  _showSnack(context, l10n.platformRerequestLocation);
                },
                icon: const Icon(Icons.my_location_rounded, size: 18),
                label: Text(l10n.platformRerequestLocation),
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    _showSnack(context, l10n.platformCheckWebUpdate),
                icon: const Icon(Icons.system_update_alt_rounded, size: 18),
                label: Text(l10n.platformCheckWebUpdate),
              ),
            ],
            OutlinedButton.icon(
              onPressed: () => _showKeyboardShortcutsDialog(context),
              icon: const Icon(Icons.keyboard_rounded, size: 18),
              label: Text(l10n.platformKeyboardShortcuts),
            ),
            OutlinedButton.icon(
              onPressed: onClearCache,
              icon: const Icon(Icons.delete_sweep_outlined, size: 18),
              label: Text(
                desktopNative
                    ? l10n.platformClearLocalCacheItems(countStr)
                    : l10n.platformClearOfflineCache(countStr),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ShortcutRow extends StatelessWidget {
  const _ShortcutRow({required this.keys, required this.description});

  final String keys;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Text(keys, style: theme.textTheme.labelSmall),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(description, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}
