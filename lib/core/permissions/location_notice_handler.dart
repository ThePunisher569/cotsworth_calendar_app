import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/calendar/presentation/bloc/sky_cubit.dart';
import '../../features/settings/domain/entities/app_settings.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';
import '../../l10n/app_localizations.dart';

/// Translates [SkyLocationNotice] state emissions into user-facing Toast/SnackBar
/// feedback and browser permission instructions without duplicating UI logic
/// across SkyHeroCard, SettingsPage, and ProfileScreen.
abstract final class LocationNoticeHandler {
  /// Wraps [child] with a [BlocListener] reacting to [SkyCubit] location
  /// permission notices when a [SkyCubit] is provided in [context].
  static Widget wrapWithListener(
    BuildContext context, {
    required Widget child,
    bool? isWebOverride,
  }) {
    try {
      context.read<SkyCubit>();
    } catch (_) {
      return child;
    }
    return BlocListener<SkyCubit, SkyState>(
      listenWhen: (prev, curr) =>
          prev.locationNoticeId != curr.locationNoticeId &&
          curr.locationNotice != null,
      listener: (ctx, state) =>
          handle(ctx, state, isWebOverride: isWebOverride),
      child: child,
    );
  }

  static Future<void> handle(
    BuildContext context,
    SkyState sky, {
    bool? isWebOverride,
  }) async {
    final notice = sky.locationNotice;
    if (notice == null) return;

    final l10n = AppLocalizations.of(context);
    final isWeb = isWebOverride ?? kIsWeb;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final skyCubit = context.read<SkyCubit>();
    SettingsCubit? settingsCubit;
    try {
      settingsCubit = context.read<SettingsCubit>();
    } catch (_) {
      settingsCubit = null;
    }

    switch (notice) {
      case SkyLocationNotice.manualRequiresPreciseLocation:
        final selLoc = sky.displayLocationLabel.isNotEmpty
            ? sky.displayLocationLabel
            : sky.manualCityLabel;
        messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              key: const Key('location_manual_toast'),
              behavior: SnackBarBehavior.floating,
              content: Text(l10n.locationManualToast(selLoc)),
              action: SnackBarAction(
                key: const Key('location_manual_use_gps_action'),
                label: l10n.locationUseGpsAction,
                onPressed: () {
                  _switchToGpsAndSync(
                    skyCubit: skyCubit,
                    settingsCubit: settingsCubit,
                  );
                },
              ),
            ),
          );
      case SkyLocationNotice.denied:
        messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              key: const Key('location_denied_toast'),
              behavior: SnackBarBehavior.floating,
              content: Text(l10n.locationDeniedToast),
              action: SnackBarAction(
                key: const Key('location_retry_action'),
                label: l10n.locationRetryAction,
                onPressed: () {
                  skyCubit.loadLiveSky(
                    requestPermission: true,
                    forceWeatherRefresh: true,
                  );
                },
              ),
            ),
          );
      case SkyLocationNotice.deniedForever:
        if (isWeb) {
          await _showWebPermissionDialog(context, l10n);
          return;
        }
        messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              key: const Key('location_denied_forever_toast'),
              behavior: SnackBarBehavior.floating,
              content: Text(l10n.locationDeniedForeverToast),
              action: SnackBarAction(
                key: const Key('location_open_settings_action'),
                label: l10n.locationOpenSettingsAction,
                onPressed: () {
                  skyCubit.openLocationSettings();
                },
              ),
            ),
          );
      case SkyLocationNotice.serviceDisabled:
        if (isWeb) {
          await _showWebPermissionDialog(context, l10n);
          return;
        }
        messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              key: const Key('location_service_disabled_toast'),
              behavior: SnackBarBehavior.floating,
              content: Text(l10n.locationServiceDisabledToast),
              action: SnackBarAction(
                key: const Key('location_enable_gps_action'),
                label: l10n.locationEnableGpsAction,
                onPressed: () {
                  skyCubit.openSystemLocationServices();
                },
              ),
            ),
          );
      case SkyLocationNotice.cleared:
        messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              key: const Key('location_cleared_toast'),
              behavior: SnackBarBehavior.floating,
              content: Text(l10n.locationClearedToast),
            ),
          );
      case SkyLocationNotice.resolved:
        break;
    }
  }

  static Future<void> _switchToGpsAndSync({
    required SkyCubit skyCubit,
    required SettingsCubit? settingsCubit,
  }) async {
    if (settingsCubit != null && !settingsCubit.isClosed) {
      await settingsCubit.updateSettings(
        (s) => s.copyWith(locationMode: SkyLocationMode.gps),
      );
    } else if (!skyCubit.isClosed) {
      skyCubit.setLocationConfig(isManual: false, manualCity: '');
    }
    if (!skyCubit.isClosed) {
      await skyCubit.loadLiveSky(
        requestPermission: true,
        forceWeatherRefresh: true,
      );
    }
  }

  static Future<void> _showWebPermissionDialog(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const Key('web_location_permission_dialog'),
        icon: const Icon(Icons.location_searching_rounded, size: 30),
        title: Text(l10n.locationWebPermissionTitle),
        content: Text(l10n.locationWebPermissionBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.actionClose),
          ),
        ],
      ),
    );
  }
}
