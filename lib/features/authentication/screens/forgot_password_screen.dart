import 'package:material_ui/material_ui.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_sizes.dart';
import 'package:get/get.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
              const SizedBox(height: 100),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Center(
                  child: Column(
                    children: [
                      Text("Восстановить пароль", style: TextStyle(fontSize: AppSizes.fontSizeGl, fontWeight: FontWeight.bold)),
                      SizedBox(height: 8),
                      Text("Введите email, на который была зарегистрирована учётная запись", style: TextStyle(fontSize: AppSizes.fontSizeSm, color: AppColors.darkGrey), textAlign: TextAlign.center),
                      const SizedBox(height: 40),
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
                            style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                          ),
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
                          child: Text("Восстановить", style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w400)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
