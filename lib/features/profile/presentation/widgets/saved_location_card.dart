import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/numeral_formatter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../calendar/presentation/bloc/sky_cubit.dart';
import '../../../settings/domain/entities/app_settings.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../domain/user_location.dart';

/// Displays the user's persisted `users/{uid}/profile/location` record alongside
/// quick Sync GPS and Clear Location actions inside Profile and Settings.
class SavedLocationCard extends StatelessWidget {
  const SavedLocationCard({super.key, this.keyPrefix = 'profile_location'});

  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    SkyState? sky;
    try {
      sky = context.watch<SkyCubit>().state;
    } catch (_) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = SettingsCubit.of(context);
    final profile = sky.profileLocation;
    final hasLocation = profile != null || sky.usingLiveLocation;
    final isManual =
        profile?.source == LocationSource.manual || sky.isManualMode;

    final label = profile != null && profile.label.trim().isNotEmpty
        ? profile.label.trim()
        : (hasLocation ? sky.displayLocationLabel : l10n.locationNotSavedHint);

    final lat = profile?.latitude ?? sky.astronomy.latitude;
    final lon = profile?.longitude ?? sky.astronomy.longitude;
    final coordsText = NumeralFormatter.format(
      '${lat.toStringAsFixed(2)}°, ${lon.toStringAsFixed(2)}°',
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );

    return Container(
      key: Key('${keyPrefix}_card'),
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withAlpha(110),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                isManual
                    ? Icons.location_city_rounded
                    : Icons.my_location_rounded,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.locationSavedCardTitle,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (hasLocation)
                Container(
                  key: Key('${keyPrefix}_source_badge'),
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isManual
                        ? theme.colorScheme.tertiaryContainer
                        : theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    isManual
                        ? l10n.locationSourceManualBadge
                        : l10n.locationSourceGpsBadge,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isManual
                          ? theme.colorScheme.onTertiaryContainer
                          : theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            key: Key('${keyPrefix}_label'),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: hasLocation ? FontWeight.w600 : FontWeight.w400,
              color: hasLocation
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (hasLocation) ...[
            const SizedBox(height: 2),
            Text(
              coordsText,
              key: Key('${keyPrefix}_coords'),
              style: AppTheme.tabular(
                theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                key: Key('${keyPrefix}_sync_gps_button'),
                onPressed: sky.isRefreshing ? null : () => _syncGps(context),
                icon: const Icon(Icons.gps_fixed_rounded, size: 16),
                label: Text(l10n.locationSyncGpsButton),
              ),
              if (hasLocation)
                OutlinedButton.icon(
                  key: Key('${keyPrefix}_clear_location_button'),
                  onPressed: sky.isRefreshing
                      ? null
                      : () => context.read<SkyCubit>().clearSavedLocation(),
                  icon: const Icon(Icons.location_off_outlined, size: 16),
                  label: Text(l10n.locationClearButton),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _syncGps(BuildContext context) async {
    final skyCubit = context.read<SkyCubit>();
    try {
      await context.read<SettingsCubit>().updateSettings(
        (s) => s.copyWith(locationMode: SkyLocationMode.gps),
      );
    } catch (_) {
      skyCubit.setLocationConfig(isManual: false, manualCity: '');
    }
    await skyCubit.loadLiveSky(
      requestPermission: true,
      forceWeatherRefresh: true,
    );
  }
}
