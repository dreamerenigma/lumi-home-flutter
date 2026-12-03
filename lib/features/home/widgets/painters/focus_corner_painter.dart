import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class FocusCornerPainter extends CustomPainter {
  final bool top;
  final bool bottom;
  final bool left;
  final bool right;
  final Color color;
  final double strokeWidth;

  FocusCornerPainter({
    this.top = false,
    this.bottom = false,
    this.left = false,
    this.right = false,
    this.color = AppColors.white,
    this.strokeWidth = 7,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..strokeWidth = strokeWidth..strokeCap = StrokeCap.round..style = PaintingStyle.stroke;
    final path = Path();

    if (top && left) {
      path..moveTo(0, size.height)..lineTo(0, 14)..quadraticBezierTo(0, 0, 14, 0)..lineTo(size.width, 0);
    } else if (top && right) {
      path..moveTo(0, 0)..lineTo(size.width - 14, 0)..quadraticBezierTo(size.width, 0, size.width, 14)..lineTo(size.width, size.height);
    } else if (bottom && left) {
      path..moveTo(0, 0)..lineTo(0, size.height - 14)..quadraticBezierTo(0, size.height, 14, size.height)..lineTo(size.width, size.height);
    } else if (bottom && right) {
      path..moveTo(size.width, 0)..lineTo(size.width, size.height - 14)..quadraticBezierTo(size.width, size.height, size.width - 14, size.height)..lineTo(0, size.height);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant FocusCornerPainter oldDelegate) {
    return top != oldDelegate.top || bottom != oldDelegate.bottom || left != oldDelegate.left || right != oldDelegate.right;
  }
}
