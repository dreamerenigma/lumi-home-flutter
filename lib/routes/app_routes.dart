import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:get/get_navigation/src/routes/transitions_type.dart';
import 'package:lumi_home/features/authentication/screens/sign_up_screen.dart';
import 'package:lumi_home/routes/routes.dart';
import '../features/authentication/screens/login_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/intro/screens/intro_screen.dart';
import '../features/personalization/screens/settings/settings_screen.dart';
import '../features/splash/screens/loader_screen.dart';
import '../features/splash/screens/splash_screen.dart';

class AppRoutes {
  static final pages = [
    GetPage(name: Routes.splash, page: () => const SplashScreen(), transition: Transition.fade),
    GetPage(name: Routes.loader, page: () => const LoaderScreen()),
    GetPage(name: Routes.intro, page: () => const IntroScreen()),
    GetPage(name: Routes.signIn, page: () => const LoginScreen()),
    GetPage(name: Routes.signUp, page: () => const SignUpScreen()),
    GetPage(name: Routes.home, page: () => const HomeScreen()),
    GetPage(name: Routes.settings, page: () => const SettingsScreen()),
  ];
}
