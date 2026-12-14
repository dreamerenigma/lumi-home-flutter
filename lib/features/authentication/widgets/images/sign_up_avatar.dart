import 'package:material_ui/material_ui.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';

class SignUpAvatar extends StatefulWidget {
  final VoidCallback? onTap;
  final ImageProvider? image;
  final ImageProvider? placeholder;
  final double size;

  const SignUpAvatar({
    super.key,
    this.onTap,
    this.image,
    this.placeholder,
    this.size = 112,
  });

  @override
  State<SignUpAvatar> createState() => _SignUpAvatarState();
}

class _SignUpAvatarState extends State<SignUpAvatar> {
  bool _isHovered = false;
  bool _isPressed = false;

  bool get _showOverlay => _isHovered || _isPressed;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Listener(
        onPointerDown: (_) => setState(() => _isPressed = true),
        onPointerUp: (_) => setState(() => _isPressed = false),
        onPointerCancel: (_) => setState(() => _isPressed = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.greenDark,
                    image: widget.image != null ? DecorationImage(image: widget.image!, fit: BoxFit.cover) : null,
                  ),
                  child: widget.image == null
                    ? widget.placeholder != null
                      ? ClipOval(child: Image(image: widget.placeholder!, width: widget.size, height: widget.size, fit: BoxFit.cover))
                      : Icon(Icons.person_outline_rounded, color: AppColors.white, size: widget.size * 0.45)
                    : null,
                ),
                IgnorePointer(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 180),
                    opacity: _showOverlay ? 1 : 0,
                    child: Container(
                      width: widget.size,
                      height: widget.size,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.black.withValues(alpha: 0.45)),
                      child: Icon(Icons.camera_alt_outlined, color: AppColors.white, size: widget.size * 0.3),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
