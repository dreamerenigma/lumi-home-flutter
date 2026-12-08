import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import '../../../../utils/constants/app_colors.dart';

class SelectedItemTile extends StatefulWidget {
  final String name;
  final String? brandName;
  final String? image;
  final int quantity;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onDelete;
  final bool showQuantityControls;

  const SelectedItemTile({
    super.key,
    required this.name,
    this.brandName,
    this.image,
    required this.quantity,
    required this.onQuantityChanged,
    required this.onDelete,
    this.showQuantityControls = true,
  });

  @override
  State<SelectedItemTile> createState() => _SelectedItemTileState();
}

class _SelectedItemTileState extends State<SelectedItemTile> {
  bool isRemoving = false;

  Future<void> removeItem() async {
    if (isRemoving) return;

    setState(() {
      isRemoving = true;
    });

    await Future.delayed(const Duration(milliseconds: 250));

    if (mounted) {
      widget.onDelete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isRemoving ? 0 : 1,
        child: isRemoving
          ? const SizedBox(width: double.infinity, height: 0)
          : Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: context.isDarkMode ? AppColors.softNight : AppColors.white, borderRadius: BorderRadius.circular(14)),
              child: Stack(
                children: [
                  Row(
                    children: [
                      ClipRRect(borderRadius: BorderRadius.circular(8), child: SizedBox(width: 50, height: 50, child: _buildImage())),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis, style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: 15, fontWeight: FontWeight.w500),
                            ),
                            if (widget.brandName != null && widget.brandName!.isNotEmpty) ...[
                              const SizedBox(height: 5),
                              Text(widget.brandName!, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: removeItem,
                            icon: const Icon(Icons.delete_outline_rounded, size: 25, color: AppColors.buttonRed),
                            splashRadius: 18,
                            tooltip: 'Удалить',
                          ),
                          SizedBox(width: 4),
                          if (widget.showQuantityControls) ...[
                            _buildQuantityButton(icon: Icons.remove, onTap: widget.quantity > 1 ? () => widget.onQuantityChanged(widget.quantity - 1) : null),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 1),
                              child: SizedBox(
                                width: 32,
                                child: Center(
                                  child: Text(
                                    '${widget.quantity}',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: 15, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                            ),
                            _buildQuantityButton(icon: Icons.add_rounded, onTap: () => widget.onQuantityChanged(widget.quantity + 1)),
                          ],
                        ],
                      ),
                    ],
                  ),
                ],
              ),
        ),
      ),
    );
  }

  Widget _buildQuantityButton({required IconData icon, required VoidCallback? onTap}) {
    return Material(
      color: AppColors.darkBackground,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: 35, height: 35, child: Icon(icon, size: 21, color: onTap == null ? AppColors.grey : AppColors.iconGrey)),
      ),
    );
  }

  Widget _buildImage() {
    final image = widget.image;

    if (image == null || image.isEmpty) {
      return _buildPlaceholder();
    }

    if (image.startsWith('http://') || image.startsWith('https://')) {
      return Image.network(image, fit: BoxFit.cover, errorBuilder: (_, _, _) => _buildPlaceholder());
    }

    if (image.startsWith('assets/')) {
      return Image.asset(image, fit: BoxFit.cover, errorBuilder: (_, _, _) => _buildPlaceholder());
    }

    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return Container(color: AppColors.nightGrey, alignment: Alignment.center, child: Icon(Icons.eco_outlined, size: 28, color: AppColors.grey));
  }
}
