import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/motion_cubit.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../../shared/widgets/app_footer.dart';
import '../../../../shared/widgets/smooth_page_transitions.dart';
import '../../../auth/domain/auth_user.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../calendar/presentation/bloc/sky_cubit.dart';
import '../../../profile/profile_screen.dart';
import '../../data/legal_content.dart';
import '../../domain/entities/app_settings.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';
import '../widgets/legal_info_dialog.dart';
import '../widgets/platform_settings_section.dart';
import '../widgets/settings_section_card.dart';
import '../widgets/theme_preset_picker.dart';

/// Responsive cross-platform Settings page wired to [SettingsCubit],
/// separating Firestore cloud-synced preferences from device-local settings.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, this.isWebOverride, this.platformOverride});

  final bool? isWebOverride;
  final TargetPlatform? platformOverride;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _solLabelCtrl;
  late final TextEditingController _manualCityCtrl;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsCubit>().current;
    _solLabelCtrl = TextEditingController(text: settings.customSolLabel);
    _manualCityCtrl = TextEditingController(text: settings.manualCity);
  }

  @override
  void dispose() {
    _solLabelCtrl.dispose();
    _manualCityCtrl.dispose();
    super.dispose();
  }

  void _openProfile(BuildContext context) {
    context.read<AuthCubit>().clearMessages();
    final reduce = MotionCubit.shouldReduceMotion(context, listen: false);
    Navigator.of(context).push(
      SmoothSlideFadeRoute<void>(
        reduceMotion: reduce,
        builder: (_) => const ProfileScreen(),
      ),
    );
  }

  void _showExportDialog(BuildContext context, SettingsCubit cubit) {
    final jsonBundle = cubit.exportSettingsAndHistoryJson();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Export Settings & History (.json)'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460, maxHeight: 280),
          child: SingleChildScrollView(
            child: SelectableText(
              jsonBundle,
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: jsonBundle));
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    content: Text('Export JSON copied to clipboard'),
                    behavior: SnackBarBehavior.floating,
                    duration: Duration(seconds: 3),
                  ),
                );
            },
            icon: const Icon(Icons.copy_rounded, size: 17),
            label: const Text('Copy JSON'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAboutDeveloperDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('About Developer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              LegalContent.developerName,
              style: Theme.of(ctx).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            const Text(
              'Architect & creator of the cross-platform 13-Months Cotsworth Calendar app built with Flutter, BLoC, and Firebase.',
            ),
            const SizedBox(height: 12),
            Text(
              'GitHub: ${LegalContent.githubProfileUrl}',
              style: Theme.of(ctx).textTheme.bodySmall
                  ?.copyWith(color: Theme.of(ctx).colorScheme.primary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              launchUrl(
                Uri.parse(LegalContent.githubProfileUrl),
                mode: LaunchMode.externalApplication,
              );
            },
            child: const Text('Open GitHub'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showBugReportDialog(BuildContext context) {
    final subjectCtrl = TextEditingController(
      text: 'Bug Report / Feedback — Cotsworth Calendar',
    );
    final bodyCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Help & Report a Bug'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Send directly to ${LegalContent.supportEmailPrimary} (${LegalContent.supportEmailSecondary})',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: subjectCtrl,
              decoration: const InputDecoration(labelText: 'Subject'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: bodyCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Describe issue or feedback',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: () {
              final uri = Uri(
                scheme: 'mailto',
                path: LegalContent.supportEmailPrimary,
                queryParameters: {
                  'cc': LegalContent.supportEmailSecondary,
                  'subject': subjectCtrl.text.trim(),
                  'body': bodyCtrl.text.trim(),
                },
              );
              launchUrl(uri, mode: LaunchMode.externalApplication);
              Navigator.of(ctx).pop();
            },
            icon: const Icon(Icons.email_outlined, size: 17),
            label: const Text('Compose Email'),
          ),
        ],
      ),
    ).then((_) {
      subjectCtrl.dispose();
      bodyCtrl.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screen = ResponsiveLayout.of(context);
    final isWide = screen != ScreenSizeClass.mobile;
    final horizontalPad = screen == ScreenSizeClass.mobile ? 12.0 : 24.0;

    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settingsState) {
        final cubit = context.read<SettingsCubit>();
        final s = settingsState.settings;
        final authState = context.watch<AuthCubit>().state;
        final AuthUser? user = authState is AuthAuthenticated
            ? authState.user
            : null;

        final accountSection = _buildAccountSection(
          context,
          user: user,
          settingsState: settingsState,
          cubit: cubit,
        );
        final displaySection = _buildCalendarDisplaySection(context, s, cubit);
        final skySection = _buildSkySection(context, s, cubit);
        final appearanceSection = _buildAppearanceSection(context, s, cubit);
        final languageSection = _buildLanguageSection(context, s, cubit);
        final trackersAiSection = _buildTrackersAiSection(context, s, cubit);
        final notificationsSection = _buildNotificationsSection(
          context,
          s,
          cubit,
        );
        final platformSection = PlatformSettingsSection(
          settings: s,
          cachedEntryCount: settingsState.cachedEntryCount,
          onChanged: (next) => cubit.updateSettings((_) => next),
          onClearCache: () => cubit.clearLocalCache(),
          onSyncWidgetOrSky: () => context.read<SkyCubit>().loadLiveSky(
            requestPermission: true,
            forceWeatherRefresh: true,
          ),
          isWebOverride: widget.isWebOverride,
          platformOverride: widget.platformOverride,
        );
        final legalSection = _buildHelpLegalSection(context);

        return SingleChildScrollView(
          padding: EdgeInsetsDirectional.fromSTEB(
            horizontalPad,
            16,
            horizontalPad,
            20,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Settings',
                      style: theme.textTheme.headlineLarge?.copyWith(
                        fontSize: screen == ScreenSizeClass.desktop ? 26 : 22,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Customize calendar display, lunar sync, localization, and platform preferences.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (settingsState.statusMessage != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      key: const Key('settings_status_banner'),
                      padding: const EdgeInsetsDirectional.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.tertiary.withAlpha(24),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: theme.colorScheme.tertiary.withAlpha(90),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 18,
                            color: theme.colorScheme.tertiary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              settingsState.statusMessage!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.tertiary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  if (!isWide) ...[
                    accountSection,
                    appearanceSection,
                    displaySection,
                    skySection,
                    languageSection,
                    trackersAiSection,
                    notificationsSection,
                    platformSection,
                    legalSection,
                  ] else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              accountSection,
                              appearanceSection,
                              languageSection,
                              trackersAiSection,
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            children: [
                              displaySection,
                              skySection,
                              notificationsSection,
                              platformSection,
                              legalSection,
                            ],
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 16),
                  const AppFooter(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAccountSection(
    BuildContext context, {
    required AuthUser? user,
    required SettingsState settingsState,
    required SettingsCubit cubit,
  }) {
    final theme = Theme.of(context);
    final isGuest = user?.isGuest ?? true;

    return SettingsSectionCard(
      title: 'Account & Cloud Sync',
      subtitle: settingsState.isCloudSynced
          ? 'Synced to users/${user?.uid ?? ''}/settings/preferences'
          : 'Saved locally on device (Guest / Offline)',
      icon: Icons.cloud_sync_outlined,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: theme.colorScheme.primary.withAlpha(28),
            foregroundColor: theme.colorScheme.primary,
            child: Text(user?.initials ?? 'G'),
          ),
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  user?.username ?? 'Guest',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (!isGuest && (user?.emailVerified ?? false))
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6),
                  child: Icon(
                    Icons.verified_rounded,
                    size: 16,
                    color: AppTheme.verifiedGreen(context),
                  ),
                ),
            ],
          ),
          subtitle: Text(
            user?.accountSubtitle ?? 'Local Guest Session',
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => _openProfile(context),
        ),
        if (isGuest) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsetsDirectional.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withAlpha(90),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Temporary Guest Mode is active. Sign out and create a Firebase account to enable cross-device sync.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              key: const Key('settings_clear_cache_button'),
              onPressed: () => cubit.clearLocalCache(),
              icon: const Icon(Icons.cleaning_services_outlined, size: 17),
              label: Text(
                'Clear Local Cache (${settingsState.cachedEntryCount})',
              ),
            ),
            OutlinedButton.icon(
              key: const Key('settings_export_data_button'),
              onPressed: () => _showExportDialog(context, cubit),
              icon: const Icon(Icons.download_outlined, size: 17),
              label: const Text('Export Data'),
            ),
            OutlinedButton.icon(
              key: const Key('settings_sign_out_button'),
              onPressed: () => context.read<AuthCubit>().logout(),
              icon: const Icon(Icons.logout_rounded, size: 17),
              label: const Text('Sign Out'),
            ),
            FilledButton.tonalIcon(
              key: const Key('settings_manage_account_button'),
              onPressed: () => _openProfile(context),
              icon: const Icon(Icons.manage_accounts_outlined, size: 17),
              label: const Text('Profile & Delete Account'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCalendarDisplaySection(
    BuildContext context,
    AppSettings s,
    SettingsCubit cubit,
  ) {
    return SettingsSectionCard(
      title: 'Calendar & Date Display',
      subtitle: '13×28 cell metadata, Sol naming, festivals & share format',
      icon: Icons.calendar_view_month_rounded,
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Gregorian Dual-Date Subtitles'),
          subtitle: const Text(
            'Display Gregorian month & day inside 7×4 tiles',
          ),
          value: s.showGregorianSubtitles,
          onChanged: (v) => cubit.updateSettings(
            (x) => x.copyWith(showGregorianSubtitles: v),
          ),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('24-Hour Clock'),
          subtitle: const Text('Use 24h time for sunrise, sunset & reminders'),
          value: s.use24HourFormat,
          onChanged: (v) =>
              cubit.updateSettings((x) => x.copyWith(use24HourFormat: v)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Indian Festivals & Purnima Markers'),
          subtitle: const Text('Highlight Full Moon & festival days'),
          value: s.showIndianFestivalsAndPurnima,
          onChanged: (v) => cubit.updateSettings(
            (x) => x.copyWith(showIndianFestivalsAndPurnima: v),
          ),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Year Day & Leap Day Celebrations'),
          subtitle: const Text('Enable special intercalary banners & badges'),
          value: s.celebrateIntercalaryDays,
          onChanged: (v) => cubit.updateSettings(
            (x) => x.copyWith(celebrateIntercalaryDays: v),
          ),
        ),
        const SizedBox(height: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Copy / Share Date Format',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<DateShareFormat>(
              initialValue: s.dateShareFormat,
              isExpanded: true,
              onChanged: (v) {
                if (v != null) {
                  cubit.updateSettings((x) => x.copyWith(dateShareFormat: v));
                }
              },
              items: DateShareFormat.values
                  .map((f) => DropdownMenuItem(value: f, child: Text(f.label)))
                  .toList(),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const SizedBox(height: 6),
        TextField(
          key: const Key('settings_custom_sol_input'),
          controller: _solLabelCtrl,
          maxLength: 24,
          decoration: const InputDecoration(
            labelText: 'Custom Month 7 (Sol) Display Name',
            hintText: 'Sol',
            counterText: '',
            prefixIcon: Icon(Icons.wb_sunny_outlined),
          ),
          onSubmitted: (val) => cubit.updateSettings(
            (x) => x.copyWith(customSolLabel: val.trim()),
            statusMessage: 'Updated Month 7 display label.',
          ),
          onChanged: (val) =>
              cubit.updateSettings((x) => x.copyWith(customSolLabel: val)),
        ),
      ],
    );
  }

  Widget _buildSkySection(
    BuildContext context,
    AppSettings s,
    SettingsCubit cubit,
  ) {
    return SettingsSectionCard(
      title: 'Sky, Lunar & Weather Header',
      subtitle: 'Auto solar day/night switching, units & hemisphere',
      icon: Icons.nights_stay_outlined,
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Auto Daylight Theme'),
          subtitle: const Text(
            'Switch between Light by day and Dark by night automatically',
          ),
          value: s.themeModePref == AppThemePreference.autoDaylight,
          onChanged: (v) => cubit.setThemePreference(
            v ? AppThemePreference.autoDaylight : AppThemePreference.dark,
          ),
        ),
        const SizedBox(height: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Location Source',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            SegmentedButton<SkyLocationMode>(
              showSelectedIcon: false,
              segments: SkyLocationMode.values
                  .map((m) => ButtonSegment(value: m, label: Text(m.label)))
                  .toList(),
              selected: {s.locationMode},
              onSelectionChanged: (set) => cubit.updateSettings(
                (x) => x.copyWith(locationMode: set.first),
              ),
            ),
          ],
        ),
        if (s.locationMode == SkyLocationMode.manualCity) ...[
          const SizedBox(height: 10),
          TextField(
            controller: _manualCityCtrl,
            decoration: const InputDecoration(
              labelText: 'Manual City Name',
              hintText: 'e.g., Pune, London, Tokyo',
              prefixIcon: Icon(Icons.location_city_outlined),
            ),
            onChanged: (val) =>
                cubit.updateSettings((x) => x.copyWith(manualCity: val)),
          ),
        ],
        const SizedBox(height: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Temperature Unit',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            SegmentedButton<TemperatureUnit>(
              showSelectedIcon: false,
              segments: TemperatureUnit.values
                  .map((u) => ButtonSegment(value: u, label: Text(u.symbol)))
                  .toList(),
              selected: {s.temperatureUnit},
              onSelectionChanged: (set) => cubit.updateSettings(
                (x) => x.copyWith(temperatureUnit: set.first),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Lunar Hemisphere Orientation',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<LunarHemisphere>(
              initialValue: s.lunarHemisphere,
              isExpanded: true,
              onChanged: (v) {
                if (v != null) {
                  cubit.updateSettings((x) => x.copyWith(lunarHemisphere: v));
                }
              },
              items: LunarHemisphere.values
                  .map((h) => DropdownMenuItem(value: h, child: Text(h.label)))
                  .toList(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAppearanceSection(
    BuildContext context,
    AppSettings s,
    SettingsCubit cubit,
  ) {
    final theme = Theme.of(context);
    return SettingsSectionCard(
      title: 'Appearance & Performance',
      subtitle: 'Theme strategy, color palettes, grid density & 60 FPS motion',
      icon: Icons.palette_outlined,
      children: [
        Text('Theme Mode', style: theme.textTheme.labelMedium),
        const SizedBox(height: 8),
        SegmentedButton<AppThemePreference>(
          showSelectedIcon: false,
          segments: AppThemePreference.values
              .map(
                (p) => ButtonSegment<AppThemePreference>(
                  value: p,
                  label: Text(
                    p.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          selected: {s.themeModePref},
          onSelectionChanged: (set) => cubit.setThemePreference(set.first),
        ),
        const SizedBox(height: 14),
        Text('Color Palette Preset', style: theme.textTheme.labelMedium),
        const SizedBox(height: 8),
        ThemePresetPicker(
          selected: s.palettePreset,
          onSelected: (preset) => cubit.setPalettePreset(preset),
        ),
        const SizedBox(height: 12),
        Text('Calendar Grid Density', style: theme.textTheme.labelMedium),
        const SizedBox(height: 8),
        SegmentedButton<CalendarGridDensity>(
          showSelectedIcon: false,
          segments: CalendarGridDensity.values
              .map((d) => ButtonSegment(value: d, label: Text(d.label)))
              .toList(),
          selected: {s.gridDensity},
          onSelectionChanged: (set) =>
              cubit.updateSettings((x) => x.copyWith(gridDensity: set.first)),
        ),
        const SizedBox(height: 6),
        SwitchListTile.adaptive(
          key: const Key('settings_reduce_motion_switch'),
          contentPadding: EdgeInsets.zero,
          title: const Text('Reduced Motion / 60 FPS Mode'),
          subtitle: const Text(
            'Minimize continuous Lottie/shader effects for smooth battery life',
          ),
          value: s.reduceMotion,
          onChanged: (v) => cubit.setReduceMotion(v),
        ),
      ],
    );
  }

  Widget _buildLanguageSection(
    BuildContext context,
    AppSettings s,
    SettingsCubit cubit,
  ) {
    return SettingsSectionCard(
      title: 'Language & Localization',
      subtitle: 'Supports LTR & automatic RTL mirroring (Urdu, Arabic)',
      icon: Icons.translate_rounded,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  'App Language',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text(
                  s.isRtl ? 'RTL Layout Enabled' : 'LTR Layout Active',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<AppLocaleCode>(
              key: const Key('settings_language_dropdown'),
              initialValue: s.localeCode,
              isExpanded: true,
              onChanged: (v) {
                if (v != null) cubit.setLocaleCode(v);
              },
              items: AppLocaleCode.values
                  .map(
                    (loc) => DropdownMenuItem(
                      value: loc,
                      child: Text(
                        loc.displayName,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text('Numeral Script', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        SegmentedButton<NumeralScript>(
          showSelectedIcon: false,
          segments: NumeralScript.values
              .map((n) => ButtonSegment(value: n, label: Text(n.label)))
              .toList(),
          selected: {s.numeralScript},
          onSelectionChanged: (set) => cubit.setNumeralScript(set.first),
        ),
      ],
    );
  }

  Widget _buildTrackersAiSection(
    BuildContext context,
    AppSettings s,
    SettingsCubit cubit,
  ) {
    return SettingsSectionCard(
      title: 'Trackers & Firebase AI Logic',
      subtitle: '28-day habit cycle grouping & on-device hybrid AI',
      icon: Icons.auto_awesome_outlined,
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('4-Week Cycle Grouping'),
          subtitle: const Text('Group 28-day trackers into four 7-day sprints'),
          value: s.groupCycleWeeks,
          onChanged: (v) =>
              cubit.updateSettings((x) => x.copyWith(groupCycleWeeks: v)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Preserve Streaks on Intercalary Days'),
          subtitle: const Text('Exclude Year Day & Leap Day from habit breaks'),
          value: s.preserveStreakOnIntercalary,
          onChanged: (v) => cubit.updateSettings(
            (x) => x.copyWith(preserveStreakOnIntercalary: v),
          ),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('AI Quick-Add & 28-Day Briefing'),
          subtitle: const Text(
            'Enable smart Firebase AI scheduling assistance',
          ),
          value: s.enableAiFeatures,
          onChanged: (v) =>
              cubit.updateSettings((x) => x.copyWith(enableAiFeatures: v)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Prefer On-Device Hybrid Inference'),
          subtitle: const Text('Run local heuristics before cloud prompts'),
          value: s.preferOnDeviceAi,
          onChanged: s.enableAiFeatures
              ? (v) =>
                    cubit.updateSettings((x) => x.copyWith(preferOnDeviceAi: v))
              : null,
        ),
      ],
    );
  }

  Widget _buildNotificationsSection(
    BuildContext context,
    AppSettings s,
    SettingsCubit cubit,
  ) {
    return SettingsSectionCard(
      title: 'Notifications & Reminders',
      subtitle: 'Event lead times, morning digest & special day alerts',
      icon: Icons.notifications_active_outlined,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Default Event Reminder',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<EventReminderOffset>(
              initialValue: s.defaultReminderOffset,
              isExpanded: true,
              onChanged: (v) {
                if (v != null) {
                  cubit.updateSettings(
                    (x) => x.copyWith(defaultReminderOffset: v),
                  );
                }
              },
              items: EventReminderOffset.values
                  .map((o) => DropdownMenuItem(value: o, child: Text(o.label)))
                  .toList(),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Daily Cotsworth Morning Digest'),
          subtitle: const Text('Morning summary with Cotsworth & lunar phase'),
          value: s.dailyCotsworthDigest,
          onChanged: (v) =>
              cubit.updateSettings((x) => x.copyWith(dailyCotsworthDigest: v)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Special Day Countdowns'),
          subtitle: const Text(
            'Purnima, festivals, Year Day & Leap Day alerts',
          ),
          value: s.specialDayAlerts,
          onChanged: (v) =>
              cubit.updateSettings((x) => x.copyWith(specialDayAlerts: v)),
        ),
      ],
    );
  }

  Widget _buildHelpLegalSection(BuildContext context) {
    return SettingsSectionCard(
      title: 'Help, About & Legal',
      subtitle: 'Version 1.0.0+1 · Apache License 2.0',
      icon: Icons.help_outline_rounded,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.bug_report_outlined),
          title: const Text('Help & Report a Bug'),
          subtitle: const Text(LegalContent.supportEmailPrimary),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => _showBugReportDialog(context),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.code_rounded),
          title: const Text('About Developer'),
          subtitle: const Text(LegalContent.developerName),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => _showAboutDeveloperDialog(context),
        ),
        const Divider(),
        ListTile(
          key: const Key('settings_terms_tile'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.gavel_rounded),
          title: const Text('Terms & Conditions'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () =>
              LegalInfoDialog.show(context, initialTab: LegalDocumentTab.terms),
        ),
        ListTile(
          key: const Key('settings_privacy_tile'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.privacy_tip_outlined),
          title: const Text('Privacy Policy'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => LegalInfoDialog.show(
            context,
            initialTab: LegalDocumentTab.privacy,
          ),
        ),
        ListTile(
          key: const Key('settings_license_tile'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.workspace_premium_outlined),
          title: const Text('License Info'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => LegalInfoDialog.show(
            context,
            initialTab: LegalDocumentTab.license,
          ),
        ),
      ],
    );
  }
}
