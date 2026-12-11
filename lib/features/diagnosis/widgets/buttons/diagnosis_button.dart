import 'package:material_ui/material_ui.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';

class DiagnosisButton extends StatefulWidget {
  final String title;
  final VoidCallback onPressed;

  const DiagnosisButton({
    super.key,
    required this.title,
    required this.onPressed,
  });

  @override
  State<DiagnosisButton> createState() => _DiagnosisButtonState();
}

class _DiagnosisButtonState extends State<DiagnosisButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.96 : 1.0,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      child: Material(
        color: AppColors.yellowDark,
        borderRadius: BorderRadius.circular(40),
        child: InkWell(
          splashFactory: NoSplash.splashFactory,
          splashColor: AppColors.transparent,
          highlightColor: AppColors.transparent,
          onTap: widget.onPressed,
          onHighlightChanged: (value) {
            setState(() => _isPressed = value);
          },
          borderRadius: BorderRadius.circular(40),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.camera_alt, size: 21, color: AppColors.white),
                const SizedBox(width: 8),
                Text(widget.title, style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400,color: AppColors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
