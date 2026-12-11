import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lumi_home/utils/theme/widget_themes/appbar_theme.dart';
import 'package:lumi_home/utils/theme/widget_themes/bottom_sheet_theme.dart';
import 'package:lumi_home/utils/theme/widget_themes/checkbox_theme.dart';
import 'package:lumi_home/utils/theme/widget_themes/chip_theme.dart';
import 'package:lumi_home/utils/theme/widget_themes/elevated_button_theme.dart';
import 'package:lumi_home/utils/theme/widget_themes/outlined_button_theme.dart';
import 'package:lumi_home/utils/theme/widget_themes/text_field_theme.dart';
import 'package:lumi_home/utils/theme/widget_themes/text_theme.dart';
import '../constants/app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData getLightTheme() {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      disabledColor: AppColors.grey,
      brightness: Brightness.light,
      primaryColor: AppColors.primary,
      textTheme: AppTextTheme.lightTextTheme,
      chipTheme: AppChipTheme.lightChipTheme,
      scaffoldBackgroundColor: kIsWeb || Platform.isWindows ? AppColors.transparent : AppColors.white,
      appBarTheme: AppAppBarTheme.lightAppBarTheme,
      checkboxTheme: AppCheckboxTheme.lightCheckboxTheme,
      bottomSheetTheme: AppBottomSheetTheme.lightBottomSheetTheme,
      elevatedButtonTheme: AppElevatedButtonTheme.lightElevatedButtonTheme,
      outlinedButtonTheme: AppOutlinedButtonTheme.lightOutlinedButtonTheme,
      inputDecorationTheme: AppTextFormFieldTheme.lightInputDecorationTheme,
    );
  }

  static ThemeData getDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      disabledColor: AppColors.grey,
      brightness: Brightness.dark,
      primaryColor: AppColors.primary,
      textTheme: AppTextTheme.darkTextTheme,
      chipTheme: AppChipTheme.darkChipTheme,
      scaffoldBackgroundColor: kIsWeb || Platform.isWindows ? AppColors.transparent : AppColors.backgroundGreenDark,
      appBarTheme: AppAppBarTheme.darkAppBarTheme,
      checkboxTheme: AppCheckboxTheme.darkCheckboxTheme,
      bottomSheetTheme: AppBottomSheetTheme.darkBottomSheetTheme,
      elevatedButtonTheme: AppElevatedButtonTheme.darkElevatedButtonTheme,
      outlinedButtonTheme: AppOutlinedButtonTheme.darkOutlinedButtonTheme,
      inputDecorationTheme: AppTextFormFieldTheme.darkInputDecorationTheme,
    );
  }
}
