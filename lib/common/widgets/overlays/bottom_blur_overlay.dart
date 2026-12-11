import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';

class BottomBlurOverlay extends StatelessWidget {
  final double height;
  final double sigmaX;
  final double sigmaY;
  final double backgroundOpacity;
  final Color backgroundColor;

  const BottomBlurOverlay({
    super.key,
    this.height = 40,
    this.sigmaX = 6,
    this.sigmaY = 6,
    this.backgroundOpacity = 0.85,
    this.backgroundColor = AppColors.backgroundGreenDark,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: height,
      child: IgnorePointer(
        child: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: sigmaX, sigmaY: sigmaY),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [backgroundColor.withValues(alpha: 0), backgroundColor.withValues(alpha: backgroundOpacity)],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
