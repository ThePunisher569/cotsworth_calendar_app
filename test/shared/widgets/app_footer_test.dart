import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cotsworth_calendar_app/core/l10n/app_l10n_config.dart';
import 'package:cotsworth_calendar_app/features/settings/data/legal_content.dart';
import 'package:cotsworth_calendar_app/shared/widgets/app_footer.dart';

void main() {
  group('AppFooter', () {
    testWidgets(
      'launches GitHub URL on icon tap and opens LegalInfoDialog to matching tabs',
      (tester) async {
        Uri? launchedUri;

        await tester.pumpWidget(
          MaterialApp(
            supportedLocales: AppL10nConfig.supportedLocales,
            localizationsDelegates: AppL10nConfig.localizationsDelegates,
            home: Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: AppFooter(
                  onLaunchUrl: (uri) async {
                    launchedUri = uri;
                    return true;
                  },
                ),
              ),
            ),
          ),
        );

        expect(find.byKey(const Key('footer_github_button')), findsOneWidget);
        await tester.tap(find.byKey(const Key('footer_github_button')));
        await tester.pumpAndSettle();
        expect(launchedUri.toString(), equals(LegalContent.githubProfileUrl));

        // T&C link
        await tester.tap(find.byKey(const Key('footer_terms_link')));
        await tester.pumpAndSettle();
        expect(find.text('1. Acceptance of Terms'), findsOneWidget);
        await tester.tap(find.byKey(const Key('legal_dialog_close_button')));
        await tester.pumpAndSettle();

        // Privacy link
        await tester.tap(find.byKey(const Key('footer_privacy_link')));
        await tester.pumpAndSettle();
        expect(
          find.text('1. Identity & Firebase Authentication'),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const Key('legal_dialog_close_button')));
        await tester.pumpAndSettle();

        // License link
        await tester.tap(find.byKey(const Key('footer_license_link')));
        await tester.pumpAndSettle();
        expect(
          find.text('Open-Source License (Apache License 2.0 / MIT Notice)'),
          findsOneWidget,
        );
      },
    );
  });
}
