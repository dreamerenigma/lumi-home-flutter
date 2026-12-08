import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

class PlantImageViewerScreen extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const PlantImageViewerScreen({
    super.key,
    required this.images,
    this.initialIndex = 0,
  });

  @override
  State<PlantImageViewerScreen> createState() => _PlantImageViewerScreenState();
}

class _PlantImageViewerScreenState extends State<PlantImageViewerScreen> {
  late final PageController pageController;
  late int currentIndex;
  final Map<int, TransformationController> transformationControllers = {};

  bool get isImageZoomed {
    return transformationControllers.values.any((controller) => controller.value.getMaxScaleOnAxis() > 1.0);
  }

  TransformationController _getTransformationController(int index) {
    return transformationControllers.putIfAbsent(index, () => TransformationController());
  }

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
    pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    pageController.dispose();
    for (final controller in transformationControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: ScrollConfiguration(
              behavior: NoGlowScrollBehavior(),
              child: PageView.builder(
                controller: pageController,
                itemCount: widget.images.length,
                physics: isImageZoomed ? const NeverScrollableScrollPhysics() : const PageScrollPhysics(),
                onPageChanged: (index) {
                  setState(() {
                    currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final controller = _getTransformationController(index);

                  return Padding(
                    padding: const EdgeInsets.only(left: 6, right: 6, top: 50, bottom: 50),
                    child: ValueListenableBuilder<Matrix4>(
                      valueListenable: controller,
                      builder: (context, matrix, child) {
                        final scale = matrix.getMaxScaleOnAxis();
                        final isZoomed = scale > 1.001;

                        return InteractiveViewer(
                          transformationController: controller,
                          minScale: 1.0,
                          maxScale: 4.0,
                          panEnabled: isZoomed,
                          scaleEnabled: true,
                          boundaryMargin: const EdgeInsets.all(30),
                          clipBehavior: Clip.none,
                          child: child!,
                        );
                      },
                      child: Image.asset(widget.images[index], fit: BoxFit.contain, width: double.infinity),
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 12,
            right: 12,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const SizedBox(width: 40, height: 40, child: Icon(Icons.close, size: 25, color: AppColors.white)),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      '${currentIndex + 1}/${widget.images.length}',
                      style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
