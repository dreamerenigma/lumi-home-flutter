import 'package:material_ui/material_ui.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';

class TitleInput extends StatefulWidget {
  final TextEditingController controller;

  const TitleInput({super.key, required this.controller});

  @override
  State<TitleInput> createState() => TitleInputState();
}

class TitleInputState extends State<TitleInput> {
  String? errorText;
  bool showError = false;

  bool validate([String? value, bool force = false]) {
    final text = value ?? widget.controller.text;

    if (text.isEmpty || text.length < 5 || text.length > 40) {
      if (force || showError) {
        setState(() {
          errorText = 'Название репорта должно содержать от 5 до 40 символов';
        });
      }
      return false;
    }

    setState(() {
      errorText = null;
    });

    return true;
  }

  void reset() {
    widget.controller.clear();
    setState(() {
      errorText = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isError = errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 48,
          child: TextSelectionTheme(
            data: TextSelectionThemeData(
              cursorColor: AppColors.primary,
              selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
              selectionHandleColor: AppColors.primary,
            ),
            child: TextField(
              controller: widget.controller,
              onChanged: (value) {
                validate(value);
              },
              textCapitalization: TextCapitalization.sentences,
              style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.circleGreenDark,
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isError ? AppColors.red : AppColors.dividerGreenDark, width: 1.5)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isError ? AppColors.red : AppColors.primary, width: 1.5)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                suffixIcon: widget.controller.text.isNotEmpty
                  ? GestureDetector(
                      onTap: () {
                        widget.controller.clear();
                        setState(() {
                          errorText = null;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        margin: const EdgeInsets.only(right: 2, top: 11, bottom: 11),
                        decoration: BoxDecoration(color: context.isDarkMode ? AppColors.darkerGrey : AppColors.lightGrey, shape: BoxShape.circle),
                        child: Icon(Icons.close_rounded, size: 16, color: context.isDarkMode ? AppColors.white : AppColors.black),
                      ),
                    )
                  : null,
              ),
            ),
          ),
        ),
        if (isError) ...[
          const SizedBox(height: 6),
          Text(errorText!, style: TextStyle(color: AppColors.red, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
        ],
      ],
    );
  }
}