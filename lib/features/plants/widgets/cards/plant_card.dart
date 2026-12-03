import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/features/plants/models/plant_model.dart';
import 'package:lumi_home/features/plants/models/user_plant_model.dart';
import 'package:lumi_home/features/plants/widgets/popups/plant_popup_menu.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';

class PlantCard extends StatelessWidget {
  final PlantModel plant;
  final UserPlantModel? userPlant;
  final bool compact;
  final VoidCallback? onTap;

  const PlantCard({
    super.key,
    required this.plant,
    this.userPlant,
    this.compact = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isWatering = userPlant?.status == 'Нужен полив';

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      margin: EdgeInsets.zero,
      color: AppColors.deepNight,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        splashColor: context.isDarkMode ? AppColors.youngNight : AppColors.grey,
        highlightColor: context.isDarkMode ? AppColors.youngNight : AppColors.grey,
        onTap: onTap,
        child: SizedBox(
          height: 125,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 104,
                    height: double.infinity,
                    child: Image.asset(
                      plant.image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(color: AppColors.green.withAlpha(20), child: const Icon(Icons.local_florist, size: 40, color: AppColors.green)),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              plant.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              PlantPopupMenu(
                                onOpen: () {},
                                onEdit: () {},
                                onWater: () {},
                                onDelete: () {},
                              );
                            },
                            child: const Icon(Icons.more_horiz, size: 25),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        plant.latinName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400, fontStyle: FontStyle.italic),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Полив: ${userPlant?.lastWateredAt}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppColors.green.withAlpha(30),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: SvgPicture.asset(AppVectors.potPlantAdd, width: 20, height: 20, colorFilter: ColorFilter.mode(AppColors.green, BlendMode.srcIn)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: isWatering ? AppColors.orange.withAlpha(30) : AppColors.green.withAlpha(30),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              isWatering ? Icons.water_drop_outlined : Icons.check_circle_outline,
                              size: 20,
                              color: isWatering ? AppColors.orange : AppColors.green,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
