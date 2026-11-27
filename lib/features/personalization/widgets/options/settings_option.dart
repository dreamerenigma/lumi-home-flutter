import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../common/widgets/switches/custom_switch.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';

class SettingsOption {
  final String iconPath;
  final String title;
  final String? subtitle;
  final String? trailingIconPath;
  final String? trailingText;
  final bool showArrow;
  final bool hasSwitch;
  final bool switchValue;
  final Function(bool)? onSwitchChanged;
  final VoidCallback? onTap;

  SettingsOption({
    required this.iconPath,
    required this.title,
    this.subtitle,
    this.trailingIconPath,
    this.trailingText,
    this.showArrow = true,
    this.hasSwitch = false,
    this.switchValue = false,
    this.onSwitchChanged,
    this.onTap,
  });
}

class SettingsSection extends StatelessWidget {
  final List<SettingsOption> options;
  final BuildContext context;

  const SettingsSection({super.key, required this.options, required this.context});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: context.isDarkMode ? AppColors.softNight : AppColors.grey, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: List.generate(options.length * 2 - 1, (index) {
          final option = options[index ~/ 2];

          if (index.isOdd) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16), child: Divider(height: 1, color: AppColors.darkerGrey),
            );
          }

          
          return Material(
            color: AppColors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.only(
                topLeft: index == 0 ? const Radius.circular(12) : Radius.zero,
                topRight: index == 0 ? const Radius.circular(12) : Radius.zero,
                bottomLeft: index == options.length * 2 - 2 ? const Radius.circular(12) : Radius.zero,
                bottomRight: index == options.length * 2 - 2 ? const Radius.circular(12) : Radius.zero,
              ),
              highlightColor: context.isDarkMode ? AppColors.darkerGrey : AppColors.grey,
              splashColor: context.isDarkMode ? AppColors.darkerGrey : AppColors.grey,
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
                    SvgPicture.asset(option.iconPath, colorFilter: ColorFilter.mode(context.isDarkMode ? AppColors.white : AppColors.black, BlendMode.srcIn), width: 20, height: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(option.title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400)),
                            if (option.subtitle != null) ...[
                              const SizedBox(height: 2),
                              Text(option.subtitle!, style: TextStyle(fontSize: 15, color: AppColors.grey)),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (option.hasSwitch)
                      CustomSwitch(value: option.switchValue, onChanged: option.onSwitchChanged, switchWidth: 40, switchHeight: 24, thumbSize: 16, thumbPadding: 5)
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
                      Icon(Icons.arrow_forward_ios_rounded, color: context.isDarkMode ? AppColors.darkGrey : AppColors.grey, size: 18)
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
