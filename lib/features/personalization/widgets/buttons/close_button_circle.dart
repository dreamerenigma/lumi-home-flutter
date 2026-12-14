import 'package:material_ui/material_ui.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../utils/constants/app_colors.dart';

class CloseButtonCircle extends StatefulWidget {
  final VoidCallback onTap;

  const CloseButtonCircle({
    super.key,
    required this.onTap,
  });

  @override
  State<CloseButtonCircle> createState() => _CloseButtonCircleState();
}

class _CloseButtonCircleState extends State<CloseButtonCircle> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    Color backgroundColor = _isPressed ? (context.isDarkMode ? AppColors.darkGrey : AppColors.grey) : (context.isDarkMode ? AppColors.backgroundGreenDark : AppColors.grey);

    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: Container(decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
        padding: const EdgeInsets.all(6),
        child: const Icon(Icons.close_rounded, size: 20, color: AppColors.iconGrey),
      ),
    );
  }
}
