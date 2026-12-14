import 'dart:developer';
import 'package:lumi_home/core/services/authentication/user_firestore_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:get/get.dart';
import 'package:lumi_home/features/authentication/screens/sign_in_screen.dart';
import 'package:lumi_home/features/authentication/screens/sign_up_screen.dart';
import '../../../api/apis.dart';
import '../../../common/widgets/navigations/navigation_menu.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_sizes.dart';
import '../../../utils/helpers/db_helper.dart';
import '../../personalization/controllers/user_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isLoading = false;

  Future<void> _signInWithGoogle() async {
    if (isLoading) return;

    setState(() => isLoading = true);

    try {
      final user = await APIs.signInWithGoogle();

      if (!mounted) return;

      if (user == null) {
        Get.snackbar('Ошибка', 'Не удалось войти через Google');
        return;
      }

      final userController = Get.find<UserController>();

      userController.setUser(user);

      await DBHelper.insertUser(user);

      try {
        await UserFirestoreService().syncUser(user);
      } catch (e, s) {
        log('Profile sync error: $e', stackTrace: s);
      }

      if (!mounted) return;

      Get.offAll(() => const NavigationMenu());

      Get.snackbar('Успех', 'Привет, ${user.name}!');
    } catch (error, stackTrace) {
      log('Google sign-in error: $error', stackTrace: stackTrace);

      if (mounted) {
        Get.snackbar('Ошибка', 'Не удалось выполнить вход через Google');
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 34),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  Center(child: Image.asset(AppImages.appLogo, width: 180, height: 180)),
                  const SizedBox(height: 24),
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeGl, fontWeight: FontWeight.w400),
                      children: [
                        const TextSpan(text: "Вход в "),
                        TextSpan(text: "LumiHome", style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                        const TextSpan(text: "!"),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton.icon(
                    onPressed: isLoading ? null : _signInWithGoogle,
                    icon: Image.asset(AppImages.googleLogo, color: AppColors.white, width: 28, height: 28),
                    label: Text("Продолжить через Google", style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.black,
                      minimumSize: const Size.fromHeight(40),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      side: BorderSide.none,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: isLoading ? null : () {
                      Get.to(() => const SignInScreen(), transition: Transition.noTransition);
                    },
                    icon: const Icon(Icons.email, size: 25, color: AppColors.white),
                    label: Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Text("Продолжить через Email", style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
                    ),
                    style: ElevatedButton.styleFrom(
                      splashFactory: NoSplash.splashFactory,
                      minimumSize: const Size.fromHeight(40),
                      backgroundColor: context.isDarkMode ? AppColors.dialogGreenDark : AppColors.grey,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      foregroundColor: AppColors.darkerGrey,
                      side: BorderSide.none,
                    ),
                  ),
                  const SizedBox(height: 16),
                  RichText(
                    text: TextSpan(
                      style: TextStyle(color: context.isDarkMode ? AppColors.darkGrey : AppColors.darkGrey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400),
                      children: [
                        TextSpan(text: "Нет аккаунта? ", style: TextStyle(fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
                        TextSpan(
                          text: "Регистрация",
                          style: TextStyle(color: AppColors.primary, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400),
                          recognizer: TapGestureRecognizer()..onTap = () {
                            Get.to(() => const SignUpScreen(), transition: Transition.noTransition);
                          },
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.4),
                        children: [
                          TextSpan(text: "Войдя в свой аккаунт, вы соглашаетесь с нашей ", style: TextStyle(fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
                          TextSpan(
                            text: "Политикой конфиденциальности",
                            style: TextStyle(color: AppColors.primary, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400),
                            recognizer: TapGestureRecognizer()..onTap = () {},
                          ),
                          TextSpan(text: " и ", style: TextStyle(fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
                          TextSpan(
                            text: "Условиями использования",
                            style: TextStyle(color: AppColors.primary, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400),
                            recognizer: TapGestureRecognizer()..onTap = () {},
                          ),
                          TextSpan(text: ".", style: TextStyle(fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (isLoading)
          Positioned.fill(
            child: Container(
              color: AppColors.backgroundGreenDark.withValues(alpha: 0.5),
              child: const Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3)),
            ),
          ),
      ],
    );
  }
}
