import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart' as wm;

class WindowManager {
  static const _keyX = 'window_x';
  static const _keyY = 'window_y';
  static const _keyWidth = 'window_width';
  static const _keyHeight = 'window_height';
  static wm.ListenerId? _listenerId;

  static Future<void> initWindow() async {
    final prefs = await SharedPreferences.getInstance();

    final window = wm.WindowManager.instance.getCurrent();

    if (window == null) {
      throw StateError('Native window is not initialized');
    }

    final x = prefs.getDouble(_keyX);
    final y = prefs.getDouble(_keyY);
    final width = prefs.getDouble(_keyWidth);
    final height = prefs.getDouble(_keyHeight);

    if (width != null && height != null) {
      window.setSize(Size(width, height).toNative(), false);
    }

    if (x != null && y != null) {
      window.position = Offset(x, y).toNative();
    } else {
      window.center();
    }

    window.isVisibleInTaskbar = true;

    _listenerId = window.addListener((event) {
      switch (event) {
        case wm.WindowMovedEvent():
        case wm.WindowResizedEvent():
          _saveWindowBounds(window);
        default:
          break;
      }
    });

    window.show();
    window.focus();
  }

  static Future<void> _saveWindowBounds(wm.Window window) async {
    if (window.isMaximized || window.isMinimized) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final bounds = window.bounds.toRect();

    await prefs.setDouble(_keyX, bounds.left);
    await prefs.setDouble(_keyY, bounds.top);
    await prefs.setDouble(_keyWidth, bounds.width);
    await prefs.setDouble(_keyHeight, bounds.height);
  }
}
