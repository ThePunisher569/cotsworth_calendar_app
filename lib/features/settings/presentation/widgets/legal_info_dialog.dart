import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/cotsworth_logo.dart';
import '../../data/legal_content.dart';

/// Document tabs displayed inside [LegalInfoDialog].
enum LegalDocumentTab {
  terms('Terms & Conditions', 'Terms', Icons.gavel_rounded),
  privacy('Privacy Policy', 'Privacy', Icons.privacy_tip_outlined),
  license('License Info', 'License', Icons.workspace_premium_outlined);

  const LegalDocumentTab(this.title, this.shortLabel, this.icon);
  final String title;
  final String shortLabel;
  final IconData icon;
}

/// Reusable scrollable modal dialog presenting Terms & Conditions, Privacy
/// Policy, and Apache-2.0 Open-Source License information with a rounded
/// draggable scrollbar.
class LegalInfoDialog extends StatefulWidget {
  const LegalInfoDialog({super.key, this.initialTab = LegalDocumentTab.terms});

  final LegalDocumentTab initialTab;

  static Future<void> show(
    BuildContext context, {
    LegalDocumentTab initialTab = LegalDocumentTab.terms,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss Legal Information',
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, _, _) => LegalInfoDialog(initialTab: initialTab),
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<LegalInfoDialog> createState() => _LegalInfoDialogState();
}

class _LegalInfoDialogState extends State<LegalInfoDialog> {
  late LegalDocumentTab _activeTab;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _selectTab(LegalDocumentTab tab) {
    if (_activeTab == tab) return;
    setState(() => _activeTab = tab);
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  List<({String heading, String body})> _sections(AppLocalizations l10n) =>
      switch (_activeTab) {
        LegalDocumentTab.terms => [
          (heading: l10n.legalTermsS1Heading, body: l10n.legalTermsS1Body),
          (heading: l10n.legalTermsS2Heading, body: l10n.legalTermsS2Body),
          (heading: l10n.legalTermsS3Heading, body: l10n.legalTermsS3Body),
          (heading: l10n.legalTermsS4Heading, body: l10n.legalTermsS4Body),
        ],
        LegalDocumentTab.privacy => [
          (heading: l10n.legalPrivacyS1Heading, body: l10n.legalPrivacyS1Body),
          (
            heading: l10n.legalPrivacyS2Heading,
            body: l10n.legalPrivacyS2Body('{uid}'),
          ),
          (heading: l10n.legalPrivacyS3Heading, body: l10n.legalPrivacyS3Body),
        ],
        LegalDocumentTab.license => [
          (heading: l10n.legalLicenseS1Heading, body: l10n.legalLicenseS1Body),
          (heading: l10n.legalLicenseS2Heading, body: l10n.legalLicenseS2Body),
        ],
      };

  String _tabTitle(LegalDocumentTab tab, AppLocalizations l10n) =>
      switch (tab) {
        LegalDocumentTab.terms => l10n.legalTermsTitle,
        LegalDocumentTab.privacy => l10n.legalPrivacyTitle,
        LegalDocumentTab.license => l10n.legalLicenseTitle,
      };

  String _tabShortLabel(LegalDocumentTab tab, AppLocalizations l10n) =>
      switch (tab) {
        LegalDocumentTab.terms => l10n.legalTermsShort,
        LegalDocumentTab.privacy => l10n.legalPrivacyShort,
        LegalDocumentTab.license => l10n.legalLicenseShort,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final isCompact = viewportWidth < 430;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: isCompact ? 12 : 24,
        vertical: 20,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 620,
          maxHeight: viewportHeight * 0.78,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Fixed Dialog Header
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsetsDirectional.all(8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withAlpha(28),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _activeTab.icon,
                          size: 20,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _tabTitle(_activeTab, l10n),
                              style: theme.textTheme.titleLarge,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.legalLastUpdated(LegalContent.lastUpdated),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        key: const Key('legal_dialog_top_close'),
                        tooltip: l10n.actionClose,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<LegalDocumentTab>(
                    showSelectedIcon: false,
                    segments: LegalDocumentTab.values
                        .map(
                          (tab) => ButtonSegment<LegalDocumentTab>(
                            value: tab,
                            label: Text(
                              isCompact
                                  ? _tabShortLabel(tab, l10n)
                                  : _tabTitle(tab, l10n),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    selected: {_activeTab},
                    onSelectionChanged: (set) => _selectTab(set.first),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Scrollable Legal Content with Rounded Draggable Scrollbar
            Flexible(
              child: RawScrollbar(
                controller: _scrollController,
                thumbVisibility: true,
                interactive: true,
                thickness: 6.0,
                radius: const Radius.circular(12),
                crossAxisMargin: 4,
                mainAxisMargin: 8,
                thumbColor: theme.colorScheme.primary.withValues(alpha: 0.55),
                child: SingleChildScrollView(
                  key: const Key('legal_dialog_scroll_view'),
                  controller: _scrollController,
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 22, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _sections(l10n)
                        .map(
                          (sec) => Padding(
                            padding: const EdgeInsetsDirectional.only(
                              bottom: 16,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sec.heading,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  sec.body,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    height: 1.5,
                                    color: theme.colorScheme.onSurface
                                        .withAlpha(225),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ),
            const Divider(height: 1),
            // Fixed Bottom Action Bar
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 14),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (_activeTab == LegalDocumentTab.license)
                    TextButton.icon(
                      key: const Key('view_oss_licenses_button'),
                      onPressed: () {
                        showLicensePage(
                          context: context,
                          applicationName: l10n.appTitle,
                          applicationVersion: '1.0.0',
                          applicationIcon: const Padding(
                            padding: EdgeInsetsDirectional.all(8),
                            child: CotsworthLogo(size: 40, animate: false),
                          ),
                          applicationLegalese:
                              'Apache License 2.0 · © 2026 ${LegalContent.developerName}',
                        );
                      },
                      icon: const Icon(Icons.article_outlined, size: 17),
                      label: Text(l10n.legalOpenSourcePackages),
                    )
                  else
                    const SizedBox.shrink(),
                  FilledButton(
                    key: const Key('legal_dialog_close_button'),
                    style: FilledButton.styleFrom(
                      shape: const StadiumBorder(),
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 22,
                        vertical: 10,
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.actionClose),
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
