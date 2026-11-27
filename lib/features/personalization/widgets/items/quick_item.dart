import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import '../../../../utils/constants/app_colors.dart';

class QuickItem extends StatefulWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  const QuickItem({super.key, required this.icon, required this.title, this.onTap});

  @override
  State<QuickItem> createState() => _QuickItemState();
}

class _QuickItemState extends State<QuickItem> {
  bool isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => isPressed = true),
      onTapUp: (_) => setState(() => isPressed = false),
      onTapCancel: () => setState(() => isPressed = false),
      child: AnimatedScale(
        scale: isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: isPressed ? AppColors.grey.withAlpha((0.3 * 255).toInt()) : AppColors.grey.withAlpha((0.15 * 255).toInt())),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, size: 26, color: isPressed ? context.isDarkMode ? AppColors.white : AppColors.black : null),
              const SizedBox(height: 6),
              Text(widget.title, style: TextStyle(color: isPressed ? context.isDarkMode ? AppColors.white : AppColors.black : null)),
            ],
          ),
        ),
      ),
    );
  }
}
