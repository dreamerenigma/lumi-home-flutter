import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/features/journals/widgets/images/asset_thumbnail.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photo_manager/photo_manager.dart';

Future<List<AssetEntity>?> showGalleryBottomSheetDialog(BuildContext context, {required List<AssetPathEntity> albums, required List<AssetEntity> initialSelection}) {
  return showModalBottomSheet<List<AssetEntity>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return GalleryBottomSheetDialog(albums: albums, initialSelection: initialSelection);
    },
  );
}

class GalleryBottomSheetDialog extends StatefulWidget {
  final List<AssetPathEntity> albums;
  final List<AssetEntity> initialSelection;

  const GalleryBottomSheetDialog({
    super.key,
    required this.albums,
    required this.initialSelection,
  });

  @override
  State<GalleryBottomSheetDialog> createState() => _GalleryBottomSheetDialogState();
}

class _GalleryBottomSheetDialogState extends State<GalleryBottomSheetDialog> {
  late List<AssetEntity> selectedImages;
  late AssetPathEntity currentAlbum;
  bool isLoading = true;
  List<AssetEntity> images = [];

  static const int maxSelection = 10;

  @override
  void initState() {
    super.initState();
    selectedImages = List.from(widget.initialSelection);
    currentAlbum = widget.albums.first;
    _loadImages();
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
      if (selectedImages.any((item) => item.id == image.id)) {
        selectedImages.removeWhere((item) => item.id == image.id);
      } else {
        if (selectedImages.length >= maxSelection) {
          Get.snackbar('Предупреждение', 'Можно выбрать не более 10 фотографий');
          return;
        }

        selectedImages.add(image);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(color: AppColors.youngNight, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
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
                    Text('${selectedImages.length}/$maxSelection', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<AssetPathEntity>(
                    value: currentAlbum,
                    isExpanded: true,
                    dropdownColor: AppColors.youngNight,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 25, color: AppColors.primary),
                    items: widget.albums.map((album) {
                      return DropdownMenuItem(value: album, child: Text(album.name, style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontWeight: FontWeight.w400)));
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
                        itemCount: images.length,
                        itemBuilder: (context, index) {
                          final image = images[index];
                          final isSelected = selectedImages.any((item) => item.id == image.id);

                          return GestureDetector(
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
                                      ? Text('${selectedImages.indexWhere((item) => item.id == image.id) + 1}', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500, fontFamily: 'Roboto'))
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
                      onPressed: selectedImages.isEmpty
                        ? null
                        : () {
                          Navigator.pop(context, selectedImages);
                        },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.greenColorDark,
                        foregroundColor: AppColors.black,
                        disabledBackgroundColor: AppColors.softNight,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                        side: BorderSide.none,
                      ),
                      child: Text('Добавить (${selectedImages.length})', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w600)),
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
}
