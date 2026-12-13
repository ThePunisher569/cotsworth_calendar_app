import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/numeral_formatter.dart';
import '../../../../core/network/location_geocoding_service.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/permissions/location_notice_handler.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/motion_cubit.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_footer.dart';
import '../../../../shared/widgets/platform_downloads_dialog.dart';
import '../../../../shared/widgets/smooth_page_transitions.dart';
import '../../../auth/domain/auth_user.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../calendar/presentation/bloc/sky_cubit.dart';
import '../../../intro/intro_screen.dart';
import '../../../profile/presentation/widgets/saved_location_card.dart';
import '../../../profile/profile_screen.dart';
import '../../../tracker/presentation/bloc/tracker_cubit.dart';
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
  final LocationGeocodingService _geocodingService = LocationGeocodingService();
  Timer? _cityDebounce;
  List<CityLocationOption> _citySuggestions = const [];
  bool _showCitySuggestions = false;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsCubit>().current;
    _solLabelCtrl = TextEditingController(text: settings.customSolLabel);
    _manualCityCtrl = TextEditingController(text: settings.manualCity);
  }

  @override
  void dispose() {
    _cityDebounce?.cancel();
    _solLabelCtrl.dispose();
    _manualCityCtrl.dispose();
    super.dispose();
  }

  void _onManualCityTyped(String value, SettingsCubit cubit) {
    cubit.updateSettings((x) => x.copyWith(manualCity: value));
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _cityDebounce?.cancel();
      setState(() {
        _citySuggestions = const [];
        _showCitySuggestions = false;
      });
      return;
    }

    final instantMatches = _geocodingService.matchOffline(trimmed);
    setState(() {
      _citySuggestions = instantMatches;
      _showCitySuggestions = true;
    });

    _cityDebounce?.cancel();
    _cityDebounce = Timer(const Duration(milliseconds: 300), () async {
      final liveMatches = await _geocodingService.search(trimmed);
      if (!mounted) return;
      if (_manualCityCtrl.text.trim() == trimmed) {
        setState(() {
          _citySuggestions = liveMatches;
          _showCitySuggestions = liveMatches.isNotEmpty;
        });
      }
    });
  }

  Future<void> _selectCitySuggestion(
    BuildContext context,
    CityLocationOption option,
    SettingsCubit cubit,
  ) async {
    final l10n = AppLocalizations.of(context);
    _manualCityCtrl.text = option.displayName;
    setState(() {
      _citySuggestions = const [];
      _showCitySuggestions = false;
    });
    await cubit.updateSettings(
      (x) => x.copyWith(manualCity: option.displayName),
      statusMessage: l10n.settingsLocationApplied(option.displayName),
    );
    if (!context.mounted) return;
    try {
      await context.read<SkyCubit>().applyManualLocation(
        latitude: option.latitude,
        longitude: option.longitude,
        label: option.displayName,
      );
    } catch (_) {
      // SkyCubit may not be mounted in standalone widget tests.
    }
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

  void _showImportDialog(BuildContext context, SettingsCubit cubit) {
    showDialog<void>(
      context: context,
      builder: (_) => _ImportDataDialog(
        cubit: cubit,
        onImported: () {
          if (!mounted) return;
          _solLabelCtrl.text = cubit.current.customSolLabel;
          _manualCityCtrl.text = cubit.current.manualCity;
        },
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
    final l10n = AppLocalizations.of(context);
    final screen = ResponsiveLayout.of(context);
    final isWide = screen != ScreenSizeClass.mobile;
    final horizontalPad = screen == ScreenSizeClass.mobile ? 12.0 : 24.0;

    return LocationNoticeHandler.wrapWithListener(
      context,
      isWebOverride: widget.isWebOverride,
      child: BlocBuilder<SettingsCubit, SettingsState>(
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
          final displaySection = _buildCalendarDisplaySection(
            context,
            s,
            cubit,
          );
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
                        l10n.settingsPageTitle,
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontSize: screen == ScreenSizeClass.desktop ? 26 : 22,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.settingsPageSubtitle,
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
      ),
    );
  }

  Widget _buildAccountSection(
    BuildContext context, {
    required AuthUser? user,
    required SettingsState settingsState,
    required SettingsCubit cubit,
  }) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final s = settingsState.settings;
    final isGuest = user?.isGuest ?? true;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final cacheCountStr = NumeralFormatter.formatInt(
      settingsState.cachedEntryCount,
      localeCode: s.localeCode,
      script: s.numeralScript,
    );

    return SettingsSectionCard(
      title: l10n.settingsAccountSection,
      subtitle: settingsState.isCloudSynced
          ? l10n.settingsAccountSynced
          : l10n.settingsAccountLocal,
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
            user?.accountSubtitle ?? l10n.profileGuestSession,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Icon(
            isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
          ),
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
                    l10n.settingsGuestBanner,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        const SavedLocationCard(keyPrefix: 'settings_location'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              key: const Key('settings_clear_cache_button'),
              onPressed: () => cubit.clearLocalCache(),
              icon: const Icon(Icons.cleaning_services_outlined, size: 17),
              label: Text(l10n.settingsClearCacheCount(cacheCountStr)),
            ),
            OutlinedButton.icon(
              key: const Key('settings_export_data_button'),
              onPressed: () => _showExportDialog(context, cubit),
              icon: const Icon(Icons.download_outlined, size: 17),
              label: Text(l10n.settingsExportData),
            ),
            OutlinedButton.icon(
              key: const Key('settings_import_data_button'),
              onPressed: () => _showImportDialog(context, cubit),
              icon: const Icon(Icons.upload_outlined, size: 17),
              label: Text(l10n.settingsImportData),
            ),
            OutlinedButton.icon(
              key: const Key('settings_sign_out_button'),
              onPressed: () => context.read<AuthCubit>().logout(),
              icon: const Icon(Icons.logout_rounded, size: 17),
              label: Text(l10n.authSignOutButton),
            ),
            FilledButton.tonalIcon(
              key: const Key('settings_manage_account_button'),
              onPressed: () => _openProfile(context),
              icon: const Icon(Icons.manage_accounts_outlined, size: 17),
              label: Text(l10n.settingsManageAccount),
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
    final l10n = AppLocalizations.of(context);
    return SettingsSectionCard(
      title: l10n.settingsDisplaySection,
      subtitle: l10n.settingsDisplaySubtitle,
      icon: Icons.calendar_view_month_rounded,
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.settingsGregorianSubtitles),
          subtitle: Text(l10n.settingsGregorianSubtitlesDesc),
          value: s.showGregorianSubtitles,
          onChanged: (v) => cubit.updateSettings(
            (x) => x.copyWith(showGregorianSubtitles: v),
          ),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.settings24Hour),
          subtitle: Text(l10n.settings24HourDesc),
          value: s.use24HourFormat,
          onChanged: (v) =>
              cubit.updateSettings((x) => x.copyWith(use24HourFormat: v)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.settingsFestivalsPurnima),
          subtitle: Text(l10n.settingsFestivalsPurnimaDesc),
          value: s.showIndianFestivalsAndPurnima,
          onChanged: (v) => cubit.updateSettings(
            (x) => x.copyWith(showIndianFestivalsAndPurnima: v),
          ),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.settingsIntercalaryCelebrate),
          subtitle: Text(l10n.settingsIntercalaryCelebrateDesc),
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
              l10n.settingsCopyShareFormat,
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
        const SizedBox(height: 16),
        TextField(
          key: const Key('settings_custom_sol_input'),
          controller: _solLabelCtrl,
          maxLength: 24,
          decoration: InputDecoration(
            labelText: l10n.settingsCustomSolInput,
            hintText: l10n.monthSol,
            counterText: '',
            prefixIcon: const Icon(Icons.wb_sunny_outlined),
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
    final l10n = AppLocalizations.of(context);
    return SettingsSectionCard(
      title: l10n.settingsSkySection,
      subtitle: l10n.settingsSkySubtitle,
      icon: Icons.nights_stay_outlined,
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.settingsAutoDaylight),
          subtitle: Text(l10n.settingsAutoDaylightDesc),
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
              l10n.settingsLocationSource,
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
            key: const Key('settings_manual_city_field'),
            controller: _manualCityCtrl,
            decoration: InputDecoration(
              labelText: l10n.settingsManualCityLabel,
              hintText: l10n.settingsManualCityHint,
              prefixIcon: const Icon(Icons.location_city_outlined),
              suffixIcon: _manualCityCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _manualCityCtrl.clear();
                        _onManualCityTyped('', cubit);
                      },
                    )
                  : null,
            ),
            onTap: () {
              final matches = _geocodingService.matchOffline(
                _manualCityCtrl.text,
              );
              setState(() {
                _citySuggestions = matches;
                _showCitySuggestions = matches.isNotEmpty;
              });
            },
            onChanged: (val) => _onManualCityTyped(val, cubit),
          ),
          if (_showCitySuggestions && _citySuggestions.isNotEmpty) ...[
            const SizedBox(height: 6),
            Material(
              key: const Key('manual_location_suggestions'),
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
                  itemCount: _citySuggestions.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final option = _citySuggestions[index];
                    return ListTile(
                      dense: true,
                      leading: Icon(
                        Icons.place_outlined,
                        size: 18,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(
                        option.displayName,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        option.coordsLabel,
                        style: AppTheme.tabular(
                          Theme.of(context).textTheme.labelSmall,
                        ),
                      ),
                      onTap: () =>
                          _selectCitySuggestion(context, option, cubit),
                    );
                  },
                ),
              ),
            ),
          ],
        ],
        const SizedBox(height: 10),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            key: const Key('settings_sync_location_button'),
            onPressed: () {
              try {
                context.read<SkyCubit>().loadLiveSky(
                  requestPermission: true,
                  forceWeatherRefresh: true,
                );
              } catch (_) {}
            },
            icon: const Icon(Icons.my_location_rounded, size: 17),
            label: Text(l10n.settingsSyncLocationButton),
          ),
        ),
        const SizedBox(height: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.settingsTemperatureUnit,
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
              l10n.settingsLunarHemisphere,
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
    final l10n = AppLocalizations.of(context);
    return SettingsSectionCard(
      title: l10n.settingsAppearanceSection,
      subtitle: l10n.settingsAppearanceSubtitle,
      icon: Icons.palette_outlined,
      children: [
        Text(l10n.settingsThemeMode, style: theme.textTheme.labelMedium),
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
        Text(l10n.settingsColorPalette, style: theme.textTheme.labelMedium),
        const SizedBox(height: 8),
        ThemePresetPicker(
          selected: s.palettePreset,
          onSelected: (preset) => cubit.setPalettePreset(preset),
        ),
        const SizedBox(height: 12),
        Text(l10n.settingsGridDensity, style: theme.textTheme.labelMedium),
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
          title: Text(l10n.settingsReducedMotion),
          subtitle: Text(l10n.settingsReducedMotionDesc),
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
    final l10n = AppLocalizations.of(context);
    return SettingsSectionCard(
      title: l10n.settingsLanguageSection,
      subtitle: l10n.settingsLanguageSubtitle,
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
                  l10n.settingsLanguage,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text(
                  s.isRtl ? l10n.settingsRtlActive : l10n.settingsLtrActive,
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
        Text(
          l10n.settingsNumeralScript,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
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
    final l10n = AppLocalizations.of(context);
    return SettingsSectionCard(
      title: l10n.settingsTrackersAiSection,
      subtitle: l10n.settingsTrackersAiSubtitle,
      icon: Icons.auto_awesome_outlined,
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.settingsCycleGrouping),
          subtitle: Text(l10n.settingsCycleGroupingDesc),
          value: s.groupCycleWeeks,
          onChanged: (v) =>
              cubit.updateSettings((x) => x.copyWith(groupCycleWeeks: v)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.settingsPreserveStreak),
          subtitle: Text(l10n.settingsPreserveStreakDesc),
          value: s.preserveStreakOnIntercalary,
          onChanged: (v) => cubit.updateSettings(
            (x) => x.copyWith(preserveStreakOnIntercalary: v),
          ),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.settingsAiMaster),
          subtitle: Text(l10n.settingsAiMasterDesc),
          value: s.enableAiFeatures,
          onChanged: (v) =>
              cubit.updateSettings((x) => x.copyWith(enableAiFeatures: v)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.settingsHybridAi),
          subtitle: Text(l10n.settingsHybridAiDesc),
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
    final l10n = AppLocalizations.of(context);
    return SettingsSectionCard(
      title: l10n.settingsNotificationsSection,
      subtitle: l10n.settingsNotificationsSubtitle,
      icon: Icons.notifications_active_outlined,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.settingsDefaultReminder,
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
          title: Text(l10n.settingsDailyDigest),
          subtitle: Text(l10n.settingsDailyDigestDesc),
          value: s.dailyCotsworthDigest,
          onChanged: (v) =>
              cubit.updateSettings((x) => x.copyWith(dailyCotsworthDigest: v)),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.settingsSpecialAlerts),
          subtitle: Text(l10n.settingsSpecialAlertsDesc),
          value: s.specialDayAlerts,
          onChanged: (v) =>
              cubit.updateSettings((x) => x.copyWith(specialDayAlerts: v)),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            key: const Key('settings_enable_notifications_button'),
            onPressed: () async {
              NotificationService? notif;
              SkyState? skyState;
              TrackerCubit? trackerCubit;
              try {
                notif = context.read<NotificationService>();
              } catch (_) {
                notif = null;
              }
              if (notif == null) return;
              try {
                skyState = context.read<SkyCubit>().state;
              } catch (_) {}
              try {
                trackerCubit = context.read<TrackerCubit>();
              } catch (_) {}
              final messenger = ScaffoldMessenger.of(context);
              final enabledMsg = l10n.settingsNotificationsEnabledSnack;
              final deniedMsg = l10n.settingsNotificationsDeniedSnack;

              final ok = await notif.requestPermission();
              if (ok) {
                await notif.syncSpecialDayTopic(s.specialDayAlerts);
                if (skyState != null && trackerCubit != null) {
                  await notif.syncScheduledAlerts(
                    trackers: trackerCubit.state.items,
                    latitude: skyState.astronomy.latitude,
                    longitude: skyState.astronomy.longitude,
                    enableMoonrise: s.specialDayAlerts,
                    leadMinutes: s.trackerDefaultLeadMinutes,
                  );
                }
              }
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    content: Text(ok ? enabledMsg : deniedMsg),
                  ),
                );
            },
            icon: const Icon(Icons.notifications_outlined, size: 17),
            label: Text(l10n.settingsNotificationsEnableBtn),
          ),
        ),
      ],
    );
  }

  Widget _buildHelpLegalSection(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final trailingIcon = Icon(
      isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
    );
    return SettingsSectionCard(
      title: l10n.settingsHelpLegalSection,
      subtitle: l10n.settingsHelpLegalSubtitle,
      icon: Icons.help_outline_rounded,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.bug_report_outlined),
          title: Text(l10n.settingsHelpReportBug),
          subtitle: const Text(LegalContent.supportEmailPrimary),
          trailing: trailingIcon,
          onTap: () => _showBugReportDialog(context),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.code_rounded),
          title: Text(l10n.settingsAboutDeveloper),
          subtitle: const Text(LegalContent.developerName),
          trailing: trailingIcon,
          onTap: () => _showAboutDeveloperDialog(context),
        ),
        const Divider(),
        ListTile(
          key: const Key('settings_intro_guide_tile'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.explore_outlined),
          title: Text(l10n.settingsIntroGuide),
          trailing: trailingIcon,
          onTap: () {
            final reduce = MotionCubit.shouldReduceMotion(
              context,
              listen: false,
            );
            Navigator.of(context).push(
              SmoothSlideFadeRoute<void>(
                reduceMotion: reduce,
                builder: (routeCtx) => IntroScreen(
                  isStandaloneGuide: true,
                  onFinished: () => Navigator.of(routeCtx).pop(),
                ),
              ),
            );
          },
        ),
        ListTile(
          key: const Key('settings_downloads_tile'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.devices_rounded),
          title: Text(l10n.settingsPlatformDownloads),
          trailing: trailingIcon,
          onTap: () => PlatformDownloadsDialog.show(context),
        ),
        ListTile(
          key: const Key('settings_terms_tile'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.gavel_rounded),
          title: Text(l10n.legalTermsTitle),
          trailing: trailingIcon,
          onTap: () =>
              LegalInfoDialog.show(context, initialTab: LegalDocumentTab.terms),
        ),
        ListTile(
          key: const Key('settings_privacy_tile'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.privacy_tip_outlined),
          title: Text(l10n.legalPrivacyTitle),
          trailing: trailingIcon,
          onTap: () => LegalInfoDialog.show(
            context,
            initialTab: LegalDocumentTab.privacy,
          ),
        ),
        ListTile(
          key: const Key('settings_license_tile'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.workspace_premium_outlined),
          title: Text(l10n.legalLicenseTitle),
          trailing: trailingIcon,
          onTap: () => LegalInfoDialog.show(
            context,
            initialTab: LegalDocumentTab.license,
          ),
        ),
      ],
    );
  }
}

