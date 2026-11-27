import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:window_manager/window_manager.dart' as wm;
import '../../../generated/l10n/l10n.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../common/widgets/buttons/custom_close_button.dart';
import '../../../common/widgets/buttons/custom_maximize_restore_button.dart';
import '../../../common/widgets/buttons/custom_minimize_button.dart';

class WindowTitleBar extends StatefulWidget {
  final OverlayEntry overlayEntry;
  final ValueNotifier<String?> currentRouteNotifier;

  const WindowTitleBar({
    super.key,
    required this.overlayEntry,
    required this.currentRouteNotifier,
  });

  @override
  State<WindowTitleBar> createState() => _WindowTitleBarState();
}

class _WindowTitleBarState extends State<WindowTitleBar> {
  late final OverlayEntry overlayEntry;

  final ValueNotifier<bool> isMaximizedNotifier = ValueNotifier(false);

  wm.Window? _window;
  wm.ListenerId? _listenerId;

  bool isOverlayOpen = true;

  bool get _isDesktop =>
      Platform.isWindows || Platform.isMacOS || Platform.isLinux;

  @override
  void initState() {
    super.initState();

    overlayEntry = widget.overlayEntry;

    if (_isDesktop) {
      _initWindowManager();
    }
  }

  @override
  void dispose() {
    final window = _window;
    final listenerId = _listenerId;

    if (window != null && listenerId != null) {
      window.removeListener(listenerId);
    }

    isMaximizedNotifier.dispose();

    super.dispose();
  }

  void _initWindowManager() {
    final window = wm.WindowManager.instance.getCurrent();

    if (window == null) {
      debugPrint('WindowTitleBar: current window is not available');
      return;
    }

    _window = window;
    isMaximizedNotifier.value = window.isMaximized;

    _listenerId = window.addListener((event) {
      if (event is wm.WindowMaximizedEvent || event is wm.WindowRestoredEvent) {
        _updateMaximizedState();
      }
    });
  }

  void _updateMaximizedState() {
    final window = _window;

    if (window == null) return;

    isMaximizedNotifier.value = window.isMaximized;
  }

  void toggleWindow() {
    final window = _window;

    if (window == null) return;

    if (window.isMaximized) {
      window.restore();
    } else {
      window.maximize();
    }

    _updateMaximizedState();
  }

  void closeSettingsDialog() {
    if (overlayEntry.mounted) {
      overlayEntry.remove();
      isOverlayOpen = false;
    }
  }

  void showSystemMenu(Offset position) {
    final window = _window;

    if (window == null || !wm.Window.isSystemMenuSupported()) {
      return;
    }

    window.showSystemMenu(position.toNative());
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = _isDesktop;

    return Container(
      height: 42,
      color: isDesktop ? (context.isDarkMode ? AppColors.dark : AppColors.grey.withAlpha((0.7 * 255).toInt())) : AppColors.transparent,
      child: isDesktop ? _buildDesktopTitleBar(context) : const SizedBox.shrink(),
    );
  }

  Widget _buildDesktopTitleBar(BuildContext context) {
    return Row(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 10, top: 4, bottom: 2),
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onDoubleTap: toggleWindow,
            onSecondaryTapDown: (details) {
              showSystemMenu(details.globalPosition);
            },
            child: Row(
              children: [
                Image.asset(AppImages.appLogo, width: 21, height: 21),
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    S.of(context).appName,
                    style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: 13, fontWeight: FontWeight.w400),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onPanStart: (_) {
              _window?.startDragging();
            },
            onDoubleTap: toggleWindow,
            onSecondaryTapDown: (details) {
              showSystemMenu(details.globalPosition);
            },
            child: const SizedBox.expand(),
          ),
        ),
        WindowButtons(isMaximizedNotifier: isMaximizedNotifier),
      ],
    );
  }
}

class WindowButtons extends StatelessWidget {
  final ValueNotifier<bool> isMaximizedNotifier;

  const WindowButtons({
    super.key,
    required this.isMaximizedNotifier,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = context.isDarkMode ? AppColors.white : AppColors.black;
    final hoverColor = AppColors.darkerGrey.withAlpha(77);
    final highlightColor = AppColors.darkerGrey.withAlpha(153);
    final closeHoverColor = context.isDarkMode ? AppColors.red : AppColors.ascentRed;

    return Row(
      children: [
        CustomMinimizeButton(iconColor: iconColor, hoverColor: hoverColor, highlightColor: highlightColor),
        CustomMaximizeRestoreButton(isMaximizedNotifier: isMaximizedNotifier, iconColor: iconColor, hoverColor: hoverColor, highlightColor: highlightColor),
        CustomCloseButton(iconColor: iconColor, hoverColor: closeHoverColor, highlightColor: AppColors.ascentRed),
      ],
    );
  }
}
