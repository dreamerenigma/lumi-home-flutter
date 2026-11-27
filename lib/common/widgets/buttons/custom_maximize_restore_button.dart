import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:window_manager/window_manager.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_vectors.dart';

class CustomMaximizeRestoreButton extends StatefulWidget {
  final ValueNotifier<bool> isMaximizedNotifier;
  final Color iconColor;
  final Color hoverColor;
  final Color highlightColor;

  const CustomMaximizeRestoreButton({
    super.key,
    required this.isMaximizedNotifier,
    required this.iconColor,
    required this.hoverColor,
    required this.highlightColor,
  });

  @override
  CustomMaximizeRestoreButtonState createState() => CustomMaximizeRestoreButtonState();
}

class CustomMaximizeRestoreButtonState extends State<CustomMaximizeRestoreButton> {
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

  Future<void> _toggleMaximize() async {
    if (window.isMaximized) {
      window.restore();
      widget.isMaximizedNotifier.value = false;
    } else {
      window.maximize();
      widget.isMaximizedNotifier.value = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: widget.isMaximizedNotifier,
      builder: (context, isMaximized, _) {
        final iconColor = isHovered ? AppColors.white : (isWindowActive ? widget.iconColor : AppColors.darkGrey);

        return MouseRegion(
          onEnter: (_) => setState(() => isHovered = true),
          onExit: (_) => setState(() => isHovered = false),
          child: Material(
            color: AppColors.transparent,
            child: InkWell(
              onTap: _toggleMaximize,
              mouseCursor: SystemMouseCursors.basic,
              splashColor: AppColors.transparent,
              highlightColor: widget.highlightColor,
              hoverColor: widget.hoverColor,
              child: isMaximized
                ? Padding(
                    padding: const EdgeInsets.only(left: 18, right: 18, top: 11, bottom: 8),
                    child: SvgPicture.asset(AppVectors.maximize, width: 12, height: 12, colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn)),
                  )
                : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  child: Icon(FluentIcons.maximize_48_filled, size: 14, color: iconColor),
                ),
            ),
          ),
        );
      },
    );
  }
}
