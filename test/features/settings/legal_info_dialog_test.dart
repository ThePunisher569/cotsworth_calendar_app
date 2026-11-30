import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cotsworth_calendar_app/core/l10n/app_l10n_config.dart';
import 'package:cotsworth_calendar_app/features/settings/presentation/widgets/legal_info_dialog.dart';

void main() {
  group('LegalInfoDialog', () {
    testWidgets(
      'renders all 3 tabs, rounded scrollbar corners, scrolling, and Open-Source Packages license page',
      (tester) async {
        tester.view.physicalSize = const Size(800, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            supportedLocales: AppL10nConfig.supportedLocales,
            localizationsDelegates: AppL10nConfig.localizationsDelegates,
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => LegalInfoDialog.show(context),
                  child: const Text('Open Legal'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Legal'));
        await tester.pumpAndSettle();

        // Tab 1: Terms & Conditions
        expect(find.text('Terms & Conditions'), findsAtLeastNWidgets(1));
        expect(find.text('1. Acceptance of Terms'), findsOneWidget);

        // Verify RawScrollbar with rounded corners
        final scrollbar = tester.widget<RawScrollbar>(
          find.byType(RawScrollbar),
        );
        expect(scrollbar.radius, equals(const Radius.circular(12)));
        expect(scrollbar.thumbVisibility, isTrue);
        expect(scrollbar.interactive, isTrue);

        // Scroll scrollable body
        await tester.drag(
          find.byKey(const Key('legal_dialog_scroll_view')),
          const Offset(0, -180),
        );
        await tester.pumpAndSettle();

        // Tab 2: Privacy Policy
        await tester.tap(find.text('Privacy Policy'));
        await tester.pumpAndSettle();
        expect(
          find.text('1. Identity & Firebase Authentication'),
          findsOneWidget,
        );

        // Tab 3: License Info + View Open-Source Packages trigger
        await tester.tap(find.text('License Info'));
        await tester.pumpAndSettle();
        expect(
          find.text('Open-Source License (Apache License 2.0 / MIT Notice)'),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('view_oss_licenses_button')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('view_oss_licenses_button')));
        await tester.pumpAndSettle();
        expect(find.byType(LicensePage), findsOneWidget);
      },
    );
  });
}
