import 'dart:developer';
import 'package:camera/camera.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:lumi_home/features/journals/widgets/images/asset_thumbnail.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_keys.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photo_manager/photo_manager.dart';

class GalleryBottomSheetResult {
  final List<AssetEntity> selectedImages;
  final XFile? capturedFile;

  const GalleryBottomSheetResult({
    required this.selectedImages,
    this.capturedFile,
  });
}

Future<GalleryBottomSheetResult?> showGalleryBottomSheetDialog(
  BuildContext context, {
    required List<AssetPathEntity> albums,
    required List<AssetEntity> initialSelection,
    bool singleSelection = false,
    bool enableCamera = false,
  }) {
  return showModalBottomSheet<GalleryBottomSheetResult>(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return GalleryBottomSheetDialog(albums: albums, initialSelection: initialSelection, singleSelection: singleSelection, enableCamera: enableCamera);
    },
  );
}

class GalleryBottomSheetDialog extends StatefulWidget {
  final List<AssetPathEntity> albums;
  final List<AssetEntity> initialSelection;
  final bool singleSelection;
  final bool enableCamera;

  const GalleryBottomSheetDialog({
    super.key,
    required this.albums,
    required this.initialSelection,
    this.singleSelection = false,
    this.enableCamera = false,
  });

  @override
  State<GalleryBottomSheetDialog> createState() => _GalleryBottomSheetDialogState();
}

class _GalleryBottomSheetDialogState extends State<GalleryBottomSheetDialog> {
  late List<AssetEntity> selectedImages;
  late AssetPathEntity currentAlbum;
  List<AssetEntity> images = [];
  bool isLoading = true;
  CameraController? _cameraController;
  XFile? capturedFile;

  bool get singleSelection => widget.singleSelection;

  String _getLocalizedAlbumName(AssetPathEntity album) {
    final languageCode = Get.locale?.languageCode ?? 'en';
    final albumName = album.name.toLowerCase();

    const translations = {
      'recent': {'ru': 'Недавние', 'en': 'Recent'},
      'recents': {'ru': 'Недавние', 'en': 'Recents'},
      'camera': {'ru': 'Камера', 'en': 'Camera'},
      'screenshots': {'ru': 'Скриншоты', 'en': 'Screenshots'},
      'download': {'ru': 'Загрузки', 'en': 'Download',},
      'favorites': {'ru': 'Избранное', 'en': 'Favorites'},
      'videos': {'ru': 'Видео', 'en': 'Videos'},
    };

    final albumTranslations = translations[albumName];

    if (albumTranslations == null) {
      return album.name;
    }

    return albumTranslations[languageCode] ?? albumTranslations['en'] ?? album.name;
  }

