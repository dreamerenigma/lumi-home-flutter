import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import '../../../routes/routes.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/local_storage/storage_utility.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  int index = 0;
  bool isAccepted = false;

  void next() {
    if (index < 2) {
      setState(() {
        index++;
      });
    } else {
      finish();
    }
  }

  Future<void> finish() async {
    final storage = LocalStorage.instance();

    await storage.setFirstLaunchDone();
    Get.offAllNamed(Routes.signIn);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (child, animation) {
          return FadeTransition(opacity: animation, child: child);
        },
        child: KeyedSubtree(key: ValueKey(index), child: _buildPage()),
      ),
    );
  }

  Widget _buildPage() {
    switch (index) {
      case 0:
        return _buildAgeScreen();
      case 1:
        return _buildOnboarding1();
      case 2:
        return _buildOnboarding2();
      default:
        return _buildAgeScreen();
    }
  }

  Widget _buildAgeScreen() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: Image.asset(AppImages.intro, fit: BoxFit.cover)),
        Container(color: AppColors.black.withAlpha((0.5 * 255).toInt())),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(child: Image.asset(AppImages.appLogo, width: 180, height: 180)),
            const SizedBox(height: 20),
            Text("Вам 18 или больше?", style: TextStyle(fontSize: AppSizes.fontSizeXl, color: context.isDarkMode ? AppColors.white : AppColors.black)),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text("LumiHome требует, чтобы вы соответствовали установленым законом требованиям к возрусту для просмотра информации через приложение LumiHome.", style: TextStyle(fontSize: AppSizes.fontSizeSm, color: AppColors.white)),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: isAccepted,
                    onChanged: (value) {
                      setState(() {
                        isAccepted = value ?? false;
                      });
                    },
                    activeColor: AppColors.green,
                    splashRadius: 0,
                  ),
                  Expanded(
                    child: Opacity(
                      opacity: isAccepted ? 1.0 : 0.4,
                      child: IgnorePointer(
                        ignoring: !isAccepted,
                        child: RichText(
                          textAlign: TextAlign.left,
                          text: TextSpan(
                            style: TextStyle(fontSize: AppSizes.fontSizeSm, color: AppColors.white),
                            children: [
                              const TextSpan(text: "Я подтверждаю, что мне 18 или больше и что я согласен с "),
                              TextSpan(
                                text: "Условиями использования",
                                style: TextStyle(decoration: TextDecoration.underline, color: AppColors.white),
                                recognizer: TapGestureRecognizer()..onTap = () {},
                              ),
                              const TextSpan(text: " и "),
                              TextSpan(
                                text: "Политикой конфиденциальности",
                                style: TextStyle(decoration: TextDecoration.underline, color: AppColors.white),
                                recognizer: TapGestureRecognizer()..onTap = () {},
                              ),
                              const TextSpan(text: "."),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 100),
            ElevatedButton(
              onPressed: isAccepted ? next : null,
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
                  if (states.contains(WidgetState.disabled)) {
                    return AppColors.primaryDark.withAlpha((0.5 * 255).toInt());
                  }
                  return AppColors.primary.withAlpha((0.7 * 255).toInt());
                }),
                foregroundColor: WidgetStateProperty.all(AppColors.white),
                elevation: WidgetStateProperty.all(0),
                padding: WidgetStateProperty.all(const EdgeInsets.symmetric(horizontal: 26, vertical: 10)),
                shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                side: WidgetStateProperty.all(BorderSide.none),
              ),
              child: Text("Принять", style: TextStyle(fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => SystemNavigator.pop(),
              style: ElevatedButton.styleFrom(foregroundColor: AppColors.primaryDark.withAlpha((0.2 * 255).toInt())),
              child: Text("Отказаться", style: TextStyle(color: AppColors.primary.withAlpha((0.8 * 255).toInt()))),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOnboarding1() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(AppImages.onboarding1, fit: BoxFit.cover),
        Container(color: AppColors.black.withAlpha((0.1 * 255).toInt())),
        Column(
          children: [
            SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Material(
                    type: MaterialType.circle,
                    color: AppColors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(30),
                      splashColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                      highlightColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                      onTap: () {
                        if (index > 0) {
                          setState(() {
                            index--;
                          });
                        }
                      },
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: AppColors.black.withAlpha((0.5 * 255).toInt()), shape: BoxShape.circle),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                          color: AppColors.white,
                          onPressed: () {
                            if (index > 0) {
                              setState(() {
                                index--;
                              });
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  Material(
                    color: AppColors.transparent,
                    child: Ink(
                      decoration: BoxDecoration(color: AppColors.white.withAlpha((0.15 * 255).toInt()), borderRadius: BorderRadius.circular(20)),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        splashColor: AppColors.white.withAlpha((0.2 * 255).toInt()),
                        highlightColor: AppColors.white.withAlpha((0.2 * 255).toInt()),
                        onTap: next,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          child: Text("Далее", style: TextStyle(fontWeight: FontWeight.w500, color: AppColors.white)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 600),
              opacity: 1.0,
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 600),
                offset: Offset(0, 0),
                child: Text("Контролируй свой умный дом", style: TextStyle(fontSize: AppSizes.fontSizeXl, color: AppColors.white)),
              ),
            ),
            const SizedBox(height: 60),
          ],
        ),
      ],
    );
  }

  Widget _buildOnboarding2() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(AppImages.onboarding2, fit: BoxFit.cover),
        Container(color: AppColors.black.withAlpha((0.4 * 255).toInt())),
        Column(
          children: [
            SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Material(
                    type: MaterialType.circle,
                    color: AppColors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(30),
                      splashColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                      highlightColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                      onTap: () {
                        if (index > 0) {
                          setState(() {
                            index--;
                          });
                        }
                      },
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: AppColors.black.withAlpha((0.5 * 255).toInt()), shape: BoxShape.circle),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                          color: AppColors.white,
                          onPressed: () {
                            if (index > 0) {
                              setState(() {
                                index--;
                              });
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  Material(
                    color: AppColors.transparent,
                    child: Ink(
                      decoration: BoxDecoration(color: AppColors.white.withAlpha((0.15 * 255).toInt()), borderRadius: BorderRadius.circular(20)),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        splashColor: AppColors.white.withAlpha((0.2 * 255).toInt()),
                        highlightColor: AppColors.white.withAlpha((0.2 * 255).toInt()),
                        onTap: next,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          child: Text("Начать", style: TextStyle(fontWeight: FontWeight.w500, color: AppColors.white)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 600),
              opacity: 1.0,
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 600),
                offset: Offset(0, 0),
                child: Text("Автоматизация и комфорт", style: TextStyle(fontSize: AppSizes.fontSizeXl, color: AppColors.white)),
              ),
            ),
            const SizedBox(height: 60),
          ],
        ),
      ],
    );
  }
}
