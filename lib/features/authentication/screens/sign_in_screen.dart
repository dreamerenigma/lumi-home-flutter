import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:lumi_home/api/apis.dart';
import 'package:lumi_home/common/widgets/navigations/navigation_menu.dart';
import 'package:lumi_home/core/services/authentication/user_firestore_service.dart';
import 'package:lumi_home/features/authentication/screens/email_verification_screen.dart';
import 'package:lumi_home/features/personalization/controllers/user_controller.dart';
import 'package:lumi_home/features/personalization/models/user_model.dart';
import 'package:lumi_home/utils/helpers/db_helper.dart';
import 'package:material_ui/material_ui.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_sizes.dart';
import 'package:get/get.dart';
import 'forgot_password_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty) {
      Get.snackbar('Ошибка', 'Введите электронную почту');
      return;
    }

    final emailRegex = RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,}$');

    if (!emailRegex.hasMatch(email)) {
      Get.snackbar('Ошибка', 'Введите корректный адрес электронной почты');
      return;
    }

    if (password.isEmpty) {
      Get.snackbar('Ошибка', 'Введите пароль');
      return;
    }

    setState(() => isLoading = true);

    try {
      final credential = await APIs.signInWithEmail(email: email, password: password);

      final firebaseUser = credential.user;

      if (firebaseUser == null) {
        Get.snackbar('Ошибка', 'Не удалось получить данные пользователя');
        return;
      }

      await firebaseUser.reload();

      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        Get.snackbar('Ошибка', 'Не удалось получить пользователя');
        return;
      }

      if (!currentUser.emailVerified) {
        Get.offAll(() => EmailVerificationScreen(email: currentUser.email ?? email));
        return;
      }

      final user = UserModel(id: currentUser.uid, name: currentUser.displayName ?? '', email: currentUser.email ?? email, profilePicture: currentUser.photoURL ?? '');

      await UserFirestoreService().syncUser(user);

      await DBHelper.clearUser();
      await DBHelper.insertUser(user);

      Get.find<UserController>().setUser(user);
      Get.offAll(() => const NavigationMenu());

      Get.snackbar('Успех', 'С возвращением!');
    } on FirebaseAuthException catch (e) {
      String message;

      switch (e.code) {
        case 'invalid-email':
          message = 'Некорректный адрес электронной почты';
          break;
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          message = 'Неверная электронная почта или пароль';
          break;
        case 'user-disabled':
          message = 'Этот аккаунт заблокирован';
          break;
        case 'too-many-requests':
          message = 'Слишком много попыток. Попробуйте позже';
          break;
        case 'network-request-failed':
          message = 'Проверьте подключение к интернету';
          break;
        default:
          message = 'Не удалось войти. Попробуйте ещё раз';
      }

      Get.snackbar('Ошибка входа', message);
    } catch (e, s) {
      log('Email sign-in error: $e', stackTrace: s);
      Get.snackbar('Ошибка', 'Произошла непредвиденная ошибка');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(viewInsets: EdgeInsets.zero, padding: EdgeInsets.zero, viewPadding: EdgeInsets.zero),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 40),
                InkWell(
                  onTap: () => Get.back(),
                  mouseCursor: SystemMouseCursors.basic,
                  splashColor: AppColors.transparent,
                  splashFactory: NoSplash.splashFactory,
                  hoverColor: AppColors.transparent,
                  highlightColor: AppColors.transparent,
                  focusColor: AppColors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.arrow_back_ios_new_rounded, size: 25, color: AppColors.primary),
                        SizedBox(width: 6),
                        Text("Назад", style: TextStyle(color: AppColors.primary, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 60),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Center(
                    child: Column(
                      children: [
                        const SizedBox(height: 24),
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeGl, fontWeight: FontWeight.w400),
                            children: [
                              const TextSpan(text: "Вход в "),
                              TextSpan(text: "LumiHome", style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                              const TextSpan(text: "!"),
                            ],
                          ),
                        ),
                        SizedBox(height: 22),
                        Text("войти через почту", style: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
                        const SizedBox(height: 50),
                        SizedBox(
                          height: 45,
                          child: TextSelectionTheme(
                            data: TextSelectionThemeData(
                              cursorColor: AppColors.primary,
                              selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
                              selectionHandleColor: AppColors.primary,
                            ),
                            child: TextField(
                              controller: emailController,
                              textAlign: TextAlign.center,
                              decoration: InputDecoration(
                                hintText: "Электронная почта",
                                hintStyle: TextStyle(color: context.isDarkMode ? AppColors.darkGrey : AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                                filled: true,
                                fillColor: AppColors.greenCardDark,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                              ),
                              style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontWeight: FontWeight.w400),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 45,
                          child: TextSelectionTheme(
                            data: TextSelectionThemeData(
                              cursorColor: AppColors.primary,
                              selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
                              selectionHandleColor: AppColors.primary,
                            ),
                            child: TextField(
                              controller: passwordController,
                              textAlign: TextAlign.center,
                              obscureText: true,
                              obscuringCharacter: '*',
                              decoration: InputDecoration(
                                hintText: "Пароль",
                                hintStyle: TextStyle(color: context.isDarkMode ? AppColors.darkGrey : AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                                filled: true,
                                fillColor: AppColors.greenCardDark,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                              ),
                              style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontWeight: FontWeight.w400),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "Забыли пароль?",
                                style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400, decoration: TextDecoration.underline),
                                recognizer: TapGestureRecognizer()..onTap = () {
                                  Get.to(() => const ForgotPasswordScreen(), transition: Transition.noTransition);
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : _signIn,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.black,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: BorderSide.none,
                            ),
                            child: isLoading
                              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white))
                              : Text('Войти', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 16,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: TextStyle(fontSize: AppSizes.fontSizeSm, color: AppColors.darkGrey, fontWeight: FontWeight.w400, height: 1.4),
                    children: [
                      const TextSpan(text: "Войдя в свой аккаунт, вы соглашаетесь с нашей "),
                      TextSpan(
                        text: "Политикой конфиденциальности",
                        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w400),
                        recognizer: TapGestureRecognizer()..onTap = () {},
                      ),
                      const TextSpan(text: " и "),
                      TextSpan(
                        text: "Условиями использования",
                        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w400),
                        recognizer: TapGestureRecognizer()..onTap = () {},
                      ),
                      const TextSpan(text: "."),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
