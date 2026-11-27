import 'dart:io';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:window_manager/window_manager.dart' as wm;

void setupWindow() {
  if (kIsWeb || !Platform.isWindows) return;

  final window = wm.WindowManager.instance.getCurrent();

  if (window == null) {
    throw StateError('Native window is not initialized');
  }

  window.minimumSize = const Size(500, 500).toNative();
  window.setSize(const Size(800, 600).toNative(), false);
  window.center();
  window.show();
}
