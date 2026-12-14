import 'package:lumi_home/features/personalization/widgets/buttons/close_button_circle.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';

class LogoutDialog {
  static Future<bool> showLogoutDialog(
    BuildContext context, {
      required Future<void> Function() onConfirm,
      String logoutTitle = 'Выйти из аккаунта?',
      String logoutMessage =
      'Вы уверены, что хотите выйти из своего аккаунта LumiHome?',
      String cancelText = 'Отмена',
      String confirmText = 'Выйти',
    }) async {
    bool isLoading = false;
    String? errorMessage;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (routeContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return PopScope(
              canPop: !isLoading,
              child: Dialog(
                backgroundColor: AppColors.transparent,
                elevation: 0,
                insetPadding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 20),
                  decoration: BoxDecoration(color: AppColors.dialogGreenDark, borderRadius: BorderRadius.circular(20)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(logoutTitle, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600))),
                          IgnorePointer(
                            ignoring: isLoading,
                            child: Opacity(
                              opacity: isLoading ? 0.4 : 1,
                              child: CloseButtonCircle(
                                onTap: () {
                                  Navigator.pop(dialogContext, false);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Align(alignment: Alignment.centerLeft, child: Text(logoutMessage, style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400, height: 1.4))),
                      if (errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Align(alignment: Alignment.centerLeft, child: Text(errorMessage!, style: TextStyle(color: AppColors.buttonRed, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400))),
                      ],
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: TextButton(
                                onPressed: isLoading ? null : () {
                                  Navigator.pop(dialogContext, false);
                                },
                                style: TextButton.styleFrom(
                                  backgroundColor: AppColors.backgroundGreenDark,
                                  foregroundColor: AppColors.white,
                                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                  side: BorderSide.none,
                                ),
                                child: Text(cancelText, style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: ElevatedButton(
                                onPressed: isLoading ? null : () async {
                                  setDialogState(() {
                                    isLoading = true;
                                    errorMessage = null;
                                  });

                                  try {
                                    await onConfirm();

                                    if (!dialogContext.mounted) return;

                                    final currentRoute = ModalRoute.of(dialogContext);

                                    if (currentRoute?.isCurrent == true) {
                                      Navigator.of(dialogContext).pop(true);
                                    }
                                  } catch (error) {
                                    if (!dialogContext.mounted) return;

                                    setDialogState(() {
                                      isLoading = false;
                                      errorMessage = 'Не удалось выйти из аккаунта. Попробуйте ещё раз.';
                                    });
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.greenColorDark,
                                  foregroundColor: AppColors.white,
                                  disabledBackgroundColor: AppColors.greenColorDark,
                                  disabledForegroundColor: AppColors.white,
                                  elevation: 0,
                                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                  side: BorderSide.none,
                                ),
                                child: isLoading
                                  ? const SizedBox(width: 21, height: 21, child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.white))
                                  : Text(confirmText, style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    return result ?? false;
  }
}
