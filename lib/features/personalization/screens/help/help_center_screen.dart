import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../widgets/items/contact_item.dart';
import '../../widgets/items/faq_item_widget.dart';
import '../../widgets/items/quick_item.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 20, top: 40, bottom: 12),
            child: SizedBox(
              height: 40,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Material(
                      type: MaterialType.circle,
                      color: AppColors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(30),
                        splashColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                        highlightColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                        onTap: () => Get.back(),
                        child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.arrow_back_ios_new_rounded, size: 24)),
                      ),
                    ),
                  ),
                  Center(
                    child: Text('Помощь', style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Padding(padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8), child: _buildSearch(context)),
                Expanded(
                  child: ScrollConfiguration(
                    behavior: NoGlowScrollBehavior(),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildQuickActions(),
                          const SizedBox(height: 12),
                          _buildFAQ(),
                          const SizedBox(height: 20),
                          _buildContacts(),
                          const SizedBox(height: 30),
                        ],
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

Widget _buildSearch(BuildContext context) {
  return SizedBox(
    height: 45,
    child: TextSelectionTheme(
      data: TextSelectionThemeData(
        cursorColor: AppColors.primary,
        selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
        selectionHandleColor: AppColors.primary,
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Поиск помощи...',
          hintStyle: TextStyle(color: context.isDarkMode ? AppColors.darkGrey : AppColors.grey, fontSize: AppSizes.fontSizeMd),
          prefixIcon: Icon(Icons.search, color: context.isDarkMode ? AppColors.darkGrey : AppColors.grey),
          filled: true,
          fillColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
        ),
        style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
      ),
    ),
  );
}

Widget _buildQuickActions() {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: GridView.count(
      padding: EdgeInsets.only(top: 12),
      shrinkWrap: true,
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.2,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        QuickItem(icon: Icons.chat, title: 'Написать'),
        QuickItem(icon: Icons.bug_report, title: 'Ошибка'),
        QuickItem(icon: Icons.lightbulb, title: 'Идея'),
        QuickItem(icon: Icons.help, title: 'FAQ'),
      ],
    ),
  );
}

Widget _buildFAQ() {
  final items = [
    ('Как работает приложение?', 'Описание работы приложения...'),
    ('Как сохранить данные?', 'Данные сохраняются автоматически.'),
  ];

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Container(
      decoration: BoxDecoration(color: AppColors.softNight, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];

          return FaqItemWidget(title: item.$1, content: item.$2, isFirst: index == 0, isLast: index == items.length - 1);
        }),
      ),
    ),
  );
}

Widget _buildContacts() {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      children: [
        ContactItem(
          icon: Icons.email,
          title: 'Написать на почту',
          subtitle: 'support@lumihome.app',
          onTap: () {},
        ),
        const SizedBox(height: 10),
        ContactItem(
          icon: Icons.telegram,
          title: 'Telegram',
          subtitle: '@lumi_home_support',
          onTap: () {},
        ),
      ],
    ),
  );
}
