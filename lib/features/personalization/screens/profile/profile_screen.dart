import 'package:feather_icons/feather_icons.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:ionicons/ionicons.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import '../../../../data/tools_data.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../home/screens/books_screen.dart';
import '../../widgets/cards/grid_card_widget.dart';
import '../../widgets/dialogs/tools_bottom_dialog.dart';
import '../../widgets/items/grid_item_widget.dart';
import '../settings/settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 40, bottom: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Читать далее', style: TextStyle(fontSize: AppSizes.fontSizeMg, fontWeight: FontWeight.w600)),
                Material(
                  color: AppColors.transparent,
                  child: Ink(decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
                    child: InkWell(
                      onTap: () {
                        Get.to(() => const SettingsScreen());
                      },
                      borderRadius: BorderRadius.circular(25),
                      hoverColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                      splashColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                      highlightColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                      child: Padding(padding: const EdgeInsets.all(8), child: Icon(Ionicons.settingsOutline, size: 25)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                ScrollConfiguration(
                  behavior: NoGlowScrollBehavior(),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            Get.to(() => const BooksScreen());
                          },
                          child: Container(
                            height: 140,
                            width: double.infinity,
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(color: AppColors.ascentGreen, borderRadius: BorderRadius.circular(12)),
                            child: Row(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('Книги', style: TextStyle(color: AppColors.accentYellow, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.bold)),
                                    Text('0 книги \nразблокированы', style: TextStyle(color: AppColors.accentYellow.withAlpha((0.4 * 255).toInt()), fontSize: AppSizes.fontSizeGl, fontWeight: FontWeight.w300)),
                                  ],
                                ),
                                const Spacer(),
                                SizedBox(
                                  width: 100,
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Positioned(left: 0, bottom: 0,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            boxShadow: [
                                              BoxShadow(color: AppColors.black.withAlpha((0.5 * 255).toInt()), offset: const Offset(-3, 3), blurRadius: 8),
                                            ],
                                          ),
                                          child: ClipRRect(borderRadius: BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4)), child: Image.asset(AppImages.book1, width: 70, height: 90, fit: BoxFit.cover)),
                                        ),
                                      ),
                                      Positioned(left: 25, bottom: 0, child: ClipRRect(borderRadius: BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4)), child: Image.asset(AppImages.book2, width: 60, height: 80, fit: BoxFit.cover))),
                                      Positioned(left: 50, bottom: 0, child: ClipRRect(borderRadius: BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4)), child: Image.asset(AppImages.book3, width: 50, height: 70, fit: BoxFit.cover))),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Инструменты LumiHome", style: TextStyle(fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.bold)),
                              Material(
                                color: AppColors.transparent,
                                child: Ink(
                                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
                                  child: InkWell(
                                    hoverColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                                    splashColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                                    highlightColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: () {
                                      showToolsBottomDialog(context);
                                    },
                                    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Icon(FeatherIcons.moreHorizontal, size: 25)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: toolsItems.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1,
                          ),
                          itemBuilder: (context, index) {
                            final item = toolsItems[index];

                            return GridItemWidget(icon: item.icon, text: item.text, onTap: () {});
                          },
                        ),
                        SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Идентификация LumiHome", style: TextStyle(fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.bold)),
                              Material(
                                color: AppColors.transparent,
                                child: Ink(
                                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
                                  child: InkWell(
                                    hoverColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                                    splashColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                                    highlightColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: () {
                                      showToolsBottomDialog(context);
                                    },
                                    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Icon(FeatherIcons.moreHorizontal, size: 25)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          itemCount: gridItems.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1.4,
                          ),
                          itemBuilder: (context, index) {
                            final item = gridItems[index];

                            return GridCardWidget(item: item, onTap: () {});
                          },
                        ),
                        SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              Expanded(child: Container(height: 1, color: AppColors.darkerGrey)),
                              const SizedBox(width: 16),
                              SvgPicture.asset(context.isDarkMode ? AppVectors.logoDark: AppVectors.logoLight, width: 38, height: 38),
                              const SizedBox(width: 20),
                              Expanded(child: Container(height: 1, color: AppColors.darkerGrey)),
                            ],
                          ),
                        ),
                        SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 75,
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.darkBackground.withValues(alpha: 0),
                            AppColors.darkBackground.withValues(alpha: 0.85),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
