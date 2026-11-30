import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cotsworth_calendar_app/core/l10n/app_l10n_config.dart';
import 'package:cotsworth_calendar_app/core/storage/local_storage_service.dart';
import 'package:cotsworth_calendar_app/core/theme/app_theme.dart';
import 'package:cotsworth_calendar_app/core/theme/motion_cubit.dart';
import 'package:cotsworth_calendar_app/core/theme/theme_cubit.dart';
import 'package:cotsworth_calendar_app/features/auth/data/auth_repository.dart';
import 'package:cotsworth_calendar_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:cotsworth_calendar_app/features/calendar/presentation/bloc/sky_cubit.dart';
import 'package:cotsworth_calendar_app/features/settings/data/datasources/local_settings_datasource.dart';
import 'package:cotsworth_calendar_app/features/settings/data/datasources/remote_settings_datasource.dart';
import 'package:cotsworth_calendar_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:cotsworth_calendar_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:cotsworth_calendar_app/features/settings/presentation/pages/settings_page.dart';

void main() {
  Future<void> pumpSettingsPage(
    WidgetTester tester, {
    required Size size,
    bool isWeb = false,
    TargetPlatform platform = TargetPlatform.android,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final storage = InMemoryLocalStorageService(
      darkMode: true,
      guestLoggedIn: true,
    );
    final authRepo = AuthRepository(
      storage,
      isFirebaseInitialized: () => false,
    );
    final settingsRepo = SettingsRepositoryImpl(
      local: LocalSettingsDataSource(storage),
      remote: RemoteSettingsDataSource(isFirebaseInitialized: () => false),
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit(storage)),
          BlocProvider(create: (_) => MotionCubit(storage)),
          BlocProvider(
            create: (ctx) =>
                SkyCubit(storage: storage, themeCubit: ctx.read<ThemeCubit>()),
          ),
          BlocProvider(create: (_) => AuthCubit(authRepo)),
          BlocProvider(
            create: (ctx) => SettingsCubit(
              repository: settingsRepo,
              themeCubit: ctx.read<ThemeCubit>(),
              motionCubit: ctx.read<MotionCubit>(),
              skyCubit: ctx.read<SkyCubit>(),
              statusAutoHideDuration: Duration.zero,
            ),
          ),
        ],
        child: MaterialApp(
          supportedLocales: AppL10nConfig.supportedLocales,
          localizationsDelegates: AppL10nConfig.localizationsDelegates,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          home: Scaffold(
            body: SettingsPage(
              isWebOverride: isWeb,
              platformOverride: platform,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('SettingsPage Responsive & Platform Controls', () {
    testWidgets('renders Android controls cleanly at Mobile (390x844)', (
      tester,
    ) async {
      await pumpSettingsPage(
        tester,
        size: const Size(390, 844),
        isWeb: false,
        platform: TargetPlatform.android,
      );

      expect(find.text('Settings'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const Key('platform_section_android')),
      );
      expect(find.byKey(const Key('platform_section_android')), findsOneWidget);
      expect(find.text('Material You Dynamic Color'), findsOneWidget);
      expect(find.byKey(const Key('platform_section_ios')), findsNothing);
    });

    testWidgets('renders iOS controls cleanly without overflow', (
      tester,
    ) async {
      await pumpSettingsPage(
        tester,
        size: const Size(390, 844),
        isWeb: false,
        platform: TargetPlatform.iOS,
      );

      await tester.ensureVisible(find.byKey(const Key('platform_section_ios')));
      expect(find.byKey(const Key('platform_section_ios')), findsOneWidget);
      expect(find.text('App Icon Badge Count'), findsOneWidget);
    });

    testWidgets('renders Web controls cleanly at Desktop (1440x900)', (
      tester,
    ) async {
      await pumpSettingsPage(
        tester,
        size: const Size(1440, 900),
        isWeb: true,
        platform: TargetPlatform.linux,
      );

      expect(find.byKey(const Key('platform_section_web')), findsOneWidget);
      expect(find.text('Install Web App (PWA)'), findsOneWidget);
      expect(find.byKey(const Key('footer_github_button')), findsOneWidget);
    });
  });
}
