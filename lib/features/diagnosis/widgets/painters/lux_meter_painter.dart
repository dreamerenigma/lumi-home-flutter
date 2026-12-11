import 'dart:math' as math;
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class LuxMeterPainter extends CustomPainter {
  final double value;
  final double maxValue;

  const LuxMeterPainter({
    required this.value,
    required this.maxValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 5.0;
    const startAngle = math.pi;
    const sweepAngle = math.pi;

    final radius = math.min((size.width - strokeWidth) / 2, size.height - strokeWidth);
    final center = Offset(size.width / 2, size.height - strokeWidth / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final backgroundPaint = Paint()..color = AppColors.greenCardDark..style = PaintingStyle.stroke..strokeWidth = strokeWidth..strokeCap = StrokeCap.round;
    final progressPaint = Paint()..color = AppColors.yellow..style = PaintingStyle.stroke..strokeWidth = strokeWidth..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepAngle, false, backgroundPaint);

    final progress = maxValue <= 0 ? 0.0 : (value / maxValue).clamp(0.0, 1.0);

    if (progress > 0) {
      canvas.drawArc(rect, startAngle, sweepAngle * progress, false, progressPaint);
    }
  }

  @override
  bool shouldRepaint(covariant LuxMeterPainter oldDelegate) {
    return oldDelegate.value != value || oldDelegate.maxValue != maxValue;
  }
}
