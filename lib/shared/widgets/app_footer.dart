import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../features/settings/data/legal_content.dart';
import '../../features/settings/presentation/widgets/legal_info_dialog.dart';
import '../../l10n/app_localizations.dart';
import 'platform_downloads_dialog.dart';

/// Compact cross-platform application footer featuring a crisp vector GitHub
/// link, inline legal links (`T&C • Privacy • License`), and creator credit.
class AppFooter extends StatelessWidget {
  const AppFooter({super.key, this.compact = false, this.onLaunchUrl});

  final bool compact;
  final Future<bool> Function(Uri uri)? onLaunchUrl;

  Future<void> _launchGitHub(BuildContext context) async {
    final uri = Uri.parse(LegalContent.githubProfileUrl);
    var launched = false;
    try {
      if (onLaunchUrl != null) {
        launched = await onLaunchUrl!(uri);
      } else {
        launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      launched = false;
    }

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Could not open GitHub profile (${LegalContent.githubProfileUrl}).',
            ),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 3),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final captionStyle = theme.textTheme.bodySmall?.copyWith(
      fontSize: compact ? 11 : 12,
      color: muted,
    );

    return Semantics(
      container: true,
      label: 'Application Footer',
      child: Container(
        width: double.infinity,
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: compact ? 10 : 16,
          vertical: compact ? 6 : 10,
        ),
        decoration: BoxDecoration(
          color: compact
              ? Colors.transparent
              : theme.colorScheme.surface.withAlpha(220),
          border: Border(
            top: BorderSide(
              color: theme.colorScheme.outlineVariant,
              width: 0.75,
            ),
          ),
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: compact ? 6 : 12,
          runSpacing: 4,
          children: [
            Tooltip(
              message: l10n.footerGitHubTooltip,
              child: InkWell(
                key: const Key('footer_github_button'),
                borderRadius: BorderRadius.circular(999),
                onTap: () => _launchGitHub(context),
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(6),
                  child: CustomPaint(
                    size: Size.square(compact ? 16 : 18),
                    painter: _GitHubMarkPainter(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
            Text(
              l10n.footerBuiltBy,
              style: captionStyle,
              textAlign: TextAlign.center,
            ),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _FooterLink(
                  key: const Key('footer_terms_link'),
                  label: l10n.footerTermsShort,
                  style: captionStyle,
                  onTap: () => LegalInfoDialog.show(
                    context,
                    initialTab: LegalDocumentTab.terms,
                  ),
                ),
                Text(' · ', style: captionStyle),
                _FooterLink(
                  key: const Key('footer_privacy_link'),
                  label: l10n.footerPrivacyShort,
                  style: captionStyle,
                  onTap: () => LegalInfoDialog.show(
                    context,
                    initialTab: LegalDocumentTab.privacy,
                  ),
                ),
                Text(' · ', style: captionStyle),
                _FooterLink(
                  key: const Key('footer_license_link'),
                  label: l10n.footerLicenseShort,
                  style: captionStyle,
                  onTap: () => LegalInfoDialog.show(
                    context,
                    initialTab: LegalDocumentTab.license,
                  ),
                ),
                Text(' · ', style: captionStyle),
                _FooterLink(
                  key: const Key('footer_downloads_link'),
                  label: l10n.footerDownloadsShort,
                  style: captionStyle,
                  onTap: () => PlatformDownloadsDialog.show(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({
    super.key,
    required this.label,
    required this.style,
    required this.onTap,
  });

  final String label;
  final TextStyle? style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Text(
          label,
          style: style?.copyWith(color: primary, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// Pure vector GitHub octocat silhouette painted natively with zero font asset dependency.
class _GitHubMarkPainter extends CustomPainter {
  const _GitHubMarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.scale(size.width / 24.0, size.height / 24.0);

    final path = Path()
      ..moveTo(12, 1.5)
      ..cubicTo(6.2, 1.5, 1.5, 6.2, 1.5, 12)
      ..cubicTo(1.5, 16.65, 4.5, 20.58, 8.68, 21.97)
      ..cubicTo(9.2, 22.07, 9.4, 21.75, 9.4, 21.47)
      ..cubicTo(9.4, 21.22, 9.39, 20.56, 9.39, 19.68)
      ..cubicTo(6.47, 20.31, 5.85, 18.27, 5.85, 18.27)
      ..cubicTo(5.37, 17.06, 4.68, 16.74, 4.68, 16.74)
      ..cubicTo(3.73, 16.09, 4.75, 16.1, 4.75, 16.1)
      ..cubicTo(5.81, 16.17, 6.37, 17.19, 6.37, 17.19)
      ..cubicTo(7.31, 18.8, 8.83, 18.33, 9.43, 18.06)
      ..cubicTo(9.52, 17.38, 9.8, 16.91, 10.1, 16.65)
      ..cubicTo(7.77, 16.39, 5.32, 15.49, 5.32, 11.46)
      ..cubicTo(5.32, 10.31, 5.73, 9.37, 6.4, 8.64)
      ..cubicTo(6.29, 8.37, 5.93, 7.3, 6.5, 5.85)
      ..cubicTo(6.5, 5.85, 7.39, 5.57, 9.4, 6.93)
      ..cubicTo(10.24, 6.7, 11.14, 6.58, 12.03, 6.58)
      ..cubicTo(12.92, 6.58, 13.82, 6.7, 14.66, 6.93)
      ..cubicTo(16.67, 5.57, 17.56, 5.85, 17.56, 5.85)
      ..cubicTo(18.13, 7.3, 17.77, 8.37, 17.66, 8.64)
      ..cubicTo(18.33, 9.37, 18.74, 10.31, 18.74, 11.46)
      ..cubicTo(18.74, 15.5, 16.28, 16.38, 13.94, 16.64)
      ..cubicTo(14.32, 16.97, 14.66, 17.61, 14.66, 18.6)
      ..cubicTo(14.66, 20.02, 14.65, 21.16, 14.65, 21.47)
      ..cubicTo(14.65, 21.75, 14.84, 22.08, 15.38, 21.97)
      ..cubicTo(19.53, 20.58, 22.5, 16.65, 22.5, 12)
      ..cubicTo(22.5, 6.2, 17.8, 1.5, 12, 1.5)
      ..close();

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GitHubMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}
