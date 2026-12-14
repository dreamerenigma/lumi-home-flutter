import 'package:lumi_home/common/widgets/dividers/custom_divider.dart';
import 'package:lumi_home/features/personalization/models/settings_option_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../common/widgets/switches/custom_switch.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';

class SettingsSection extends StatelessWidget {
  final List<SettingsOptionModel> options;
  final BuildContext context;

  const SettingsSection({
    super.key,
    required this.options,
    required this.context,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: context.isDarkMode ? AppColors.greenCardDark : AppColors.grey, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: List.generate(options.length * 2 - 1, (index) {
          final option = options[index ~/ 2];

          if (index.isOdd) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 0, bottom: 0, color: AppColors.dividerGreenDark),
            );
          }
          
          return Material(
            color: AppColors.transparent,
            child: InkWell(
              splashFactory: NoSplash.splashFactory,
              borderRadius: BorderRadius.only(
                topLeft: index == 0 ? const Radius.circular(12) : Radius.zero,
                topRight: index == 0 ? const Radius.circular(12) : Radius.zero,
                bottomLeft: index == options.length * 2 - 2 ? const Radius.circular(12) : Radius.zero,
                bottomRight: index == options.length * 2 - 2 ? const Radius.circular(12) : Radius.zero,
              ),
              highlightColor: context.isDarkMode ? AppColors.foregroundPrimaryDark : AppColors.grey,
              splashColor: context.isDarkMode ? AppColors.foregroundPrimaryDark : AppColors.grey,
              onTap: () {
                if (option.hasSwitch && option.onSwitchChanged != null) {
                  option.onSwitchChanged!(!option.switchValue);
                } else {
                  option.onTap?.call();
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  option.iconPath,
                                  width: 20,
                                  height: 20,
                                  colorFilter: ColorFilter.mode(context.isDarkMode ? AppColors.white : AppColors.black, BlendMode.srcIn),
                                ),
                                const SizedBox(width: 8),
                                Expanded(child: Text(option.title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400, overflow: TextOverflow.ellipsis), maxLines: 1)),
                              ],
                            ),
                            if (option.subtitle != null) ...[
                              const SizedBox(height: 2),
                              Padding(
                                padding: const EdgeInsets.only(left: 28),
                                child: Text(option.subtitle!, style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (option.hasSwitch)
                      CustomSwitch(
                        value: option.switchValue,
                        onChanged: option.onSwitchChanged,
                        activeColor: AppColors.greenColorDark,
                        switchWidth: 40,
                        switchHeight: 24,
                        thumbSize: 16,
                        thumbPadding: 5,
                      )
                    else if (option.trailingText != null)
                      Text(option.trailingText!, style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500))
                    else if (option.trailingIconPath != null)
                      SvgPicture.asset(
                        option.trailingIconPath!,
                        width: 18,
                        height: 18,
                        colorFilter: ColorFilter.mode(context.isDarkMode ? AppColors.darkGrey : AppColors.grey, BlendMode.srcIn),
                      )
                    else if (option.showArrow)
                      Icon(Icons.arrow_forward_ios_rounded, size: 16, color: context.isDarkMode ? AppColors.darkGrey : AppColors.grey)
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
