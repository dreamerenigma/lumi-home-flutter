import 'package:flutter_svg/svg.dart';
import 'package:lumi_home/common/widgets/animations/scale_on_tap.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../../utils/constants/app_colors.dart';
import '../../../../../utils/constants/app_sizes.dart';

class SupportScreen extends StatefulWidget {
  final VoidCallback? onContactTap;
  final ValueChanged<String>? onSend;

  const SupportScreen({
    super.key,
    this.onContactTap,
    this.onSend,
  });

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final TextEditingController questionController = TextEditingController();

  @override
  void dispose() {
    questionController.dispose();
    super.dispose();
  }

  void _sendQuestion() {
    final question = questionController.text.trim();

    if (question.isEmpty) return;

    widget.onSend?.call(question);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, right: 8, top: 10),
              child: SizedBox(
                height: 40,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Material(
                        type: MaterialType.circle,
                        color: AppColors.transparent,
                        child: InkWell(
                          splashFactory: NoSplash.splashFactory,
                          borderRadius: BorderRadius.circular(35),
                          splashColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                          highlightColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                          onTap: () => Get.back(),
                          child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.arrow_back_ios_new_rounded, size: 24)),
                        ),
                      ),
                    ),
                    Center(
                      child: Text('Помощь', style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: 19, fontWeight: FontWeight.w500)),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(top: 10, bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        'Здравствуйте, чем мы можем вам помочь?',
                        style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeXl, fontWeight: FontWeight.w600, height: 1.3),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: context.isDarkMode ? AppColors.mildNight : AppColors.grey,
                          borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(20), bottomRight: Radius.circular(20)),
                        ),
                        child: Text(
                          'Задайте свой вопрос здесь, чтобы быстро получить помощь.',
                          style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400, height: 1.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20, top: 6, bottom: 10),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: IntrinsicWidth(
                      child: ScaleOnTap(
                        onTap: () {},
                        child: Container(
                          decoration: BoxDecoration(color: context.isDarkMode ? AppColors.mildNight : AppColors.grey, borderRadius: BorderRadius.circular(35)),
                          child: Material(
                            color: AppColors.transparent,
                            child: InkWell(
                              splashFactory: NoSplash.splashFactory,
                              borderRadius: BorderRadius.circular(35),
                              splashColor: context.isDarkMode ? AppColors.darkerGrey : AppColors.grey,
                              highlightColor: context.isDarkMode ? AppColors.darkerGrey : AppColors.grey,
                              hoverColor: context.isDarkMode ? AppColors.darkerGrey : AppColors.grey,
                              onTap: widget.onContactTap,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                child: Row(
                                  children: [
                                    SvgPicture.asset(AppVectors.messageDot, width: 21, height: 21, colorFilter: const ColorFilter.mode(AppColors.greenColorDark, BlendMode.srcIn)),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Свяжитесь с нами',
                                        style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.mildNight,
                    border: Border(top: BorderSide(color: context.isDarkMode ? AppColors.softNight : AppColors.grey, width: 1)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 48, maxHeight: 120),
                            decoration: BoxDecoration(color: context.isDarkMode ? AppColors.lightSoftNight : AppColors.grey, borderRadius: BorderRadius.circular(30)),
                            child: TextSelectionTheme(
                              data: TextSelectionThemeData(
                                cursorColor: AppColors.primary,
                                selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
                                selectionHandleColor: AppColors.primary,
                              ),
                              child: TextField(
                                controller: questionController,
                                minLines: 1,
                                maxLines: 4,
                                textCapitalization:
                                TextCapitalization.sentences,
                                style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                                decoration: InputDecoration(
                                  hintText: 'Введите здесь ваш вопрос',
                                  hintStyle: TextStyle(color: AppColors.buttonDisabled, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Material(
                          color: AppColors.lightSoftNight,
                          shape: const CircleBorder(),
                          child: InkWell(
                            splashFactory: NoSplash.splashFactory,
                            customBorder: const CircleBorder(),
                            splashColor: context.isDarkMode ? AppColors.darkerGrey : AppColors.grey,
                            highlightColor: context.isDarkMode ? AppColors.darkerGrey : AppColors.grey,
                            hoverColor: context.isDarkMode ? AppColors.darkerGrey : AppColors.grey,
                            onTap: _sendQuestion,
                            child: SizedBox(
                              width: 50,
                              height: 50,
                              child: Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.send_rounded, size: 23, color: AppColors.white)),
                            ),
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
      ),
    );
  }
}
