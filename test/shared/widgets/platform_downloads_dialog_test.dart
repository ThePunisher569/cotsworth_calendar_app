import 'dart:convert';
import 'dart:io';

import 'package:cotsworth_calendar_app/core/l10n/app_l10n_config.dart';
import 'package:cotsworth_calendar_app/core/utils/app_constants.dart';
import 'package:cotsworth_calendar_app/shared/widgets/app_footer.dart';
import 'package:cotsworth_calendar_app/shared/widgets/platform_downloads_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Firebase Hosting Migration & PlatformDownloadsDialog', () {
    test('AppConstants points to Firebase Hosting root and manifest', () {
      expect(AppConstants.webAppUrl, 'https://cotsworth-calendar-app.web.app');
      expect(
        AppConstants.firebaseMirrorUrl,
        'https://cotsworth-calendar-app.firebaseapp.com',
      );
      expect(
        AppConstants.introWebUrl,
        'https://thepunisher569.github.io/cotsworth_calendar_app/',
      );
      expect(AppConstants.firebaseProjectId, 'cotsworth-calendar-app');
      expect(
        AppConstants.releaseManifestUrl,
        'https://cotsworth-calendar-app.web.app/releases/manifest.json',
      );
    });

    test(
      'firebase.json, .firebaserc, gh_pages intro, and manifest are valid',
      () {
        expect(File('web/intro.html').existsSync(), isFalse);
        expect(File('docs/gh_pages/index.html').existsSync(), isTrue);
        expect(
          File('docs/gh_pages/releases/manifest.json').existsSync(),
          isTrue,
        );
        final firebaserc = jsonDecode(
          File('.firebaserc').readAsStringSync(),
        ) as Map<String, dynamic>;
        expect(
          (firebaserc['projects'] as Map<String, dynamic>)['default'],
          'cotsworth-calendar-app',
        );

        final firebaseJson = jsonDecode(
          File('firebase.json').readAsStringSync(),
        ) as Map<String, dynamic>;
        final hosting = firebaseJson['hosting'] as Map<String, dynamic>;
        expect(hosting['public'], 'build/web');
        expect(hosting['rewrites'], isNotEmpty);

        final manifest = jsonDecode(
          File('web/releases/manifest.json').readAsStringSync(),
        ) as Map<String, dynamic>;
        expect(manifest['projectId'], 'cotsworth-calendar-app');
        final platforms = manifest['platforms'] as Map<String, dynamic>;
        expect(
          platforms.keys,
          containsAll(<String>[
            'web',
            'android',
            'ios',
            'windows',
            'macos',
            'linux',
          ]),
        );
      },
    );

    testWidgets(
      'hides active Web platform and copies canonical Firebase Hosting URL',
      (tester) async {
        String? copied;
        Uri? launched;

        await tester.pumpWidget(
          MaterialApp(
            supportedLocales: AppL10nConfig.supportedLocales,
            localizationsDelegates: AppL10nConfig.localizationsDelegates,
            home: Scaffold(
              body: PlatformDownloadsDialog(
                overrideIsWeb: true,
                onCopyUrl: (url) async {
                  copied = url;
                },
                onLaunchUrl: (uri) async {
                  launched = uri;
                  return true;
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('download_option_web')), findsNothing);
        expect(
          find.byKey(const Key('download_option_android')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('download_option_ios')), findsOneWidget);
        expect(
          find.byKey(const Key('download_option_windows')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('download_option_macos')), findsOneWidget);
        expect(find.byKey(const Key('download_option_linux')), findsOneWidget);

        await tester.tap(find.byKey(const Key('copy_web_app_link_button')));
        await tester.pumpAndSettle();
        expect(copied, AppConstants.webAppUrl);

        await tester.tap(find.byKey(const Key('open_web_intro_button')));
        await tester.pumpAndSettle();
        expect(launched.toString(), AppConstants.introWebUrl);
      },
    );

    testWidgets('hides active Android platform and shows Web option', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          supportedLocales: AppL10nConfig.supportedLocales,
          localizationsDelegates: AppL10nConfig.localizationsDelegates,
          home: Scaffold(
            body: PlatformDownloadsDialog(
              overrideIsWeb: false,
              overrideTargetPlatform: TargetPlatform.android,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('download_option_android')), findsNothing);
      expect(find.byKey(const Key('download_option_web')), findsOneWidget);
      expect(find.byKey(const Key('download_option_windows')), findsOneWidget);
    });

    testWidgets('AppFooter opens PlatformDownloadsDialog from Downloads link', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          supportedLocales: AppL10nConfig.supportedLocales,
          localizationsDelegates: AppL10nConfig.localizationsDelegates,
          home: const Scaffold(body: Center(child: AppFooter())),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('footer_downloads_link')));
      await tester.pumpAndSettle();
      expect(find.byType(PlatformDownloadsDialog), findsOneWidget);
    });
  });
}
