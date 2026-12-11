import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/utils/platforms/platform_utils.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_sizes.dart';

class CustomRadioButton extends StatefulWidget {
  final String title;
  final String? subtitle;
  final String imagePath;
  final String value;
  final String? groupValue;
  final ValueChanged<String?> onChanged;
  final EdgeInsetsGeometry padding;
  final double? fontSize;
  final bool showVerticalMargin;
  final double radioTextSpacing;
  final bool radioOnly;
  final double radioSize;
  final double radioIndicatorSize;
  final double radioDotSize;
  final Color? radioSelectedColor;

  const CustomRadioButton({
    super.key,
    required this.title,
    required this.imagePath,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.padding = const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
    this.fontSize,
    this.subtitle,
    this.showVerticalMargin = true,
    this.radioTextSpacing = 14,
    this.radioOnly = false,
    this.radioIndicatorSize = 20,
    this.radioSize = 40,
    this.radioDotSize = 11,
    this.radioSelectedColor,
  });

  @override
  State<CustomRadioButton> createState() => _CustomRadioButtonState();
}

class _CustomRadioButtonState extends State<CustomRadioButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bool isSelected = widget.value == widget.groupValue;
    final double textSize = widget.fontSize ?? (isWebOrWindows ? 15 : AppSizes.fontSizeMd);

    if (widget.radioOnly) {
      final selectedColor = widget.radioSelectedColor ?? AppColors.greenColor;

      return Material(
        color: AppColors.transparent,
        child: InkWell(
          splashFactory: NoSplash.splashFactory,
          splashColor: context.isDarkMode ? AppColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : AppColors.grey,
          highlightColor: context.isDarkMode ? AppColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : AppColors.grey,
          hoverColor: context.isDarkMode ? AppColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : AppColors.grey,
          onTap: () => widget.onChanged(widget.value),
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: widget.radioSize,
            height: widget.radioSize,
            child: Center(
              child: Container(
                width: widget.radioIndicatorSize,
                height: widget.radioIndicatorSize,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: isSelected ? selectedColor : AppColors.darkGrey, width: 1.5)),
                child: Center(
                  child: Container(width: widget.radioDotSize, height: widget.radioDotSize, decoration: BoxDecoration(shape: BoxShape.circle, color: isSelected ? selectedColor: AppColors.transparent)),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        splashColor: context.isDarkMode ? AppColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : AppColors.grey,
        highlightColor: context.isDarkMode ? AppColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : AppColors.grey,
        hoverColor: context.isDarkMode ? AppColors.darkerGrey.withAlpha((0.15 * 255).toInt()) : AppColors.grey,
        onTap: () => widget.onChanged(widget.value),
        child: Container(
          margin: widget.showVerticalMargin ? const EdgeInsets.symmetric(vertical: 5) : EdgeInsets.zero,
          padding: widget.padding,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: MouseRegion(
                  onEnter: (_) => setState(() => _isHovered = true),
                  onExit: (_) => setState(() => _isHovered = false),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: widget.subtitle != null && widget.subtitle!.isNotEmpty ? 16 : 0),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(color: _isHovered ? AppColors.steelGrey.withAlpha((0.3 * 255).toInt()) : AppColors.transparent, shape: BoxShape.circle),
                          child: Container(
                            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: isSelected ? AppColors.greenColor : AppColors.darkGrey, width: 1.5)),
                            child: Center(
                              child: Container(
                                width: 11,
                                height: 11,
                                decoration: BoxDecoration(shape: BoxShape.circle, color: isSelected ? AppColors.greenColor : AppColors.transparent),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: widget.radioTextSpacing),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.title, style: TextStyle(color: AppColors.white, fontSize: textSize, fontWeight: FontWeight.w400, overflow: TextOverflow.ellipsis), maxLines: 1),
                            if (widget.subtitle != null && widget.subtitle!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                widget.subtitle!,
                                style: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (widget.imagePath.isNotEmpty)
                ClipRRect(borderRadius: BorderRadius.circular(3), child: SvgPicture.asset(widget.imagePath, width: 25, height: 25)),
            ],
          ),
        ),
      ),
    );
  }
}
