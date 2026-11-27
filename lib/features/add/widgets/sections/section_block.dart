import 'package:material_ui/material_ui.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../utils/constants/app_colors.dart';

class SectionBlock extends StatelessWidget {
  final String title;
  final Widget? subtitle;
  final List<Widget> children;

  const SectionBlock({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: 17, fontWeight: FontWeight.w400)),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            subtitle!,
          ],
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}
