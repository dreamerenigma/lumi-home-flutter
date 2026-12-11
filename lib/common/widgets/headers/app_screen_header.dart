import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class AppScreenHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final bool showBackButton;
  final Widget? trailing;

  const AppScreenHeader({
    super.key,
    required this.title,
    this.onBack,
    this.showBackButton = true,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, right: 16, top: 10),
      child: Row(
        children: [
          if (showBackButton)
            Material(
              type: MaterialType.circle,
              color: AppColors.transparent,
              child: InkWell(
                splashFactory: NoSplash.splashFactory,
                borderRadius: BorderRadius.circular(35),
                splashColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                highlightColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                onTap: () => Navigator.pop(context),
                child: Padding(padding: const EdgeInsets.all(8), child: Icon(Icons.arrow_back_ios_new_rounded, size: 24)),
              ),
            )
          else
            const SizedBox(width: 40),
          const SizedBox(width: 16),
          Expanded(
            child: Center(
              child: Text(title, style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: 19, fontWeight: FontWeight.w500)),
            ),
          ),
          SizedBox(width: 44, child: Align(alignment: Alignment.centerRight, child: trailing)),
        ],
      ),
    );
  }
}
