import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/motion_cubit.dart';
import '../../core/utils/responsive_layout.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/cotsworth_logo.dart';
import '../settings/presentation/cubit/settings_cubit.dart';

/// Interactive multi-section Introduction & Guide screen presenting general
/// information about the 13-Month Cotsworth Calendar, practical use cases,
/// target audience, and core benefits.
///
/// Shown automatically once after the first launch splash screen (tracked by
/// `LocalStorageService.hasSeenIntro`), and always accessible on demand from
/// Settings -> Help, About & Legal.
class IntroScreen extends StatefulWidget {
  const IntroScreen({
    super.key,
    required this.onFinished,
    this.isStandaloneGuide = false,
  });

  final VoidCallback onFinished;
  final bool isStandaloneGuide;

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  static const int _pageCount = 4;
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index, {required bool reduceMotion}) {
    final target = index.clamp(0, _pageCount - 1);
    if (reduceMotion) {
      _pageController.jumpToPage(target);
      setState(() => _currentPage = target);
    } else {
      _pageController.animateToPage(
        target,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = SettingsCubit.of(context);
    final reduceMotion = MotionCubit.shouldReduceMotion(context);
    final screen = ResponsiveLayout.of(context);
    final isWide = screen != ScreenSizeClass.mobile;
    final isLast = _currentPage == _pageCount - 1;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final tabLabels = [
      (icon: Icons.info_outline_rounded, label: l10n.introOverviewTab),
      (icon: Icons.work_outline_rounded, label: l10n.introUseCasesTab),
      (icon: Icons.groups_outlined, label: l10n.introAudienceTab),
      (icon: Icons.auto_awesome_outlined, label: l10n.introBenefitsTab),
    ];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.isStandaloneGuide,
        titleSpacing: widget.isStandaloneGuide ? 0 : 16,
        title: const CotsworthLogo(
          size: 30,
          showWordmark: true,
          animate: false,
        ),
        actions: [
          TextButton(
            key: const Key('intro_skip_button'),
            onPressed: widget.onFinished,
            child: Text(
              widget.isStandaloneGuide ? l10n.actionClose : l10n.introSkip,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: isWide ? 28 : 16,
                vertical: 12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Brand Logo + Header Promo + Section Selector Pills
                  Center(
                    child: _IntroBrandLogo(
                      key: const Key('intro_brand_logo'),
                      size: isWide ? 68 : 56,
                    ),
                  ),
                  SizedBox(height: isWide ? 12 : 8),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.introTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.introSubtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(tabLabels.length, (i) {
                        final selected = i == _currentPage;
                        final tab = tabLabels[i];
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: ChoiceChip(
                            key: Key('intro_tab_$i'),
                            avatar: Icon(
                              tab.icon,
                              size: 16,
                              color: selected
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            label: Text(tab.label),
                            selected: selected,
                            onSelected: (_) =>
                                _goToPage(i, reduceMotion: reduceMotion),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Main Interactive Content Pages
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: (index) =>
                          setState(() => _currentPage = index),
                      children: [
                        _OverviewSection(
                          l10n: l10n,
                          isWide: isWide,
                          isRtl: settings.localeCode.isRtl,
                        ),
                        _CardGridSection(
                          heading: l10n.introUseCasesHeading,
                          accent: theme.colorScheme.primary,
                          isWide: isWide,
                          cards: [
                            (
                              icon: Icons.view_week_rounded,
                              title: l10n.introUseCase1Title,
                              description: l10n.introUseCase1Desc,
                            ),
                            (
                              icon: Icons.nightlight_round,
                              title: l10n.introUseCase2Title,
                              description: l10n.introUseCase2Desc,
                            ),
                            (
                              icon: Icons.account_balance_wallet_outlined,
                              title: l10n.introUseCase3Title,
                              description: l10n.introUseCase3Desc,
                            ),
                            (
                              icon: Icons.swap_horiz_rounded,
                              title: l10n.introUseCase4Title,
                              description: l10n.introUseCase4Desc,
                            ),
                          ],
                        ),
                        _CardGridSection(
                          heading: l10n.introAudienceHeading,
                          accent: AppTheme.solAccent(context),
                          isWide: isWide,
                          cards: [
                            (
                              icon: Icons.rocket_launch_outlined,
                              title: l10n.introAudience1Title,
                              description: l10n.introAudience1Desc,
                            ),
                            (
                              icon: Icons.self_improvement_rounded,
                              title: l10n.introAudience2Title,
                              description: l10n.introAudience2Desc,
                            ),
                            (
                              icon: Icons.analytics_outlined,
                              title: l10n.introAudience3Title,
                              description: l10n.introAudience3Desc,
                            ),
                            (
                              icon: Icons.translate_rounded,
                              title: l10n.introAudience4Title,
                              description: l10n.introAudience4Desc,
                            ),
                          ],
                        ),
                        _CardGridSection(
                          heading: l10n.introBenefitsHeading,
                          accent: AppTheme.intercalaryAccent(context),
                          isWide: isWide,
                          cards: [
                            (
                              icon: Icons.verified_outlined,
                              title: l10n.introBenefit1Title,
                              description: l10n.introBenefit1Desc,
                            ),
                            (
                              icon: Icons.wb_sunny_outlined,
                              title: l10n.introBenefit2Title,
                              description: l10n.introBenefit2Desc,
                            ),
                            (
                              icon: Icons.cloud_done_outlined,
                              title: l10n.introBenefit3Title,
                              description: l10n.introBenefit3Desc,
                            ),
                            (
                              icon: Icons.speed_rounded,
                              title: l10n.introBenefit4Title,
                              description: l10n.introBenefit4Desc,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Footer Progress Indicators & Navigation Controls
                  Row(
                    children: [
                      if (_currentPage > 0)
                        OutlinedButton.icon(
                          key: const Key('intro_back_button'),
                          onPressed: () => _goToPage(
                            _currentPage - 1,
                            reduceMotion: reduceMotion,
                          ),
                          icon: Icon(
                            isRtl
                                ? Icons.arrow_forward_rounded
                                : Icons.arrow_back_rounded,
                            size: 18,
                          ),
                          label: Text(l10n.introBack),
                        )
                      else
                        const SizedBox(width: 96),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(_pageCount, (i) {
                            final active = i == _currentPage;
                            return AnimatedContainer(
                              duration: reduceMotion
                                  ? Duration.zero
                                  : const Duration(milliseconds: 220),
                              margin: const EdgeInsetsDirectional.symmetric(
                                horizontal: 4,
                              ),
                              height: 8,
                              width: active ? 24 : 8,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                color: active
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.outlineVariant,
                              ),
                            );
                          }),
                        ),
                      ),
                      FilledButton.icon(
                        key: Key(
                          isLast
                              ? 'intro_get_started_button'
                              : 'intro_next_button',
                        ),
                        onPressed: isLast
                            ? widget.onFinished
                            : () => _goToPage(
                                _currentPage + 1,
                                reduceMotion: reduceMotion,
                              ),
                        icon: Icon(
                          isLast
                              ? Icons.check_circle_outline_rounded
                              : isRtl
                              ? Icons.arrow_back_rounded
                              : Icons.arrow_forward_rounded,
                          size: 18,
                        ),
                        label: Text(
                          isLast
                              ? (widget.isStandaloneGuide
                                    ? l10n.actionClose
                                    : l10n.introGetStarted)
                              : l10n.introNext,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OverviewSection extends StatelessWidget {
  const _OverviewSection({
    required this.l10n,
    required this.isWide,
    required this.isRtl,
  });

  final AppLocalizations l10n;
  final bool isWide;
  final bool isRtl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      child: Card(
        child: Padding(
          padding: EdgeInsetsDirectional.all(isWide ? 28 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const CotsworthLogo(size: 56, animate: true),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.introOverviewHeading,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.appSubtitleShort,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                l10n.introOverviewBody,
                style: theme.textTheme.bodyLarge?.copyWith(
                  height: isRtl ? 1.55 : 1.45,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _StatPill(
                    icon: Icons.calendar_view_month_rounded,
                    label: l10n.introOverviewStat1,
                    color: theme.colorScheme.primary,
                  ),
                  _StatPill(
                    icon: Icons.grid_4x4_rounded,
                    label: l10n.introOverviewStat2,
                    color: AppTheme.solAccent(context),
                  ),
                  _StatPill(
                    icon: Icons.event_available_rounded,
                    label: l10n.introOverviewStat3,
                    color: AppTheme.intercalaryAccent(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: color.withAlpha(22),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

typedef _IntroItem = ({IconData icon, String title, String description});

class _CardGridSection extends StatelessWidget {
  const _CardGridSection({
    required this.heading,
    required this.accent,
    required this.isWide,
    required this.cards,
  });

  final String heading;
  final Color accent;
  final bool isWide;
  final List<_IntroItem> cards;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 12),
            child: Text(
              heading,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = isWide && constraints.maxWidth >= 560 ? 2 : 1;
              if (columns == 1) {
                return Column(
                  children: cards
                      .map((item) => _buildCard(theme, item))
                      .toList(),
                );
              }
              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildCard(theme, cards[0])),
                      const SizedBox(width: 12),
                      Expanded(child: _buildCard(theme, cards[1])),
                    ],
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildCard(theme, cards[2])),
                      const SizedBox(width: 12),
                      Expanded(child: _buildCard(theme, cards[3])),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCard(ThemeData theme, _IntroItem item) {
    return Card(
      margin: const EdgeInsetsDirectional.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsetsDirectional.all(10),
              decoration: BoxDecoration(
                color: accent.withAlpha(24),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(item.icon, size: 22, color: accent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Framed brand emblem derived from `assets/images/logo.png` shown across
/// every step of the Introduction & Get Started walkthrough.
class _IntroBrandLogo extends StatelessWidget {
  const _IntroBrandLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(size * 0.24);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withAlpha(48),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Image.asset(
          'assets/images/logo_badge.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              CotsworthLogo(size: size, animate: false),
        ),
      ),
    );
  }
}
