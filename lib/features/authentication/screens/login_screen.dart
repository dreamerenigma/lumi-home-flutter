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

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  style: TextStyle(fontSize: AppSizes.fontSizeGl, color: context.isDarkMode ? AppColors.white : AppColors.black),
                  children: [
                    const TextSpan(text: "Вход в "),
                    TextSpan(text: "LumiHome", style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                    const TextSpan(text: "!"),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: () async {
                  final user = await APIs.signInWithGoogle();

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

                  Get.offAll(() => const NavigationMenu());
                  Get.snackbar('Успех', 'Привет, ${user.name}!');
                },
                icon: Image.asset(AppImages.googleLogo, color: AppColors.white, width: 28, height: 28),
                label: const Text("Продолжить через Google", style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w400)),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(40),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  backgroundColor: AppColors.error,
                  foregroundColor: AppColors.black,
                  side: BorderSide.none,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () {
                  Get.to(() => const SignInScreen(), transition: Transition.noTransition);
                },
                icon: const Icon(Icons.email, size: 24),
                label: Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Text("Продолжить через Email", style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontWeight: FontWeight.w400)),
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(40),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  backgroundColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                  foregroundColor: AppColors.darkerGrey,
                  side: BorderSide.none,
                ),
              ),
              const SizedBox(height: 16),
              RichText(
                text: TextSpan(
                  style: TextStyle(fontSize: AppSizes.fontSizeSm, color: context.isDarkMode ? AppColors.darkGrey : AppColors.darkGrey),
                  children: [
                    const TextSpan(text: "Нет аккаунта? "),
                    TextSpan(
                      text: "Регистрация",
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w400),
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
                    style: TextStyle(fontSize: AppSizes.fontSizeSm, color: AppColors.darkGrey, fontWeight: FontWeight.w400, height: 1.4),
                    children: [
                      const TextSpan(text: "Войдя в свой аккаунт, вы соглашаетесь с нашей "),
                      TextSpan(
                        text: "политикой конфиденциальности",
                        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w400),
                        recognizer: TapGestureRecognizer()..onTap = () {},
                      ),
                      const TextSpan(text: " и "),
                      TextSpan(
                        text: "условиями использования",
                        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w400),
                        recognizer: TapGestureRecognizer()..onTap = () {},
                      ),
                      const TextSpan(text: "."),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
