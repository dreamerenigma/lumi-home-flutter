import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';

class CareToolCard extends StatefulWidget {
  final String icon;
  final String title;
  final String description;
  final VoidCallback onPressed;

  const CareToolCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.onPressed,
  });

  @override
  State<CareToolCard> createState() => _CareToolCardState();
}

class _CareToolCardState extends State<CareToolCard> {
  double _cardScale = 1.0;
  double _buttonScale = 1.0;
  bool _isButtonPressed = false;

  void _onPointerDown(PointerDownEvent event) {
    final box = context.findRenderObject() as RenderBox;
    final localPosition = box.globalToLocal(event.position);
    final buttonRect = Rect.fromLTWH(box.size.width - 14 - 110, 0, 110, box.size.height);

    _isButtonPressed = buttonRect.contains(localPosition);

    if (!_isButtonPressed) {
      setState(() => _cardScale = 0.95);
    }
  }

  void _onPointerUp(PointerUpEvent event) {
    if (!_isButtonPressed) {
      setState(() => _cardScale = 1.0);
      widget.onPressed();
    }
  }

  void _onPointerCancel(PointerCancelEvent event) {
    setState(() {
      _cardScale = 1.0;
      _buttonScale = 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _onPointerDown,
      onPointerUp: _onPointerUp,
      onPointerCancel: _onPointerCancel,
      child: AnimatedScale(
        scale: _cardScale,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(widget.icon, width: 26, height: 26, fit: BoxFit.contain),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w600, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      widget.description,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTapDown: (_) {
                  setState(() => _buttonScale = 0.95);
                },
                onTapUp: (_) {
                  setState(() => _buttonScale = 1.0);
                  widget.onPressed();
                },
                onTapCancel: () {
                  setState(() => _buttonScale = 1.0);
                },
                child: AnimatedScale(
                  scale: _buttonScale,
                  duration: const Duration(milliseconds: 100),
                  curve: Curves.easeOut,
                  child: ElevatedButton(
                    onPressed: widget.onPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.greenColorDark,
                      foregroundColor: AppColors.transparent,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                      side: BorderSide.none,
                    ),
                    child: Text('Проверить', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
