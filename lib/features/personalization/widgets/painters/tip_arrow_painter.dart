import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class TipArrowPainter extends CustomPainter {
  final double startFactor;
  final double endFactor;

  const TipArrowPainter({
    this.startFactor = 0.25,
    this.endFactor = 0.75,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;

    final startX = size.width * startFactor;
    final endX = size.width * endFactor;

    const arrowHeadLength = 22.0;
    const arrowHalfHeight = 13.0;

    final arrowPaint = Paint()..color = AppColors.amber..strokeWidth = 6..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(startX, centerY), Offset(endX - arrowHeadLength * 0.6, centerY), arrowPaint);

    final arrowPath = Path()..moveTo(endX, centerY)..lineTo(endX - arrowHeadLength, centerY - arrowHalfHeight)..lineTo(endX - arrowHeadLength, centerY + arrowHalfHeight)..close();

    canvas.drawPath(arrowPath.shift(const Offset(0, 2)), Paint()..color = Colors.black.withValues(alpha: 0.25));
    canvas.drawPath(arrowPath, Paint()..color = AppColors.amber..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant TipArrowPainter oldDelegate) {
    return oldDelegate.startFactor != startFactor || oldDelegate.endFactor != endFactor;
  }
}