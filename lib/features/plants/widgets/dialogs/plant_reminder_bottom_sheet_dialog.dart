import 'package:get/get.dart';
import 'package:lumi_home/common/widgets/animations/scale_on_tap.dart';
import 'package:lumi_home/features/personalization/widgets/buttons/close_button_circle.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lumi_home/common/widgets/dividers/custom_divider.dart';
import 'package:lumi_home/common/widgets/switches/custom_switch.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';

Future<void> showPlantReminderBottomSheetDialog(BuildContext context, {required String plantName}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    backgroundColor: AppColors.transparent,
    builder: (context) => PlantReminderBottomSheetDialog(plantName: plantName)
  );
}

class PlantReminderBottomSheetDialog extends StatefulWidget {
  final String plantName;

  const PlantReminderBottomSheetDialog({
    super.key,
    required this.plantName,
  });

  @override
  State<PlantReminderBottomSheetDialog> createState() => _PlantReminderBottomSheetDialogState();
}

class _PlantReminderBottomSheetDialogState extends State<PlantReminderBottomSheetDialog> {
  bool _isSmartScheduleEnabled = false;

  void _confirm() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.96,
        padding: const EdgeInsets.only(top: 12, bottom: 20),
        decoration: const BoxDecoration(color: AppColors.bottomDialogGreenDark, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: _buildHeader()),
            const CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 0, color: AppColors.dividerGreenDark),
            const SizedBox(height: 25),
            Expanded(
              child: ScrollConfiguration(
                behavior: NoGlowScrollBehavior(),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        _buildSettingTile(
                          icon: AppVectors.clock,
                          title: 'Напоминать мне о',
                          value: 'Вода',
                          onTap: () {},
                        ),
                        const SizedBox(height: 12),
                        _buildSettingTile(
                          icon: AppVectors.calendar,
                          title: 'Последний полив',
                          value: 'Сегодня',
                          onTap: () {},
                        ),
                        const SizedBox(height: 12),
                        _buildSettingTile(
                          icon: AppVectors.notification,
                          title: 'Время оповещения',
                          value: '18:00',
                          onTap: () {},
                        ),
                        const SizedBox(height: 12),
                        _buildSmartScheduleTile(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ScaleOnTap(
                onTap: () {},
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _confirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.greenColor,
                      foregroundColor: AppColors.white,
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                      elevation: 0,
                      side: BorderSide.none,
                    ),
                    child: Text('Подтвердить', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              widget.plantName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600),
            ),
          ),
          Align(alignment: Alignment.centerRight, child: CloseButtonCircle(onTap: () => Navigator.pop(context))),
        ],
      ),
    );
  }

  Widget _buildSettingTile({required String icon, required String title, required String value, required VoidCallback onTap}) {
    return ScaleOnTap(
      onTap: onTap,
      child: Material(
        color: AppColors.dialogGreenDark,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          splashFactory: NoSplash.splashFactory,
          borderRadius: BorderRadius.circular(14),
          splashColor: context.isDarkMode ? AppColors.foregroundPrimaryDark : AppColors.grey,
          highlightColor: context.isDarkMode ? AppColors.foregroundPrimaryDark : AppColors.grey,
          hoverColor: context.isDarkMode ? AppColors.foregroundPrimaryDark : AppColors.grey,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                SvgPicture.asset(icon, width: 25, height: 25, colorFilter: ColorFilter.mode(context.isDarkMode ? AppColors.white : AppColors.black, BlendMode.srcIn)),
                const SizedBox(width: 12),
                Expanded(child: Text(title, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500))),
                Text(value, style: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.darkGrey),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSmartScheduleTile() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.dialogGreenDark, borderRadius: BorderRadius.circular(14)),
      child: Column(
        children: [
          Row(
            children: [
              SvgPicture.asset(AppVectors.calendarAi, width: 25, height: 25, colorFilter: ColorFilter.mode(context.isDarkMode ? AppColors.white : AppColors.black, BlendMode.srcIn)),
              const SizedBox(width: 12),
              Expanded(child: Text('Включить умное расписание', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400))),
              CustomSwitch(
                value: _isSmartScheduleEnabled,
                onChanged: (value) {
                  setState(() {
                    _isSmartScheduleEnabled = value;
                  });
                },
                activeColor: AppColors.greenColorDark,
                switchWidth: 44,
                switchHeight: 28,
                thumbSize: 21,
                thumbPadding: 3,
              ),
            ],
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 0, bottom: 0, color: AppColors.dividerGreenDark)),
          Text(
            'Мы автоматически настроим для вас напоминания, исходя из текущего сезона и данных о ваших растениях.',
            style: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeMd, height: 1.5),
          ),
        ],
      ),
    );
  }
}
