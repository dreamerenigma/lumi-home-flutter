import 'dart:developer';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lumi_home/core/enum/recognize_mode_type.dart';
import 'package:lumi_home/features/home/widgets/clippers/zoom_track_clipper.dart';
import 'package:lumi_home/features/home/widgets/painters/focus_corner_painter.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';

class RecognizeScreen extends StatefulWidget {
  final RecognizeModeType mode;

  const RecognizeScreen({
    super.key,
    this.mode = RecognizeModeType.recognition,
  });

  @override
  State<RecognizeScreen> createState() => _RecognizeScreenState();
}

class _RecognizeScreenState extends State<RecognizeScreen> {
  CameraController? cameraController;
  bool isZooming = false;
  bool isFlashOn = false;
  bool is360Mode = false;
  bool isFrontCamera = false;
  bool isCameraInitialized = false;
  double minZoomLevel = 1.0;
  double maxZoomLevel = 1.0;
  double currentZoomLevel = 1.0;
  double scaleStartZoom = 1.0;
  List<CameraDescription> cameras = [];

  double get zoomProgress {
    if (maxZoomLevel <= minZoomLevel) return 0.0;

    return ((currentZoomLevel - minZoomLevel) / (maxZoomLevel - minZoomLevel)).clamp(0.0, 1.0);
  }

  bool get isDiagnosisMode => widget.mode == RecognizeModeType.diagnosis;
  bool get showReadyLabel => isDiagnosisMode || is360Mode;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      cameras = await availableCameras();

      if (cameras.isEmpty) return;

      final backCamera = cameras.firstWhere((camera) => camera.lensDirection == CameraLensDirection.back, orElse: () => cameras.first);

