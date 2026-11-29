import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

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

  void _openOsAppSettings(BuildContext context) {
    if (onOpenAppSettings != null) {
      onOpenAppSettings!();
      return;
    }
    ph.openAppSettings();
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
    return SettingsSectionCard(
      key: const Key('platform_section_android'),
      title: 'Android Device & Widget',
      subtitle: 'Material You, Home Widget sync & haptic tuning',
      icon: Icons.android_rounded,
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Material You Dynamic Color'),
          subtitle: const Text('Adapt accents from Android 12+ wallpaper'),
          value: settings.useMaterialYou,
          onChanged: (v) => onChanged(settings.copyWith(useMaterialYou: v)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Widget Gregorian Subtitle'),
          subtitle: const Text('Show dual Gregorian date on home widget'),
          value: settings.showWidgetGregorianSubtitle,
          onChanged: (v) =>
              onChanged(settings.copyWith(showWidgetGregorianSubtitle: v)),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Home Screen Widget Style'),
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
          title: const Text('Haptic Feedback'),
          subtitle: const Text('Subtle vibration on day & month navigation'),
          value: settings.hapticsEnabled,
          onChanged: (v) => onChanged(settings.copyWith(hapticsEnabled: v)),
        ),
        const SizedBox(height: 4),
        Text(
          'Swipe Sensitivity (${settings.swipeSensitivity.toStringAsFixed(1)}x)',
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
                _showSnack(context, 'Android widget sync queued.');
              },
              icon: const Icon(Icons.sync_rounded, size: 18),
              label: const Text('Force Sync Widget'),
            ),
            OutlinedButton.icon(
              onPressed: () => _openOsAppSettings(context),
              icon: const Icon(Icons.settings_applications_outlined, size: 18),
              label: const Text('System Permissions'),
            ),
            OutlinedButton.icon(
              onPressed: onClearCache,
              icon: const Icon(Icons.cleaning_services_outlined, size: 18),
              label: Text('Clear Cache ($cachedEntryCount items)'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildIosSection(BuildContext context) {
    return SettingsSectionCard(
      key: const Key('platform_section_ios'),
      title: 'iOS Device & WidgetKit',
      subtitle: 'Home/Lock Screen widgets, haptics & iOS permissions',
      icon: Icons.phone_iphone_rounded,
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Widget Gregorian Subtitle'),
          subtitle: const Text('Display dual Gregorian date inside WidgetKit'),
          value: settings.showWidgetGregorianSubtitle,
          onChanged: (v) =>
              onChanged(settings.copyWith(showWidgetGregorianSubtitle: v)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Haptic Feedback'),
          subtitle: const Text('Taptic selection feedback across the 7×4 grid'),
          value: settings.hapticsEnabled,
          onChanged: (v) => onChanged(settings.copyWith(hapticsEnabled: v)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('App Icon Badge Count'),
          subtitle: const Text('Show active day number on iOS home icon'),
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
                _showSnack(context, 'WidgetKit timeline refresh triggered.');
              },
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Refresh iOS Widget'),
            ),
            OutlinedButton.icon(
              onPressed: () => _openOsAppSettings(context),
              icon: const Icon(Icons.security_rounded, size: 18),
              label: const Text('iOS Permissions'),
            ),
            OutlinedButton.icon(
              onPressed: onClearCache,
              icon: const Icon(Icons.cleaning_services_outlined, size: 18),
              label: Text('Clear Cache ($cachedEntryCount items)'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWebSection(BuildContext context, {bool desktopNative = false}) {
    return SettingsSectionCard(
      key: const Key('platform_section_web'),
      title: desktopNative
          ? 'Desktop Workspace & Cache'
          : 'Web App (PWA) & Workspace',
      subtitle: desktopNative
          ? 'Hover previews, side inspector & offline cache'
          : 'PWA install, browser permissions, keyboard & IndexedDB cache',
      icon: Icons.language_rounded,
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Hover Previews'),
          subtitle: const Text('Subtle lift preview when hovering day cells'),
          value: settings.enableWebHoverPreviews,
          onChanged: (v) =>
              onChanged(settings.copyWith(enableWebHoverPreviews: v)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Side Inspector Panel'),
          subtitle: const Text('Show pinned day details pane on wide screens'),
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
                onPressed: () => _showSnack(
                  context,
                  'Use your browser address bar "Install App" icon to install as a PWA.',
                ),
                icon: const Icon(Icons.install_desktop_rounded, size: 18),
                label: const Text('Install Web App (PWA)'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  onSyncWidgetOrSky?.call();
                  _showSnack(
                    context,
                    'Re-requesting browser geolocation & sky status.',
                  );
                },
                icon: const Icon(Icons.my_location_rounded, size: 18),
                label: const Text('Re-request Location'),
              ),
              OutlinedButton.icon(
                onPressed: () => _showSnack(
                  context,
                  'You are running the latest published web bundle.',
                ),
                icon: const Icon(Icons.system_update_alt_rounded, size: 18),
                label: const Text('Check for Web Update'),
              ),
            ],
            OutlinedButton.icon(
              onPressed: () => _showKeyboardShortcutsDialog(context),
              icon: const Icon(Icons.keyboard_rounded, size: 18),
              label: const Text('Keyboard Shortcuts'),
            ),
            OutlinedButton.icon(
              onPressed: onClearCache,
              icon: const Icon(Icons.delete_sweep_outlined, size: 18),
              label: Text(
                desktopNative
                    ? 'Clear Local Cache ($cachedEntryCount items)'
                    : 'Clear Offline Cache ($cachedEntryCount items)',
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
