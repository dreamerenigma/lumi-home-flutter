import 'package:material_ui/material_ui.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../../utils/constants/app_sizes.dart';

class InfoAppScreen extends StatefulWidget {
  const InfoAppScreen({super.key});

  @override
  State<InfoAppScreen> createState() => _InfoAppScreenState();
}

class _InfoAppScreenState extends State<InfoAppScreen> {
  late final Future<PackageInfo> packageInfoFuture;

  @override
  void initState() {
    super.initState();
    packageInfoFuture = PackageInfo.fromPlatform();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 16, top: 40),
            child: Row(
              children: [
                Material(
                  type: MaterialType.circle,
                  color: AppColors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(30),
                    splashColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                    highlightColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                    onTap: () => Navigator.pop(context),
                    child: Padding(padding: const EdgeInsets.all(8), child: Icon(Icons.arrow_back_ios_new_rounded, size: 25)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Center(
                    child: Text('О приложении', style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.w500)),
                  ),
                ),
                const SizedBox(width: 44),
              ],
            ),
          ),
          const SizedBox(height: 40),
          Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: context.isDarkMode ? AppColors.softNight : AppColors.grey.withAlpha(30),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [BoxShadow(color: context.isDarkMode ? AppColors.black : AppColors.grey.withAlpha((0.3 * 255).toInt()), blurRadius: 12, offset: const Offset(0, 6))],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(AppImages.appLogoBg, width: 36, height: 36, fit: BoxFit.cover),
              ),
            ),
          ),
          const SizedBox(height: 25),
          Text('LumiHome', style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMg, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          FutureBuilder<PackageInfo>(
            future: packageInfoFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(height: 16);
              }

              if (snapshot.hasError || !snapshot.hasData) {
                return const SizedBox.shrink();
              }

              return Text(
                'Версия ${snapshot.data!.version}.${snapshot.data!.buildNumber}',
                style: TextStyle(color: context.isDarkMode ? AppColors.grey : AppColors.darkGrey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400),
              );
            },
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(shape: BoxShape.rectangle, borderRadius: BorderRadius.circular(12), color: context.isDarkMode ? AppColors.greenCardDark : AppColors.grey),
              child: Text(
                '🌱 LumiHome — приложение, с помощью которого вы легко управляете растениями дома.\n'
                '💧 Следите за поливом, освещением и удобрениями, чтобы ваши растения всегда оставались здоровыми и красивыми.\n'
                '☀️ Получайте умные уведомления о состоянии растений и рекомендации по уходу на основе их потребностей.\n'
                '📚 Создавайте коллекции растений, ведите дневник ухода и делитесь успехами с друзьями.\n'
                '🌿 От новичка до настоящего ботаника — LumiHome поможет превратить ваш дом в уютный зеленый уголок.',
                style: TextStyle(color: context.isDarkMode ? AppColors.grey : AppColors.darkGrey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400, height: 1.5),
              ),
            ),
          ),
          const Spacer(),
          Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              '© 2026 LumiHome Studio',
              style: TextStyle(color: context.isDarkMode ? AppColors.grey : AppColors.darkGrey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }
}