      await _startCamera(backCamera);
    } catch (e) {
      debugPrint('Camera initialization error: $e');
    }
  }

  Future<void> _startCamera(CameraDescription camera) async {
    final oldController = cameraController;
    final newController = CameraController(camera, ResolutionPreset.high, enableAudio: false);

    cameraController = newController;
    isCameraInitialized = false;

    if (mounted) setState(() {});

    await oldController?.dispose();

    try {
      await newController.initialize();

      if (!mounted || cameraController != newController) return;

      final minZoom = await newController.getMinZoomLevel();
      final maxZoom = await newController.getMaxZoomLevel();

      if (!mounted || cameraController != newController) return;

      await newController.setZoomLevel(minZoom);

      if (!mounted || cameraController != newController) return;

      setState(() {
        minZoomLevel = minZoom;
        maxZoomLevel = maxZoom;
        currentZoomLevel = minZoom;
        isCameraInitialized = true;
        isFrontCamera = camera.lensDirection == CameraLensDirection.front;
      });
    } catch (e) {
      debugPrint('Camera start error: $e');
    }
  }

  Future<void> _toggleFlash() async {
    final controller = cameraController;

    if (controller == null || !controller.value.isInitialized || isFrontCamera) {
      return;
    }

    final newValue = !isFlashOn;

    try {
      await controller.setFlashMode(newValue ? FlashMode.torch : FlashMode.off);

      if (!mounted) return;

      setState(() {
        isFlashOn = newValue;
      });
    } catch (e) {
      debugPrint('Flash error: $e');
    }
  }

  Future<void> _switchCamera() async {
    if (cameras.length < 2) return;

    final newDirection = isFrontCamera ? CameraLensDirection.back : CameraLensDirection.front;
    final newCamera = cameras.firstWhere((camera) => camera.lensDirection == newDirection);

    if (isFlashOn) {
      try {
        await cameraController?.setFlashMode(FlashMode.off);
      } catch (_) {}

      isFlashOn = false;
    }

    await _startCamera(newCamera);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);

    if (image == null || !mounted) return;

    debugPrint('Selected image: ${image.path}');
  }

  Future<void> _takePicture() async {
    final controller = cameraController;

    if (controller == null || !controller.value.isInitialized || controller.value.isTakingPicture) {
      return;
    }

    try {
      final image = await controller.takePicture();

      if (!mounted) return;

      debugPrint('Captured image: ${image.path}');
    } catch (e) {
      debugPrint('Capture error: $e');
    }
  }

  Future<void> _setZoom(double value) async {
    final controller = cameraController;

    if (controller == null || !controller.value.isInitialized || isZooming) {
      return;
    }

    final zoom = value.clamp(minZoomLevel, maxZoomLevel).toDouble();

    if ((zoom - currentZoomLevel).abs() < 0.01) return;

    setState(() {
      currentZoomLevel = zoom;
    });

    isZooming = true;

    try {
      await controller.setZoomLevel(zoom);
    } catch (e) {
      log('Zoom error: $e');
    } finally {
      isZooming = false;
    }
  }

  void _onScaleStart(ScaleStartDetails details) {
    scaleStartZoom = currentZoomLevel;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (details.pointerCount < 2) return;

    final newZoom = scaleStartZoom * details.scale;

    _setZoom(newZoom);
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Распознавание растения'),
        content: const Text('Расположите растение по центру кадра. ''Постарайтесь обеспечить хорошее освещение ''и чтобы листья были хорошо видны.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Понятно')),
        ],
      ),
    );
  }

  @override
  void dispose() {
    cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.black,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.black,
        body: Stack(
          children: [
            Positioned.fill(
              child: isCameraInitialized && cameraController != null
                ? GestureDetector(onScaleStart: _onScaleStart, onScaleUpdate: _onScaleUpdate, child: CameraPreview(cameraController!))
                : const Center(child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2),
              ),
            ),
            Positioned(top: MediaQuery.of(context).padding.top, left: 0, right: 0, child: _buildHeader()),
            Positioned.fill(
              child: Column(
                children: [
                  const SizedBox(height: 200),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 450),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(opacity: animation, child: ScaleTransition(scale: Tween<double>(begin: 0.88, end: 1.0).animate(animation), child: child));
                    },
                    child: _buildFocusGuide(
                      key: ValueKey(is360Mode),
                      text: isDiagnosisMode
                        ? 'Сделайте фото растения в полный рост'
                        : is360Mode
                          ? 'Сфотографируйте растение целиком с фронтальной стороны'
                          : 'Убедитесь, что растение находится в центре кадра',
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(height: 300),
                ],
              ),
            ),
            Positioned(left: 0, right: 0, bottom: 0, child: _buildBottomPanel()),
            Positioned(
              left: 0,
              right: 0,
              bottom: 230,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(opacity: animation, child: SlideTransition(position: Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(animation), child: child));
                  },
                  child: is360Mode ? _build360Frames() : const SizedBox.shrink(),
                ),
              ),
            ),
            Positioned(
              right: 6,
              bottom: 250,
              child: AnimatedOpacity(
                opacity: isCameraInitialized && maxZoomLevel > minZoomLevel ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 250),
                child: _buildZoomSlider(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          _buildHeaderButton(icon: Icons.close_rounded, onTap: () => Navigator.pop(context)),
          const Spacer(),
          _buildHeaderButton(icon: Icons.help_outline_rounded, onTap: _showHelp),
          const SizedBox(width: 8),
          _buildHeaderButton(icon: isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded, onTap: _toggleFlash, isActive: isFlashOn),
          const SizedBox(width: 8),
          _buildHeaderButton(icon: Icons.cameraswitch_rounded, onTap: _switchCamera),
        ],
      ),
    );
  }

  Widget _buildHeaderButton({required IconData icon, required VoidCallback onTap, bool isActive = false}) {
    return Material(
      color: isActive ? AppColors.yellow : AppColors.black.withAlpha(100),
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: SizedBox(width: 42, height: 42, child: Icon(icon, size: 25, color: AppColors.white)),
      ),
    );
  }

  Widget _buildFocusGuide({required Key key, required String text}) {
    return Padding(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: SizedBox(
        width: 250,
        height: 250,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(top: 0, left: 0, child: _buildFocusCorner(top: true, left: true)),
            Positioned(top: 0, right: 0, child: _buildFocusCorner(top: true, right: true)),
            Positioned(bottom: 0, left: 0, child: _buildFocusCorner(bottom: true, left: true)),
            Positioned(bottom: 0, right: 0, child: _buildFocusCorner(bottom: true, right: true)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                  shadows: [Shadow(color: AppColors.black.withAlpha(150), blurRadius: 8)],
                ),
                maxLines: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFocusCorner({bool top = false, bool bottom = false, bool left = false, bool right = false}) {
    return CustomPaint(
      size: const Size(40, 40),
      painter: FocusCornerPainter(top: top, bottom: bottom, left: left, right: right),
    );
  }

  Widget _buildBottomPanel() {
    return Container(
      height: 210,
      padding: const EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 20),
      decoration: const BoxDecoration(color: AppColors.nightGrey),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isDiagnosisMode)
              Row(
                children: [
                  _buildModeButton(
                    title: 'Распознать',
                    isSelected: !is360Mode,
                    onTap: () {
                      setState(() {
                        is360Mode = false;
                      });
                    },
                  ),
                  const SizedBox(width: 22),
                  _buildModeButton(
                    title: 'Определить 360',
                    isSelected: is360Mode,
                    onTap: () {
                      setState(() {
                        is360Mode = true;
                      });
                    },
                  ),
                ],
              ),
            const Spacer(),
            SizedBox(
              height: 80,
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: SizedBox(width: 52, height: 52, child: Icon(Icons.image_outlined, size: 34, color: AppColors.white)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 25),
                  _buildCaptureButton(),
                  const SizedBox(width: 25),
                  Expanded(child: Align(alignment: Alignment.centerLeft, child: showReadyLabel ? _buildReadyLabel() : const SizedBox(width: 90))),
                ],
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget _buildModeButton({required String title, required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: isSelected ? AppColors.blueGreen : AppColors.borderPrimary,
              fontSize: 15,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCaptureButton() {
    return GestureDetector(
      onTap: _takePicture,
      child: Container(
        width: 80,
        height: 80,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.blueGreen, width: 3),
          boxShadow: [
            BoxShadow(color: AppColors.blueGreen.withAlpha(90), blurRadius: 12, spreadRadius: 0.5, offset: const Offset(0, 12)),
          ],
        ),
        child: Container(decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.blueGreen)),
      ),
    );
  }

  Widget _buildReadyLabel() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: const BoxDecoration(color: AppColors.youngNight, borderRadius: BorderRadius.horizontal(left: Radius.circular(30), right: Radius.circular(30))),
      child: Text('Готовый', style: TextStyle(color: AppColors.darkerGrey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
    );
  }

  Widget _build360Frames() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) => Container(
        width: 55,
        height: 55,
        margin: EdgeInsets.only(right: index == 2 ? 0 : 12),
        decoration: BoxDecoration(color: AppColors.black.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.grey, width: 1)),
      )),
    );
  }

  Widget _buildZoomSlider() {
    const sliderHeight = 130.0;
    const trackHeight = 100.0;
    const trackWidth = 13.0;
    const thumbSize = 23.0;

    return SizedBox(
      width: 48,
      height: sliderHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final progress = zoomProgress;
          final thumbCenterY = 12 + (1 - progress) * trackHeight;
          final thumbTop = thumbCenterY - thumbSize / 2;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragStart: (details) {
              final progress = (1 - ((details.localPosition.dy - 12) / trackHeight)).clamp(0.0, 1.0);

              _setZoom(minZoomLevel + (maxZoomLevel - minZoomLevel) * progress);
            },
            onVerticalDragUpdate: (details) {
              final progress = (1 - ((details.localPosition.dy - 12) / trackHeight)).clamp(0.0, 1.0);

              _setZoom(minZoomLevel + (maxZoomLevel - minZoomLevel) * progress);
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 12,
                  child: ClipPath(
                    clipper: ZoomTrackClipper(),
                    child: Container(width: trackWidth, height: trackHeight, color: AppColors.white.withAlpha(70)),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  child: ClipPath(
                    clipper: ZoomTrackClipper(),
                    child: Container(width: trackWidth, height: progress * trackHeight, color: AppColors.blueGreen),
                  ),
                ),
                Positioned(
                  top: thumbTop,
                  child: Container(
                    width: thumbSize,
                    height: thumbSize,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: AppColors.black.withAlpha(70), blurRadius: 8, spreadRadius: 1),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
