import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';

class ProfileAvatar extends StatefulWidget {
  final String? imageUrl;
  final String userName;

  const ProfileAvatar({
    super.key,
    required this.imageUrl,
    required this.userName,
  });

  @override
  State<ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<ProfileAvatar> {
  bool _isHovered = false;
  bool _isPressed = false;

  bool get _showOverlay => _isHovered || _isPressed;

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty).toList();

    if (parts.isEmpty) return '?';

    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final hasAvatar = widget.imageUrl != null && widget.imageUrl!.isNotEmpty;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Listener(
        onPointerDown: (_) {
          setState(() => _isPressed = true);
        },
        onPointerUp: (_) {
          setState(() => _isPressed = false);
        },
        onPointerCancel: (_) {
          setState(() => _isPressed = false);
        },
        child: SizedBox(
          width: 112,
          height: 112,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircleAvatar(
                radius: 56,
                backgroundColor: AppColors.greenDark,
                backgroundImage: hasAvatar ? NetworkImage(widget.imageUrl!) : null,
                child: !hasAvatar
                  ? Text(_getInitials(widget.userName), style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeGl, fontWeight: FontWeight.w600))
                  : null,
              ),
              IgnorePointer(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 180),
                  opacity: _showOverlay ? 1 : 0,
                  child: Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.5), shape: BoxShape.circle),
                    child: const Icon(Icons.camera_alt_outlined, color: AppColors.white, size: 30),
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
