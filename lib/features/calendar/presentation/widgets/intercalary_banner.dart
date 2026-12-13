import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/calendar_engine/cotsworth_date.dart';
import '../../../../core/l10n/calendar_l10n_extensions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../bloc/calendar_bloc.dart';
import '../bloc/calendar_event.dart';
import '../bloc/calendar_state.dart';

/// Banner cards for intercalary days (Leap Day after June, Year Day after December).
class IntercalaryBanner extends StatelessWidget {
  const IntercalaryBanner({super.key, this.onBannerTapped});

  final void Function(CotsworthDate date)? onBannerTapped;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = SettingsCubit.of(context);

    return BlocBuilder<CalendarBloc, CalendarState>(
      builder: (context, state) {
        final banners = <Widget>[];

        if (state.showLeapDayBanner) {
          final leapDate = LeapDay(year: state.focusedYear);
          final gregStr = CotsworthDateL10n.formatGregorian(
            leapDate.toGregorian(),
            localeCode: settings.localeCode,
            script: settings.numeralScript,
            pattern: 'MMMM d, y',
          );
          banners.add(
            _buildBanner(
              context: context,
              title: l10n.leapDay,
              subtitle:
                  '${l10n.intercalaryNoWeekday} · ${l10n.gregorianLabel}: $gregStr',
              date: leapDate,
              isSelected:
                  state.selectedDate is LeapDay &&
                  state.selectedDate.year == state.focusedYear,
            ),
          );
        }

        if (state.showYearDayBanner) {
          final yearDate = YearDay(year: state.focusedYear);
          final gregStr = CotsworthDateL10n.formatGregorian(
            yearDate.toGregorian(),
            localeCode: settings.localeCode,
            script: settings.numeralScript,
            pattern: 'MMMM d, y',
          );
          banners.add(
            _buildBanner(
              context: context,
              title: l10n.yearDay,
              subtitle:
                  '${l10n.intercalaryNoWeekday} · ${l10n.gregorianLabel}: $gregStr',
              date: yearDate,
              isSelected:
                  state.selectedDate is YearDay &&
                  state.selectedDate.year == state.focusedYear,
            ),
          );
        }

        if (banners.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 4),
          child: Column(children: banners),
        );
      },
    );
  }

  Widget _buildBanner({
    required BuildContext context,
    required String title,
    required String subtitle,
    required CotsworthDate date,
    required bool isSelected,
  }) {
    final theme = Theme.of(context);
    final settings = SettingsCubit.of(context);
    final accent = AppTheme.intercalaryAccent(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            context.read<CalendarBloc>().add(CalendarDateSelected(date));
            onBannerTapped?.call(date);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsetsDirectional.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: settings.celebrateIntercalaryDays
                  ? LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: [
                        accent.withAlpha(isSelected ? 48 : 26),
                        AppTheme.solAccent(context)
                            .withAlpha(isSelected ? 34 : 18),
                      ],
                    )
                  : null,
              color: settings.celebrateIntercalaryDays
                  ? null
                  : isSelected
                  ? accent.withAlpha(32)
                  : theme.colorScheme.surfaceContainer,
              border: Border.all(
                color: isSelected
                    ? accent
                    : settings.celebrateIntercalaryDays
                    ? accent.withAlpha(110)
                    : theme.colorScheme.outlineVariant,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsetsDirectional.all(8),
                  decoration: BoxDecoration(
                    color: accent.withAlpha(26),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    date is LeapDay
                        ? Icons.add_circle_outline_rounded
                        : Icons.celebration_outlined,
                    color: accent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11.5,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isRtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