  @override
  void initState() {
    super.initState();
    selectedImages = List.from(widget.initialSelection);
    currentAlbum = widget.albums.first;
    _loadImages();
    if (widget.enableCamera) {
      _initializeCamera();
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _loadImages() async {
    setState(() => isLoading = true);

    final result = await currentAlbum.getAssetListPaged(page: 0, size: 100);

    if (!mounted) return;

    setState(() {
      images = result;
      isLoading = false;
    });
  }

  void _toggleImage(AssetEntity image) {
    setState(() {
      capturedFile = null;

      if (widget.singleSelection) {
        selectedImages = [image];
        return;
      }

      if (selectedImages.any((item) => item.id == image.id)) {
        selectedImages.removeWhere((item) => item.id == image.id);
      } else {
        if (selectedImages.length >= AppKeys.maxSelection) {
          Get.snackbar('Предупреждение', 'Можно выбрать не более 10 фотографий');
          return;
        }

        selectedImages.add(image);
      }
    });
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();

      final backCameras = cameras.where((camera) => camera.lensDirection == CameraLensDirection.back);

      if (backCameras.isEmpty) return;

      final controller = CameraController(backCameras.first, ResolutionPreset.medium, enableAudio: false);

      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _cameraController = controller;
      });
    } on CameraException catch (error) {
      log('Camera error: ${error.description}');
    }
  }

  Future<void> _takePicture() async {
    final controller = _cameraController;

    if (controller == null || !controller.value.isInitialized || controller.value.isTakingPicture) {
      return;
    }

    try {
      final image = await controller.takePicture();

      if (!mounted) return;

      setState(() {
        capturedFile = image;
        selectedImages.clear();
      });
    } on CameraException catch (error) {
      log('Camera capture error: ${error.description}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectionCount = capturedFile != null ? 1 : selectedImages.length;
    final selectionLimit = widget.singleSelection ? 1 : AppKeys.maxSelection;

    return DraggableScrollableSheet(
      initialChildSize: 0.96,
      minChildSize: 0.5,
      maxChildSize: 0.96,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(color: AppColors.bottomDialogGreenDark, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.darkGrey, borderRadius: BorderRadius.circular(10))),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Добавить фотографии', style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600)),
                    Text('$selectionCount/$selectionLimit', style: TextStyle(color: AppColors.primary, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Theme(
                  data: Theme.of(context).copyWith(
                    splashColor: AppColors.foregroundPrimaryDark,
                    highlightColor: AppColors.foregroundPrimaryDark,
                    hoverColor: AppColors.foregroundPrimaryDark,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<AssetPathEntity>(
                      value: currentAlbum,
                      isExpanded: true,
                      dropdownColor: AppColors.dialogGreenDark,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 25, color: AppColors.primary),
                      items: widget.albums.map((album) {
                        return DropdownMenuItem(
                          value: album,
                          child: Text(
                            _getLocalizedAlbumName(album),
                            style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: 17, fontWeight: FontWeight.w400),
                          ),
                        );
                      }).toList(),
                      onChanged: (album) {
                        if (album == null) return;

                        setState(() {
                          currentAlbum = album;
                        });

                        _loadImages();
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.greenColorDark, strokeWidth: 2))
                  : images.isEmpty
                    ? const Center(child: Text('Фотографии не найдены'))
                    : ScrollConfiguration(
                      behavior: NoGlowScrollBehavior(),
                      child: GridView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.all(2),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 2, mainAxisSpacing: 2),
                        itemCount: images.length + (widget.enableCamera ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (widget.enableCamera && index == 0) {
                            return _buildCameraTile();
                          }

                          final imageIndex = index - (widget.enableCamera ? 1 : 0);
                          final image = images[imageIndex];
                          final isSelected = selectedImages.any((item) => item.id == image.id);

                          return GestureDetector(
                            key: ValueKey(image.id),
                            onTap: () => _toggleImage(image),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                AssetThumbnail(image: image),
                                if (isSelected)
                                  Container(color: AppColors.black.withAlpha(90)),
                                Positioned(
                                  top: 5,
                                  right: 5,
                                  child: Container(
                                    width: 25,
                                    height: 25,
                                    decoration: BoxDecoration(color: isSelected ? AppColors.greenColorDark : AppColors.black.withAlpha(100), shape: BoxShape.circle),
                                    alignment: Alignment.center,
                                    child: isSelected
                                      ? Text('${selectedImages.indexWhere((item) => item.id == image.id) + 1}', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500))
                                      : null,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: selectionCount == 0 ? null : () {
                        Navigator.pop(context, GalleryBottomSheetResult(selectedImages: selectedImages, capturedFile: capturedFile));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.greenColorDark,
                        foregroundColor: AppColors.black,
                        disabledBackgroundColor: AppColors.dialogGreenDark,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                        side: BorderSide.none,
                      ),
                      child: Text('Добавить ($selectionCount)', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCameraTile() {
    final controller = _cameraController;

    return GestureDetector(
      onTap: _takePicture,
      child: ClipRRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (controller != null && controller.value.isInitialized)
              CameraPreview(controller)
            else
              Container(
                color: AppColors.dividerGreenDark,
                child: Center(child: SvgPicture.asset(AppVectors.camera, width: 30, height: 30, colorFilter: ColorFilter.mode(AppColors.iconGrey, BlendMode.srcIn))),
              ),
            Container(color: AppColors.black.withAlpha(65)),
            const Center(child: Icon(Icons.camera_alt_outlined, size: 28, color: AppColors.white)),
          ],
        ),
      ),
    );
  }
}
