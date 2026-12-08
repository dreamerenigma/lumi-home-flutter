import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:lumi_home/features/journals/screens/journal_details_screen.dart';
import 'package:lumi_home/features/personalization/widgets/dialogs/tools_bottom_dialog.dart';
import 'package:lumi_home/features/utils/widgets/dividers/logo_divider.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/providers/navigation_controller.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:lumi_home/utils/constants/app_images.dart';
import 'package:material_ui/material_ui.dart';

class JournalsScreen extends StatefulWidget {
  const JournalsScreen({super.key});

  @override
  State<JournalsScreen> createState() => _JournalsScreenState();
}

class _JournalsScreenState extends State<JournalsScreen> {
  final TextEditingController searchController = TextEditingController();
  int selectedTab = 0;
  String searchQuery = '';

  final List<Map<String, dynamic>> myJournals = [
    {
      'id': 'journal_monstera_001',
      'title': 'Моя монстера',
      'plant': 'Монстера деликатесная',
      'image': AppImages.monstera,
      'entries': 12,
      'status': 'Активный',
    },
    {
      'id': 'journal_spathiphyllum_002',
      'title': 'Выращивание спатифиллума',
      'plant': 'Спатифиллум',
      'image': AppImages.spathiphyllum,
      'entries': 8,
      'status': 'Активный',
    },
  ];

  final List<Map<String, dynamic>> communityJournals = [
    {
      'id': 'journal_monstera_001',
      'author': 'Green House',
      'avatar': 'G',
      'title': 'Моя монстера — 6 месяцев выращивания',
      'plant': 'Монстера деликатесная',
      'image': AppImages.monstera,
      'description': 'Делюсь результатами выращивания и рассказываю, как ухаживаю за своей монстерой.',
      'date': '2 часа назад',
      'entries': 24,
      'likes': 124,
      'comments': 18,
      'following': true,
    },
    {
      'id': 'journal_spathiphyllum_002',
      'author': 'Plant Lover',
      'avatar': 'P',
      'title': 'Первые результаты после пересадки',
      'plant': 'Спатифиллум',
      'image': AppImages.spathiphyllum,
      'description': 'Показываю, как растение адаптировалось после пересадки в новый грунт.',
      'date': '5 часов назад',
      'entries': 16,
      'likes': 86,
      'comments': 12,
      'following': false,
    },
    {
      'id': 'journal_monstera_003',
      'author': 'Green World',
      'avatar': 'W',
      'title': 'Новые листья и активный рост',
      'plant': 'Монстера',
      'image': AppImages.monstera,
      'description': 'Наблюдаю за развитием растения и фиксирую каждый новый лист.',
      'date': 'Вчера',
      'entries': 32,
      'likes': 215,
      'comments': 27,
      'following': true,
    },
  ];

  List<Map<String, dynamic>> get filteredJournals {
    List<Map<String, dynamic>> source;

    switch (selectedTab) {
      case 1:
        source = myJournals;
        break;
      case 2:
        source = communityJournals.where((journal) => journal['following'] == true).toList();
        break;
      default:
        source = communityJournals;
    }

    final query = searchQuery.trim().toLowerCase();

    if (query.isEmpty) return source;

    return source.where((journal) {
      final title = (journal['title'] ?? '').toString().toLowerCase();
      final plant = (journal['plant'] ?? '').toString().toLowerCase();
      final author = (journal['author'] ?? '').toString().toLowerCase();

      return title.contains(query) || plant.contains(query) || author.contains(query);
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchField(),
            Expanded(
              child: Stack(
                children: [
                  ScrollConfiguration(
                    behavior: NoGlowScrollBehavior(),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTabs(),
                          if (selectedTab == 1) ...[
                            _buildMyJournalsSection(),
                          ] else ...[
                            _buildFeedSection(),
                          ],
                          _buildFeedSection(),
                          const SizedBox(height: 25),
                          const LogoDivider(),
                          const SizedBox(height: 100),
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
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 10),
      child: Row(
        children: [
          Text('Дневники', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeXl, fontWeight: FontWeight.w600)),
          const Spacer(),
          _buildCreateButton(),
        ],
      ),
    );
  }

  Widget _buildCreateButton() {
    return GestureDetector(
      onTap: () {
        Get.find<NavigationController>().changeTabIndex(2);
      },
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: AppColors.greenColor, borderRadius: BorderRadius.circular(35)),
        child: const Icon(Icons.add_rounded, size: 25, color: AppColors.white),
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Container(
        height: 48,
        decoration: BoxDecoration(color: AppColors.youngNight, borderRadius: BorderRadius.circular(35)),
        child: TextSelectionTheme(
          data: TextSelectionThemeData(
            cursorColor: AppColors.primary,
            selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
            selectionHandleColor: AppColors.primary,
          ),
          child: TextField(
            controller: searchController,
            onChanged: (value) {
              setState(() => searchQuery = value);
            },
            style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
            decoration: InputDecoration(
              hintText: 'Поиск дневников',
              hintStyle: TextStyle(color: AppColors.buttonDisabled, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
              prefixIcon: const Icon(Icons.search_rounded, size: 21, color: AppColors.buttonDisabled),
              suffixIcon: searchQuery.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      searchController.clear();
                      setState(() => searchQuery = '');
                    },
                    icon: const Icon(Icons.close_rounded, size: 19, color: AppColors.buttonDisabled),
                  )
                : null,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    final tabs = ['Для вас', 'Мои дневники', 'Подписки'];

    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 20),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = selectedTab == index;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => selectedTab = index);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: EdgeInsets.only(right: index == tabs.length - 1 ? 0 : 10),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                decoration: BoxDecoration(color: isSelected ? AppColors.greenColor : AppColors.youngNight, borderRadius: BorderRadius.circular(12)),
                alignment: Alignment.center,
                child: Text(
                  tabs[index],
                  style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400), overflow: TextOverflow.ellipsis, maxLines: 1, softWrap: false, textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildMyJournalsSection() {
    final journals = filteredJournals;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: _buildSectionTitle('Мои дневники')),
        const SizedBox(height: 14),
        if (journals.isEmpty)
          _buildEmptyState()
        else
          SizedBox(
            height: 190,
            child: ScrollConfiguration(
              behavior: NoGlowScrollBehavior(),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: journals.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  return _buildMyJournalCard(journals[index]);
                },
              ),
            ),
          ),
        const SizedBox(height: 25),
      ],
    );
  }

