import 'package:material_ui/material_ui.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../generated/l10n/l10n.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';

Future<bool?> showConfirmClearCashDialog(BuildContext context) {
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    pageBuilder: (context, animation1, animation2) {
      final horizontalPadding = 24.0;

      return SafeArea(
        child: Center(
          child: FractionallySizedBox(
            widthFactor: 1.0,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Material(
                borderRadius: BorderRadius.circular(16),
                color: context.isDarkMode ? AppColors.mildNight : AppColors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Очистка кэша', style: TextStyle(fontWeight: FontWeight.bold, fontSize: AppSizes.fontSizeLg, color: context.isDarkMode ? AppColors.white : AppColors.black)),
                      const SizedBox(height: 16),
                      Text('Вы уверены, что хотите очистить кэш?', style: TextStyle(fontSize: AppSizes.fontSizeMd, color: context.isDarkMode ? AppColors.grey : AppColors.darkGrey)),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            style: TextButton.styleFrom(
                              backgroundColor: context.isDarkMode ? AppColors.lightSoftNight : AppColors.grey.withAlpha((0.5 * 255).toInt()),
                              foregroundColor: context.isDarkMode ? AppColors.darkGrey : AppColors.grey.withAlpha((0.5 * 255).toInt()),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                            ),
                            child: Text(S.of(context).cancel, style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
                          ),
                          const SizedBox(width: 12),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            style: TextButton.styleFrom(
                              backgroundColor: context.isDarkMode ? AppColors.lightSoftNight : AppColors.grey.withAlpha((0.5 * 255).toInt()),
                              foregroundColor: context.isDarkMode ? AppColors.darkGrey : AppColors.grey.withAlpha((0.5 * 255).toInt()),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                            ),
                            child: Text(S.of(context).clear, style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
    transitionDuration: const Duration(milliseconds: 200),
  );
}