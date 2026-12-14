import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/common/widgets/headers/app_screen_header.dart';
import 'package:lumi_home/features/personalization/controllers/themes_controller.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

class ThemesScreen extends StatefulWidget {
  const ThemesScreen({super.key});

  @override
  State<ThemesScreen> createState() => _ThemesScreenState();
}

class _ThemesScreenState extends State<ThemesScreen> {
  late final ThemesController themesController;

  late String _selectedTheme;

  @override
  void initState() {
    super.initState();
    themesController = Get.find<ThemesController>();
    _selectedTheme = themesController.selectedTheme.value;
  }

  bool get _hasChanges => _selectedTheme != themesController.selectedTheme.value;

  void _selectTheme(String theme) {
    setState(() {
      _selectedTheme = theme;
    });
  }

  void _applyTheme() {
    if (!_hasChanges) return;

    themesController.setTheme(_selectedTheme);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const AppScreenHeader(title: 'Тема приложения'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Оформление', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Text(
                      'Выберите внешний вид приложения, который вам больше нравится.',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: AppSizes.fontSizeSm, height: 1.4),
                    ),
                    const SizedBox(height: 24),
                    _buildThemeOption(
                      context,
                      value: 'system',
                      title: 'Системная',
                      subtitle: 'Следовать настройкам устройства',
                      icon: Icons.settings_brightness_outlined,
                    ),
                    const SizedBox(height: 14),
                    _buildThemeOption(
                      context,
                      value: 'light',
                      title: 'Светлая',
                      subtitle: 'Светлый фон и тёмный текст',
                      icon: Icons.light_mode_outlined,
                    ),
                    const SizedBox(height: 14),
                    _buildThemeOption(
                      context,
                      value: 'dark',
                      title: 'Тёмная',
                      subtitle: 'Тёмный фон и светлый текст',
                      icon: Icons.dark_mode_outlined,
                    ),
                  ],
                ),
              ),
            ),
            _buildApplyButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context, {
      required String value,
      required String title,
      required String subtitle,
      required IconData icon,
    }) {
    final isSelected = _selectedTheme == value;
    final borderColor = context.isDarkMode ? (isSelected ? AppColors.primaryDark : AppColors.dividerGreenDark) : (isSelected ? AppColors.primary : AppColors.borderCard);

    return Material(
      color: context.isDarkMode ? AppColors.greenCardDark : AppColors.greenCardLight,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: borderColor, width: isSelected ? 1.5 : 1)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        borderRadius: BorderRadius.circular(12),
        splashColor: context.isDarkMode ? AppColors.foregroundPrimaryDark : AppColors.grey,
        highlightColor: context.isDarkMode ? AppColors.foregroundPrimaryDark : AppColors.grey,
        hoverColor: context.isDarkMode ? AppColors.foregroundPrimaryDark : AppColors.grey,
        onTap: () => _selectTheme(value),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                alignment: Alignment.center,
                child: Icon(icon, size: 25, color: AppColors.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(color: AppColors.darkGrey, fontSize: 13, fontWeight: FontWeight.w400)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 23,
                height: 23,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: isSelected ? AppColors.primary : (context.isDarkMode ? AppColors.dividerGreenDark : AppColors.borderCard), width: 2),
                  color: isSelected ? AppColors.primary : AppColors.transparent,
                ),
                child: isSelected ? const Icon(Icons.check_rounded, size: 17, color: AppColors.white) : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildApplyButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 20),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: _hasChanges ? _applyTheme : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.greenColorDark,
            disabledBackgroundColor: AppColors.greenColorDark,
            foregroundColor: AppColors.white,
            elevation: 0,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
            side: BorderSide.none,
          ),
          child: Text('Применить', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
        ),
      ),
    );
  }
}
