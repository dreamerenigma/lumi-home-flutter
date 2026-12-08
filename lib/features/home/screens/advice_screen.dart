import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/data/advice_data.dart';
import 'package:lumi_home/features/personalization/widgets/dialogs/tools_bottom_dialog.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';

class AdviceScreen extends StatelessWidget {
  const AdviceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              Row(
                children: [
                  GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.arrow_back_ios_new_rounded, size: 23, color: AppColors.white)),
                  const SizedBox(width: 14),
                  Text('Советы', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w400)),
                  const Spacer(),
                  GestureDetector(
                    child: const Icon(Icons.more_vert_rounded, size: 25, color: AppColors.white),
                    onTap: () {
                      showToolsBottomDialog(context);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ScrollConfiguration(
                  behavior: NoGlowScrollBehavior(),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          decoration: BoxDecoration(color: AppColors.greenColorDark, borderRadius: BorderRadius.circular(12)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text('Декабрь', style: TextStyle(color: AppColors.black, fontSize: 17, fontWeight: FontWeight.w600)),
                                  const Spacer(),
                                  Container(
                                    width: 46,
                                    height: 46,
                                    decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.white.withValues(alpha: 0.2)),
                                    child: Center(child: Text('😊', style: TextStyle(fontSize: 26))),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Поддерживайте здоровье и жизнеспособность своих растений круглый год с помощью наших советов по сезонному уходу.',
                                textAlign: TextAlign.left,
                                style: TextStyle(color: AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w600, height: 1.5),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 35),
                        Column(
                          children: List.generate(
                            adviceList.length, (index) {
                            final advice = adviceList[index];

                            return Padding(
                              padding: EdgeInsets.only(bottom: index == adviceList.length - 1 ? 0 : 50),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      SvgPicture.asset(AppVectors.lampBulb, width: 18, height: 18),
                                      const SizedBox(width: 6),
                                      Text('Совет ${index + 1}', style: TextStyle(color: AppColors.buttonDisabled, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
                                    ],
                                  ),
                                  const SizedBox(height: 15),
                                  Text(advice.title, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMg, fontWeight: FontWeight.w600, height: 1.5)),
                                  const SizedBox(height: 10),
                                  Text(advice.description, style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400, height: 1.4)),
                                ],
                              ),
                            );
                          },
                          ),
                        ),
                        const SizedBox(height: 32),
                        Center(
                          child: Text('Вы довольны этой страницей?', textAlign: TextAlign.center, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _buildFeedbackButton(
                                context: context,
                                icon: AppVectors.likeFilled,
                                text: 'Да',
                                onTap: () {},
                              ),
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              child: _buildFeedbackButton(
                                context: context,
                                icon: AppVectors.dislikeFilled,
                                text: 'Нет',
                                onTap: () {},
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeedbackButton({required BuildContext context, required String icon, required String text, required VoidCallback onTap}) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(35),
        splashColor: context.isDarkMode ? AppColors.lightSoftNight : AppColors.grey,
        highlightColor: context.isDarkMode ? AppColors.lightSoftNight : AppColors.grey,
        onTap: onTap,
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: AppColors.transparent, borderRadius: BorderRadius.circular(35), border: Border.all(color: AppColors.darkGrey, width: 1)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(icon, width: 18, height: 18, colorFilter: ColorFilter.mode(AppColors.white, BlendMode.srcIn)),
              const SizedBox(width: 8),
              Text(text, style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}