class _ImportDataDialog extends StatefulWidget {
  const _ImportDataDialog({required this.cubit, required this.onImported});

  final SettingsCubit cubit;
  final VoidCallback onImported;

  @override
  State<_ImportDataDialog> createState() => _ImportDataDialogState();
}

class _ImportDataDialogState extends State<_ImportDataDialog> {
  final TextEditingController _importCtrl = TextEditingController();
  String? _errorMsg;

  @override
  void dispose() {
    _importCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.settingsImportDialogTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('settings_import_json_field'),
              controller: _importCtrl,
              maxLines: 7,
              decoration: InputDecoration(
                labelText: l10n.settingsImportJsonLabel,
                alignLabelWithHint: true,
                errorText: _errorMsg,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: () async {
                  final data = await Clipboard.getData('text/plain');
                  final txt = data?.text ?? '';
                  if (txt.isNotEmpty && mounted) {
                    _importCtrl.text = txt;
                    setState(() => _errorMsg = null);
                  }
                },
                icon: const Icon(Icons.paste_rounded, size: 17),
                label: Text(l10n.settingsImportPasteClipboard),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton.icon(
          key: const Key('settings_import_apply_button'),
          onPressed: () async {
            final ok = await widget.cubit.importSettingsAndHistoryJson(
              _importCtrl.text,
              successMessage: l10n.settingsImportSuccess,
            );
            if (!context.mounted) return;
            if (ok) {
              widget.onImported();
              Navigator.of(context).pop();
            } else {
              setState(() => _errorMsg = l10n.settingsImportInvalidError);
            }
          },
          icon: const Icon(Icons.file_upload_outlined, size: 17),
          label: Text(l10n.settingsImportApply),
        ),
      ],
    );
  }
}
