import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

class PlantDetailsBottomBar extends StatelessWidget {
  final String cameraIcon;
  final String shareIcon;
  final VoidCallback onNew;
  final VoidCallback onShare;
  final VoidCallback onAddToGarden;

  const PlantDetailsBottomBar({
    super.key,
    required this.cameraIcon,
    required this.shareIcon,
    required this.onNew,
    required this.onShare,
    required this.onAddToGarden,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: context.isDarkMode ? AppColors.deepNight : AppColors.grey,
          border: Border(top: BorderSide(color: AppColors.darkBackground, width: 0.5)),
        ),
        child: Row(
          children: [
            _buildAction(icon: cameraIcon, label: 'Новый', onTap: onNew),
            const SizedBox(width: 20),
            _buildAction(icon: shareIcon, label: 'Поделиться', onTap: onShare),
            const SizedBox(width: 20),
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: onAddToGarden,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.blueGreen,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
                    side: BorderSide.none,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add_rounded, size: 24),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Добавить в Мой сад',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAction({required String icon, required String label, required VoidCallback onTap}) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(icon, width: 25, height: 25, colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn)),
              const SizedBox(height: 2),
              Text(label, style: TextStyle(fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
            ],
          ),
        ),
      ),
    );
  }
}
