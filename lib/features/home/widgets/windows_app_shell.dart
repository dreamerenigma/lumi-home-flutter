import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'home_appbar_windows.dart';

class WindowsAppShell extends StatefulWidget {
  final Widget child;
  final bool showAppBar;
  final bool? isMenuOpen;
  final VoidCallback? onMenuToggle;

  const WindowsAppShell({
    super.key,
    required this.child,
    this.showAppBar = true,
    this.isMenuOpen,
    this.onMenuToggle,
  });

  @override
  State<WindowsAppShell> createState() => _WindowsAppShellState();
}

class _WindowsAppShellState extends State<WindowsAppShell> {
  final GlobalKey _appBarKey = GlobalKey();
  double appBarHeight = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureAppBar();
    });
  }

  void _measureAppBar() {
    final ctx = _appBarKey.currentContext;
    if (ctx == null) return;

    final box = ctx.findRenderObject() as RenderBox?;

    if (box != null && mounted) {
      setState(() {
        appBarHeight = box.size.height;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Padding(padding: EdgeInsets.only(top: appBarHeight), child: widget.child),

          if (defaultTargetPlatform == TargetPlatform.windows && widget.showAppBar)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: HomeAppBarWindows(),
            ),
        ],
      ),
    );
  }
}

