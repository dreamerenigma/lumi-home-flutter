import 'package:material_ui/material_ui.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';

class AppAppBarTheme{
  AppAppBarTheme._();

  static var lightAppBarTheme = AppBarTheme(
    elevation: 0,
    centerTitle: false,
    scrolledUnderElevation: 0,
    backgroundColor: AppColors.transparent,
    surfaceTintColor: AppColors.transparent,
    iconTheme: IconThemeData(color: AppColors.youngNight, size: AppSizes.iconMg),
    actionsIconTheme: IconThemeData(color: AppColors.youngNight, size: AppSizes.iconMg),
    titleTextStyle: TextStyle(fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600, color: AppColors.youngNight),
  );
  static var darkAppBarTheme = AppBarTheme(
    elevation: 0,
    centerTitle: false,
    scrolledUnderElevation: 0,
    backgroundColor: AppColors.transparent,
    surfaceTintColor: AppColors.transparent,
    iconTheme: IconThemeData(color: AppColors.youngNight, size: AppSizes.iconMg),
    actionsIconTheme: IconThemeData(color: AppColors.white, size: AppSizes.iconMg),
    titleTextStyle: TextStyle(fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600, color: AppColors.white),
  );
}
