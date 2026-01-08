// Project: Sport Vision

import 'dart:async';
import 'dart:ui';

import 'package:sport_vision/src/app/router.dart';
import 'package:sport_vision/src/base/di/locator.dart';
import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/utils/constants.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:window_manager/window_manager.dart';

class App extends ConsumerStatefulWidget {
  const App({
    super.key,
  });

  @override
  ConsumerState<App> createState() => _App();

  static Future<void> run() async {
    WidgetsFlutterBinding.ensureInitialized();
    // To remove # on url web
    usePathUrlStrategy();

    setUpInjector();

    await EasyLocalization.ensureInitialized();

    await windowManager.ensureInitialized();

    windowManager.waitUntilReadyToShow().then((_) async{
      await windowManager.setTitleBarStyle(TitleBarStyle.hidden);
      await windowManager.setFullScreen(true);
    });

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]).then(
          (_) => runApp(
            App._EasyLocalization(
              child: const ProviderScope(
                child: App(),
              ),
            ),
          ),
    );
  }

  // ignore: non_constant_identifier_names
  static Widget _EasyLocalization({required Widget child}) {
    return EasyLocalization(
      path: 'assets/i18n',
      supportedLocales: const [Locale('ja', 'JP')],
      useOnlyLangCode: true,
      child: Builder(
        builder: (context) {
          unawaited(context.setLocale(const Locale('ja', 'JP')));
          return child;
        },
      ),
    );
  }
}

class _App extends ConsumerState<App> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      scrollBehavior: MyCustomScrollBehavior(),
      builder: (context, child) {
        return Stack(
          children: [
            //FIXME: Issue not showing pictograms when building with CanvasKit in web
            const Opacity(
              opacity: 0,
              child: SizedBox(width: 0, child: Text(kSpecialLanguage)),
            ),
            child!,
          ],
        );
      },
      title: 'Sport Vision',
      theme: AppTheme.theme,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
    );
  }
}

class MyCustomScrollBehavior extends MaterialScrollBehavior {
  // Override behavior methods and getters like dragDevices
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
      };
}
