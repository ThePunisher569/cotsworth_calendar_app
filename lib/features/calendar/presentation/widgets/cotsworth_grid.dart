import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/calendar_engine/cotsworth_converter.dart';
import '../../../../core/calendar_engine/cotsworth_date.dart';
import '../../../../core/calendar_engine/cotsworth_extensions.dart';
import '../../../../core/calendar_engine/cotsworth_month.dart';
import '../../../../core/l10n/calendar_l10n_extensions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/motion_cubit.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/smooth_page_transitions.dart';
import '../../../settings/domain/entities/app_settings.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../bloc/calendar_bloc.dart';
import '../bloc/calendar_event.dart';
import '../bloc/calendar_state.dart';
import 'day_cell.dart';

/// 7×4 perpetual grid showing all 28 days of the focused Cotsworth month.
///
/// Memoizes the 28 paired month days by `(year, month)` and wraps the grid
/// in a [RepaintBoundary] so nearby animations never invalidate day tiles.
class CotsworthGrid extends StatefulWidget {
  const CotsworthGrid({
    super.key,
    this.onDayTapped,
    this.onFullMoonTapped,
    this.onNewMoonTapped,
  });

  final VoidCallback? onDayTapped;
  final void Function(RegularCotsworthDate date, DateTime gregorian)?
  onFullMoonTapped;
  final void Function(RegularCotsworthDate date, DateTime gregorian)?
  onNewMoonTapped;

  @override
  State<CotsworthGrid> createState() => _CotsworthGridState();
}

class _CotsworthGridState extends State<CotsworthGrid> {
  int? _cachedYear;
  CotsworthMonth? _cachedMonth;
  late List<({RegularCotsworthDate cotsworth, DateTime gregorian})> _cachedDays;
  double _dragDeltaX = 0.0;

  List<({RegularCotsworthDate cotsworth, DateTime gregorian})> _getMonthDays(
    int year,
    CotsworthMonth month,
  ) {
    if (_cachedYear != year || _cachedMonth != month) {
      _cachedYear = year;
      _cachedMonth = month;
      _cachedDays = CotsworthConverter.getMonthDays(year, month);
    }
    return _cachedDays;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = SettingsCubit.of(context);
    final reduceMotion = MotionCubit.shouldReduceMotion(context);
    final weekdays = CotsworthDateL10n.weekdayInitials(l10n);
    final isSpacious = settings.gridDensity == CalendarGridDensity.spacious;
    final spacing = isSpacious ? 6.0 : 4.0;

    return BlocBuilder<CalendarBloc, CalendarState>(
      builder: (context, state) {
        final days = _getMonthDays(state.focusedYear, state.focusedMonth);
        final todayGreg = state.today.toGregorian();

        final gridContent = Column(
          key: ValueKey('${state.focusedYear}-${state.focusedMonth.number}'),
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
              child: Row(
                children: weekdays
                    .map(
                      (d) => Expanded(
                        child: Center(
                          child: Text(
                            d,
                            style: AppTheme.tabular(
                              theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                letterSpacing: settings.localeCode.isRtl
                                    ? 0.0
                                    : 0.4,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(growable: false),
              ),
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final aspectRatio = width < 380
                    ? 0.80
                    : width < 520
                    ? 0.88
                    : width < 720
                    ? 0.98
                    : 1.08;
                return Padding(
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      childAspectRatio: aspectRatio,
                      crossAxisSpacing: spacing,
                      mainAxisSpacing: spacing,
                    ),
                    itemCount: 28,
                    itemBuilder: (context, index) {
                      final entry = days[index];
                      final isToday = entry.gregorian.isSameCalendarDate(
                        todayGreg,
                      );
                      final isSelected =
                          state.selectedDate is RegularCotsworthDate &&
                          state.selectedDate == entry.cotsworth;

                      return DayCell(
                        cotsworth: entry.cotsworth,
                        gregorian: entry.gregorian,
                        isToday: isToday,
                        isSelected: isSelected,
                        onTap: widget.onDayTapped,
                        onFullMoonTapped: widget.onFullMoonTapped == null
                            ? null
                            : () => widget.onFullMoonTapped!(
                                entry.cotsworth,
                                entry.gregorian,
                              ),
                        onNewMoonTapped: widget.onNewMoonTapped == null
                            ? null
                            : () => widget.onNewMoonTapped!(
                                entry.cotsworth,
                                entry.gregorian,
                              ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        );

        final switcherChild = RepaintBoundary(
          child: reduceMotion
              ? gridContent
              : AnimatedSwitcher(
                  duration: AppMotion.fastDuration,
                  switchInCurve: AppMotion.transitionCurve,
                  switchOutCurve: Curves.easeInCubic,
                  child: gridContent,
                ),
        );

        return GestureDetector(
          key: const Key('cotsworth_grid_swipe_area'),
          behavior: HitTestBehavior.translucent,
          onHorizontalDragStart: (_) => _dragDeltaX = 0.0,
          onHorizontalDragUpdate: (details) {
            _dragDeltaX += details.primaryDelta ?? 0.0;
          },
          onHorizontalDragEnd: (details) {
            final sensitivity = settings.swipeSensitivity.clamp(0.5, 2.0);
            final minDistance = 40.0 / sensitivity;
            final minVelocity = 220.0 / sensitivity;
            final velocity = details.primaryVelocity ?? 0.0;

            final bool triggered;
            final bool swipedRightToLeft;
            if (velocity.abs() >= minVelocity) {
              triggered = true;
              swipedRightToLeft = velocity < 0;
            } else if (_dragDeltaX.abs() >= minDistance) {
              triggered = true;
              swipedRightToLeft = _dragDeltaX < 0;
            } else {
              triggered = false;
              swipedRightToLeft = false;
            }
            _dragDeltaX = 0.0;
            if (!triggered) return;

            final isRtl = Directionality.of(context) == TextDirection.rtl;
            final goNext = isRtl ? !swipedRightToLeft : swipedRightToLeft;
            if (settings.hapticsEnabled) {
              HapticFeedback.selectionClick();
            }
            context.read<CalendarBloc>().add(
              goNext
                  ? const CalendarNextMonth()
                  : const CalendarPreviousMonth(),
            );
          },
          child: switcherChild,
        );
      },
    );
  }
}
