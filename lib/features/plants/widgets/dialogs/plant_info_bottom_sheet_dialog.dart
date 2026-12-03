import 'package:get/get.dart';
import 'package:lumi_home/features/plants/models/plant_botanical_info_model.dart';
import 'package:lumi_home/features/plants/models/plant_model.dart';
import 'package:lumi_home/features/utils/widgets/dividers/custom_divider.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

void showPlantInfoBottomSheetDialog(BuildContext context, PlantModel plant) {
  final info = plant.botanicalInfo;

  if (info == null) return;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    backgroundColor: AppColors.transparent,
    builder: (context) {
      return PlantInfoBottomSheetDialog(plantName: plant.name, info: info);
    },
  );
}

class PlantInfoBottomSheetDialog extends StatelessWidget {
  final String plantName;
  final PlantBotanicalInfoModel info;

  const PlantInfoBottomSheetDialog({
    super.key,
    required this.plantName,
    required this.info,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 30),
      decoration: BoxDecoration(color: context.isDarkMode ? AppColors.nightGrey : AppColors.grey, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              height: 44,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48),
                    child: Text(
                      plantName,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(color: AppColors.darkerGrey, shape: BoxShape.circle),
                        child: const Icon(Icons.close_rounded, size: 23, color: AppColors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: 'Также известен как: ', style: TextStyle(color: AppColors.buttonDisabled, fontSize: 15, fontWeight: FontWeight.w400)),
                    TextSpan(text: info.alsoKnownAs, style: TextStyle(color: AppColors.buttonDisabled, fontSize: 15, fontWeight: FontWeight.w400)),
                  ],
                ),
                textAlign: TextAlign.left,
              ),
            ),
            const SizedBox(height: 25),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(color: AppColors.youngNight, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  _buildInfoRow('Род', info.genus),
                  _buildDivider(),
                  _buildInfoRow('Семья', info.family),
                  _buildDivider(),
                  _buildInfoRow('Строка', info.order),
                  _buildDivider(),
                  _buildInfoRow('Учебный класс', info.plantClass),
                  _buildDivider(),
                  _buildInfoRow('Тип', info.type),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(child: Text(title, style: TextStyle(color: AppColors.borderSecondary, fontSize: 15, fontWeight: FontWeight.w400))),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500, fontStyle: FontStyle.italic),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 10, color: AppColors.darkerGrey);
  }
}