  Widget _buildMyJournalCard(Map<String, dynamic> journal) {
    return Container(
      width: 170,
      decoration: BoxDecoration(color: AppColors.youngNight, borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Image.asset(journal['image'], width: double.infinity, fit: BoxFit.cover)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 131,
                  child: Text(
                    journal['title'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.article_outlined, size: 20, color: AppColors.grey),
                    const SizedBox(width: 5),
                    Text('${journal['entries']} записей', style: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedSection() {
    final journals = filteredJournals;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Stack(
            alignment: Alignment.centerRight,
            children: [
              _buildSectionTitle(selectedTab == 1 ? 'Мои дневники' : selectedTab == 2 ? 'Подписки' : 'Дневники сообщества'),
              if (selectedTab == 0)
                GestureDetector(
                  child: const Icon(Icons.more_horiz, size: 25, color: AppColors.darkGrey),
                  onTap: () {
                    showToolsBottomDialog(context);
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (journals.isEmpty)
          _buildEmptyState()
        else
          ...journals.map((journal) => Padding(padding: const EdgeInsets.only(bottom: 16), child: _buildCommunityJournalCard(journal))),
      ],
    );
  }

  Widget _buildCommunityJournalCard(Map<String, dynamic> journal) {
    final avatar = journal['avatar']?.toString() ?? 'U';
    final author = journal['author']?.toString() ?? 'Пользователь';
    final date = journal['date']?.toString() ?? '';
    final plant = journal['plant']?.toString() ?? '';
    final title = journal['title']?.toString() ?? 'Без названия';
    final description = journal['description']?.toString() ?? '';
    final image = journal['image']?.toString();
    final entries = journal['entries']?.toString() ?? '0';
    final likes = journal['likes']?.toString() ?? '0';
    final comments = journal['comments']?.toString() ?? '0';

    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => JournalDetailsScreen(journal: journal)));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(color: AppColors.youngNight, borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 19,
                    backgroundColor: AppColors.greenDark,
                    child: Text(avatar, style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(author, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w600)),
                        Text(date, style: TextStyle(color: AppColors.grey, fontSize: 15, fontWeight: FontWeight.w400)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (image != null && image.isNotEmpty)
              Image.asset(image, width: double.infinity, height: 205, fit: BoxFit.cover)
            else
              Image.asset(AppImages.monstera, width: double.infinity, height: 205, fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(plant, style: TextStyle(color: AppColors.greenColor, fontSize: AppSizes.fontSizeMg, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 7),
                  Text(title, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w600, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildStatistic(Icons.article_outlined, entries),
                      const SizedBox(width: 17),
                      _buildStatistic(Icons.favorite_border_rounded, likes),
                      const SizedBox(width: 17),
                      _buildStatistic(Icons.chat_bubble_outline_rounded, comments),
                      const Spacer(),
                      GestureDetector(
                        child: const Icon(Icons.bookmark_border_rounded, size: 25, color: AppColors.grey),
                        onTap: () {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatistic(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 25, color: AppColors.grey),
        const SizedBox(width: 5),
        Text(value, style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
      ],
    );
  }

  Widget _buildSectionTitle(String title, {String? trailing, VoidCallback? onTrailingTap}) {
    return Row(
      children: [
        Text(title, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600)),
        const Spacer(),
        if (trailing != null)
          GestureDetector(
            onTap: onTrailingTap,
            child: Text(trailing, style: TextStyle(color: AppColors.greenColor, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500)),
          ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 45),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.menu_book_outlined, size: 55, color: AppColors.grey.withValues(alpha: 0.6)),
            const SizedBox(height: 14),
            Text('Дневники не найдены', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w600)),
            const SizedBox(height: 7),
            Text('Попробуйте изменить поисковый запрос.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
          ],
        ),
      ),
    );
  }
}
