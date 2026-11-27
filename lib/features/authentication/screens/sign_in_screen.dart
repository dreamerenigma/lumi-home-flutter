import 'package:flutter/gestures.dart';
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

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    return MediaQuery(
      data: mediaQuery.copyWith(viewInsets: EdgeInsets.zero, padding: EdgeInsets.zero, viewPadding: EdgeInsets.zero),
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
                        Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.primary),
                        SizedBox(width: 6),
                        Text("Назад", style: TextStyle(fontSize: AppSizes.fontSizeMd, color: AppColors.primary)),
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
                            style: TextStyle(fontSize: AppSizes.fontSizeGl, color: context.isDarkMode ? AppColors.white : AppColors.black),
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
                                hintStyle: TextStyle(color: context.isDarkMode ? AppColors.darkGrey : AppColors.grey, fontSize: AppSizes.fontSizeMd),
                                filled: true,
                                fillColor: AppColors.grey.withAlpha(50),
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
                                hintStyle: TextStyle(color: context.isDarkMode ? AppColors.darkGrey : AppColors.grey, fontSize: AppSizes.fontSizeMd),
                                filled: true,
                                fillColor: AppColors.grey.withAlpha(50),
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
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.black,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: BorderSide.none,
                            ),
                            child: Text("Продолжить", style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w400)),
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
            ),
          ],
        ),
      ),
    );
  }
}
