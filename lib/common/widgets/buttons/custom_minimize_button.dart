import 'package:material_ui/material_ui.dart';
import 'package:ionicons/ionicons.dart';
import 'package:window_manager/window_manager.dart';
import '../../../utils/constants/app_colors.dart';

class CustomMinimizeButton extends StatefulWidget {
  final Color iconColor;
  final Color hoverColor;
  final Color highlightColor;

  const CustomMinimizeButton({
    super.key,
    required this.iconColor,
    required this.hoverColor,
    required this.highlightColor,
  });

  @override
  CustomMinimizeButtonState createState() => CustomMinimizeButtonState();
}

class CustomMinimizeButtonState extends State<CustomMinimizeButton> {
  late final Window window;
  late final ListenerId _listenerId;
  bool isWindowActive = true;
  bool isHovered = false;

  @override
  void initState() {
    super.initState();
    window = WindowManager.instance.getCurrent()!;
    isWindowActive = window.isFocused;
    _listenerId = window.addListener(_onWindowEvent);
  }

  @override
  void dispose() {
    window.removeListener(_listenerId);
    super.dispose();
  }

  void _onWindowEvent(WindowEvent event) {
    if (!mounted) return;

    switch (event) {
      case WindowFocusedEvent():
        setState(() => isWindowActive = true);
      case WindowBlurredEvent():
        setState(() => isWindowActive = false);
      default:
        break;
    }
  }

  Future<void> _minimizeWindow() async {
    window.minimize();
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = isHovered ? AppColors.white : (isWindowActive ? widget.iconColor : AppColors.darkGrey);

    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: _minimizeWindow,
          mouseCursor: SystemMouseCursors.basic,
          splashColor: AppColors.transparent,
          highlightColor: widget.highlightColor,
          hoverColor: widget.hoverColor,
          child: Padding(
            padding: const EdgeInsets.only(left: 18, right: 18, top: 11, bottom: 14),
            child: Icon(Ionicons.remove, size: 17, color: iconColor),
          ),
        ),
      ),
    );
  }
}
