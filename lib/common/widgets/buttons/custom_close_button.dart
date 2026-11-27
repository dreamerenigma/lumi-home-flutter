import 'package:ionicons/ionicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';
import '../../../utils/constants/app_colors.dart';

class CustomCloseButton extends StatefulWidget {
  final Color iconColor;
  final Color hoverColor;
  final Color highlightColor;

  const CustomCloseButton({
    super.key,
    required this.iconColor,
    required this.hoverColor,
    required this.highlightColor,
  });

  @override
  CustomCloseButtonState createState() => CustomCloseButtonState();
}

class CustomCloseButtonState extends State<CustomCloseButton> {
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

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: () => window.close(),
          mouseCursor: SystemMouseCursors.basic,
          splashColor: AppColors.transparent,
          highlightColor: widget.highlightColor,
          hoverColor: widget.hoverColor,
          child: Padding(
            padding: const EdgeInsets.only(left: 14, right: 14, top: 8, bottom: 10),
            child: Icon(
              Ionicons.closeOutline,
              size: 21,
              color: isHovered ? AppColors.white : (isWindowActive ? widget.iconColor : AppColors.darkGrey),
            ),
          ),
        ),
      ),
    );
  }
}