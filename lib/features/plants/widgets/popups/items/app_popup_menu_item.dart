import 'package:material_ui/material_ui.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../../utils/constants/app_colors.dart';
import '../../../../../utils/constants/app_sizes.dart';

class AppPopupMenuItem extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final Widget? icon;
  final Color? color;
  final double? fontSize;
  final Widget? trailing;
  final bool interactive;

  const AppPopupMenuItem({
    super.key,
    required this.text,
    this.onTap,
    this.icon,
    this.color,
    this.fontSize,
    this.trailing,
    this.interactive = true,
  });

  @override
  Widget build(BuildContext context) {
    final defaultColor = context.isDarkMode ? AppColors.white : AppColors.black;
    final itemColor = color ?? defaultColor;

    Widget content = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppSizes.inputFieldRadius)),
      child: Row(
        children: [
          if (icon != null) ...[
            IconTheme(data: IconThemeData(color: itemColor, size: 22), child: icon!),
            const SizedBox(width: 10),
          ],
          Expanded(child: Text(text, textAlign: TextAlign.left, style: TextStyle(color: itemColor, fontSize: fontSize ?? AppSizes.fontSizeMd, fontWeight: FontWeight.w400))),
          if (trailing != null) ...[
            trailing!,
          ],
        ],
      ),
    );

    if (!interactive) {
      return Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: content);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          splashFactory: NoSplash.splashFactory,
          borderRadius: BorderRadius.circular(AppSizes.inputFieldRadius),
          splashColor: context.isDarkMode ? AppColors.foregroundPrimaryDark.withAlpha((0.5 * 255).toInt()) : AppColors.grey,
          highlightColor: context.isDarkMode ? AppColors.foregroundPrimaryDark.withAlpha((0.5 * 255).toInt()) : AppColors.grey,
          hoverColor: context.isDarkMode ? AppColors.foregroundPrimaryDark.withAlpha((0.5 * 255).toInt()) : AppColors.grey,
          onTap: onTap,
          child: content,
        ),
      ),
    );
  }

  static PopupMenuDivider divider() => const PopupMenuDivider(height: 1, indent: 12, endIndent: 15);
}
