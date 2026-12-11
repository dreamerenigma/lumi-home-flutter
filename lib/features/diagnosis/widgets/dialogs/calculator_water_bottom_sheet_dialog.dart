import 'package:lumi_home/features/personalization/widgets/buttons/close_button_circle.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showCalculatorWaterBottomSheetDialog(BuildContext context, {required VoidCallback onTakePhoto}) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.transparent,
    showDragHandle: false,
    isScrollControlled: true,
    builder: (bottomSheetContext) {
      return SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 25),
          decoration: const BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(alignment: Alignment.centerRight, child: CloseButtonCircle(onTap: () => Navigator.pop(bottomSheetContext))),
              const SizedBox(height: 8),
              Text(
                'Калькулятор воды',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Text(
                'Сфотографируйте растение, чтобы определить его потребность в воде.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400, height: 1.5),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(bottomSheetContext);
                    onTakePhoto();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.greenColorDark,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                    side: BorderSide.none,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.camera_alt, size: 20),
                      const SizedBox(width: 8),
                      Text('Сделать фото', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
