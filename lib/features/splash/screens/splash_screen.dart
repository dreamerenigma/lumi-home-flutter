import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../generated/l10n/l10n.dart';
import '../../../common/widgets/navigations/navigation_menu.dart';
import '../../../routes/routes.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_sizes.dart';
import '../../../utils/helpers/db_helper.dart';
import '../../../utils/local_storage/storage_utility.dart';
import '../../../utils/platforms/platform_utils.dart';
import '../../personalization/controllers/user_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom]);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: AppColors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ));

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _initializeApp();
    });
  }

  Future<void> _checkUser() async {
    final user = await DBHelper.getUser();
    final userController = Get.find<UserController>();

    if (user != null) {
      userController.setUser(user);
      Get.offAll(() => const NavigationMenu());
    } else {
      Get.offAllNamed(Routes.signIn);
    }
  }

  Future<void> _initializeApp() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final storage = LocalStorage.instance();

    if (storage.isFirstLaunch()) {
      Get.offAllNamed(Routes.intro);
    } else {
      await _checkUser();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);

    return Scaffold(
      backgroundColor: context.isDarkMode ? AppColors.backgroundGreenDark : AppColors.grey.withAlpha((0.7 * 255).toInt()),
      body: Stack(
        children: [
          if (isWebOrWindows) Center(child: Image.asset(AppImages.appLogo, width: mq.size.width * .15))
          else
            Positioned(
              top: mq.size.height * 0.35,
              left: 0,
              right: 0,
              child: Center(child: Image.asset(AppImages.appLogo, width: mq.size.width * .5)),
            ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              minimum: const EdgeInsets.only(bottom: AppSizes.defaultSpace),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    S.of(context).createIn,
                    style: TextStyle(color: context.isDarkMode ? AppColors.darkGrey : AppColors.darkerGrey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400),
                  ),
                  Image.asset(AppImages.logoIS, width: 150),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
