import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/features/personalization/widgets/buttons/close_button_circle.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

Future<String?> showAddCustomBrandDialog(BuildContext context) async {
  return showDialog<String>(
    context: context,
    barrierDismissible: true,
    builder: (_) => const AddCustomBrandDialog(),
  );
}

class AddCustomBrandDialog extends StatefulWidget {
  const AddCustomBrandDialog({super.key});

  @override
  State<AddCustomBrandDialog> createState() => _AddCustomBrandDialogState();
  }

  class _AddCustomBrandDialogState extends State<AddCustomBrandDialog> {
  late final TextEditingController nameController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  void closeDialog() {
    Navigator.pop(context);
  }

  void addBrand() {
    final name = nameController.text.trim();

    if (name.isEmpty) return;

    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: context.isDarkMode ? AppColors.dialogGreenDark : AppColors.white,
      surfaceTintColor: AppColors.transparent,
      shadowColor: AppColors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      content: SizedBox(
        width: double.infinity,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: 8,
              right: -8,
              child: CloseButtonCircle(
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Добавить свой бренд',
                    style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 48,
                    child: TextSelectionTheme(
                      data: TextSelectionThemeData(
                        cursorColor: AppColors.primary,
                        selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
                        selectionHandleColor: AppColors.primary,
                      ),
                      child: TextField(
                        controller: nameController,
                        autofocus: true,
                        textCapitalization: TextCapitalization.words,
                        style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                        decoration: InputDecoration(
                          hintText: 'Пользовательское название бренда',
                          hintStyle: TextStyle(color: context.isDarkMode ? AppColors.darkGrey : AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                          filled: true,
                          fillColor: AppColors.circleGreenDark,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.foregroundPrimaryDark, width: 1.5)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.primary, width: 1.5)),
                          suffixIcon: ValueListenableBuilder<TextEditingValue>(
                            valueListenable: nameController,
                            builder: (context, value, child) {
                              if (value.text.isEmpty) {
                                return const SizedBox.shrink();
                              }

                              return IconButton(
                                onPressed: nameController.clear,
                                splashRadius: 18,
                                icon: Container(
                                  width: 25,
                                  height: 25,
                                  decoration: BoxDecoration(color: AppColors.softNight, shape: BoxShape.circle),
                                  child: const Icon(Icons.close_rounded, size: 17, color: AppColors.grey),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.greenCardDark,
                            foregroundColor: AppColors.foregroundPrimaryDark,
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                            side: BorderSide.none,
                          ),
                          child: Text('Отмена', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: () {
                            final name = nameController.text.trim();

                            if (name.isEmpty) return;

                            Navigator.pop(context, name);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.greenColorDark,
                            foregroundColor: AppColors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                            side: BorderSide.none,
                          ),
                          child: Text('Добавить', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
