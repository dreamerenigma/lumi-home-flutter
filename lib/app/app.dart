import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart' hide GlobalMaterialLocalizations;
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:lumi_home/routes/app_routes.dart';
import 'package:lumi_home/routes/observers.dart';
import 'package:lumi_home/routes/routes.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/devices/device_utility.dart';
import 'package:lumi_home/utils/platforms/platform_utils.dart';
import 'package:lumi_home/utils/theme/theme.dart';
import '../bindings/general_bindings.dart';
import '../features/personalization/controllers/language_controller.dart';
import '../features/personalization/controllers/themes_controller.dart';
import '../features/splash/screens/main_window_screen.dart';
import '../features/utils/windows/window_util_desktop.dart';
import '../generated/l10n/l10n.dart';

Future<void> initApp() async {
  /// -- Widget Binding
  WidgetsFlutterBinding.ensureInitialized();

  /// -- System Ui mode
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  /// -- Set setting orientation to portrait only
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);

  /// -- Set system UI status bar color globally
  DeviceUtils.setStatusBarColor(AppColors.transparent);

  /// -- Size window app
  setupWindow();
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final LanguageController languageController = Get.find<LanguageController>();
    final ThemesController themesController = Get.find<ThemesController>();
    final backButtonNotifier = ValueNotifier<bool>(false);
    final currentRouteNotifier = ValueNotifier<String?>(null);
    final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

    return GetMaterialApp(
      initialBinding: GeneralBindings(),
      initialRoute: Routes.splash,
      debugShowCheckedModeBanner: false,
      themeMode: themesController.themeMode.value,
      theme: AppTheme.getLightTheme(),
      darkTheme: AppTheme.getDarkTheme(),
      getPages: AppRoutes.pages,
      locale: Locale(languageController.selectedLanguage.value),
      localizationsDelegates: [const AppLocalizationDelegate(), ...GlobalMaterialLocalizations.delegates, GlobalWidgetsLocalizations.delegate],
      supportedLocales: const [Locale('ru'), Locale('en'), Locale('es')],
      navigatorKey: navigatorKey,
      navigatorObservers: [RouteNotifierObserver(currentRouteNotifier), BackButtonObserver(backButtonNotifier)],
      builder: (context, child) {
        return isWindows ? MainWindow(currentRouteNotifier: currentRouteNotifier, child: child ?? const SizedBox()) : (child ?? const SizedBox());
      },
    );
  }
}
