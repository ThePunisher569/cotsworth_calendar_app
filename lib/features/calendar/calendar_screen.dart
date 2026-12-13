import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/calendar_engine/cotsworth_date.dart';
import '../../core/l10n/calendar_l10n_extensions.dart';
import '../../core/utils/responsive_layout.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/adaptive_scaffold.dart';
import '../../shared/widgets/cotsworth_logo.dart';
import '../../shared/widgets/smooth_page_transitions.dart';
import '../settings/presentation/cubit/settings_cubit.dart';
import 'presentation/bloc/calendar_bloc.dart';
import 'presentation/bloc/calendar_event.dart';
import 'presentation/bloc/calendar_state.dart';
import 'presentation/widgets/cotsworth_grid.dart';
import 'presentation/widgets/day_detail_sheet.dart';
import 'presentation/widgets/intercalary_banner.dart';
import 'presentation/widgets/month_header.dart';
import 'presentation/widgets/sky_hero_card.dart';
import 'presentation/widgets/special_day_sheet.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key, this.enableAutoSkyFetch = true});

  final bool enableAutoSkyFetch;

  void _openDetailsBottomSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => BlocProvider.value(
        value: context.read<CalendarBloc>(),
        child: SafeArea(
          child: SingleChildScrollView(
            child: DayDetailSheet(
              onAfterNavigate: () => Navigator.of(sheetContext).pop(),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final screen = ResponsiveLayout.of(context);
    final isDesktop = screen == ScreenSizeClass.desktop;
    final horizontalInset = switch (screen) {
      ScreenSizeClass.mobile => 12.0,
      ScreenSizeClass.tablet => 20.0,
      ScreenSizeClass.desktop => 16.0,
    };

    final List<Widget> scrollableSections = [
      // Home H1 Heading (+ Animated Lunar Logo on Desktop only; Mobile/Tablet use SliverAppBar)
      StaggeredEntrance(
        index: 0,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            horizontalInset + 4,
            14,
            horizontalInset + 4,
            8,
          ),
          child: Row(
            children: [
              if (isDesktop) ...[
                const CotsworthLogo(size: 44, animate: true),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.homeHeading,
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontSize: isDesktop ? 26 : 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.homeSubheading,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      // Live Location Moon / Daylight Weather Sky Hero
      StaggeredEntrance(
        index: 1,
        child: SkyHeroCard(autoFetchOnMount: enableAutoSkyFetch),
      ),
      // Floating iOS-style calendar widget card isolated in RepaintBoundary
      StaggeredEntrance(
        index: 2,
        child: RepaintBoundary(
          child: Card(
            margin: EdgeInsetsDirectional.symmetric(
              horizontal: horizontalInset,
              vertical: 4,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(4, 10, 4, 14),
              child: Column(
                children: [
                  const MonthHeader(),
                  const SizedBox(height: 4),
                  CotsworthGrid(
                    onDayTapped: isDesktop
                        ? null
                        : () => _openDetailsBottomSheet(context),
                    onFullMoonTapped: (date, _) => SpecialDaySheet.show(
                      context,
                      date: date,
                      isFullMoon: true,
                    ),
                    onNewMoonTapped: (date, _) => SpecialDaySheet.show(
                      context,
                      date: date,
                      isFullMoon: false,
                      isNewMoon: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      StaggeredEntrance(
        index: 3,
        child: IntercalaryBanner(
          onBannerTapped: (date) =>
              SpecialDaySheet.show(context, date: date, isFullMoon: false),
        ),
      ),
    ];

    KeyEventResult handleKeyEvent(FocusNode node, KeyEvent event) {
      if (event is! KeyDownEvent) return KeyEventResult.ignored;
      final bloc = context.read<CalendarBloc>();
      if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
        bloc.add(const CalendarPreviousMonth());
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
        bloc.add(const CalendarNextMonth());
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.keyT) {
        bloc.add(const CalendarJumpToToday());
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    if (isDesktop) {
      final showSideInspector = SettingsCubit.of(context)
          .enableSideInspectorPanel;
      return Focus(
        autofocus: true,
        onKeyEvent: handleKeyEvent,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.only(bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: scrollableSections,
                ),
              ),
            ),
            if (showSideInspector) ...[
              const VerticalDivider(width: 1),
              const Expanded(
                flex: 2,
                child: SingleChildScrollView(
                  child: RepaintBoundary(child: DayDetailSheet()),
                ),
              ),
            ],
          ],
        ),
      );
    }

    // Mobile & Tablet: Animated logo in pinned SliverAppBar + scrollable content + summary bar
    return Focus(
      autofocus: true,
      onKeyEvent: handleKeyEvent,
      child: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  key: const Key('home_sliver_appbar'),
                  pinned: true,
                  automaticallyImplyLeading: false,
                  titleSpacing: 16,
                  title: CotsworthLogo(
                    size: screen == ScreenSizeClass.mobile ? 30 : 32,
                    showWordmark: true,
                    animate: true,
                  ),
                  actions: AdaptiveScaffold.buildAppBarActions(
                    context,
                    screen: screen,
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsetsDirectional.only(bottom: 24),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: scrollableSections,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _MobileSummaryBar(onTap: () => _openDetailsBottomSheet(context)),
        ],
      ),
    );
  }
}

class _MobileSummaryBar extends StatelessWidget {
  const _MobileSummaryBar({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = SettingsCubit.of(context);
    return BlocSelector<CalendarBloc, CalendarState, CotsworthDate>(
      selector: (state) => state.selectedDate,
      builder: (context, date) {
        final gregStr = CotsworthDateL10n.formatGregorian(
          date.toGregorian(),
          localeCode: settings.localeCode,
          script: settings.numeralScript,
          pattern: 'EEE, MMM d, y',
        );
        final cotsStr = date.localizedShortWithWeekday(
          l10n,
          customSolName: settings.customSolLabel,
          localeCode: settings.localeCode,
          script: settings.numeralScript,
        );
        final cotsFullStr = date.localizedWithWeekday(
          l10n,
          customSolName: settings.customSolLabel,
          localeCode: settings.localeCode,
          script: settings.numeralScript,
        );
        final cyclePhase = date.localizedCycleLabel(l10n);

        return RepaintBoundary(
          child: Semantics(
            label: '$cotsFullStr · $gregStr',
            button: true,
            child: Material(
              color: theme.colorScheme.surfaceContainer,
              child: InkWell(
                onTap: onTap,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: theme.colorScheme.outlineVariant,
                        width: 0.75,
                      ),
                    ),
                  ),
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsetsDirectional.all(6),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withAlpha(28),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.event_note_rounded,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$cotsStr · $gregStr',
                              key: const Key('mobile_summary_date_row'),
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              cyclePhase,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.2,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.expand_less_rounded,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
