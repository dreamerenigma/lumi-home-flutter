import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:lumi_home/common/widgets/dividers/custom_divider.dart';
import 'package:lumi_home/common/widgets/menus/app_popup_menu_button.dart';
import 'package:lumi_home/common/widgets/overlays/bottom_blur_overlay.dart';
import 'package:lumi_home/data/mock_plants_data.dart';
import 'package:lumi_home/data/mock_user_plants_data.dart';
import 'package:lumi_home/features/plants/models/plant_model.dart';
import 'package:lumi_home/features/plants/models/user_plant_model.dart';
import 'package:lumi_home/features/plants/screens/favorite_list_screen.dart';
import 'package:lumi_home/features/plants/screens/plant_details_screen.dart';
import 'package:lumi_home/features/plants/screens/reminders_screen.dart';
import 'package:lumi_home/features/plants/screens/search_screen.dart';
import 'package:lumi_home/features/plants/widgets/cards/plant_card.dart';
import 'package:lumi_home/features/plants/widgets/dialogs/plant_reminder_bottom_sheet_dialog.dart';
import 'package:lumi_home/features/plants/widgets/popups/items/app_popup_menu_item.dart';
import 'package:lumi_home/features/utils/widgets/dividers/logo_divider.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_keys.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';

class PlantsScreen extends StatefulWidget {
  const PlantsScreen({super.key});

  @override
  State<PlantsScreen> createState() => _PlantsScreenState();
}

class _PlantsScreenState extends State<PlantsScreen> with TickerProviderStateMixin {
  late TabController mainTabController;
  late TabController tabController;
  final TextEditingController searchController = TextEditingController();
  final TextEditingController diagnosisSearchController = TextEditingController();
  final List<PlantModel> plants = mockPlants;
  final List<UserPlantModel> userPlants = mockUserPlants;
  final GetStorage storage = GetStorage();
  String selectedFilter = 'Все';
  bool _showBanner = true;
  bool? _previousNeedsAttention;

  bool get _needsAttention {
    return userPlants.any((userPlant) => userPlant.status != 'Всё хорошо');
  }

  List<UserPlantModel> get filteredPlants {
    return userPlants.where((userPlant) {
      final plant = plants.firstWhere((plant) => plant.id == userPlant.plantId);
      final matchesSearch = plant.name.toLowerCase().contains(searchController.text.toLowerCase());
      final matchesFilter = tabController.index == 0 || userPlant.status == 'Нужен полив';

      return matchesSearch && matchesFilter;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    mainTabController = TabController(length: 2, vsync: this);
    tabController = TabController(length: 2, vsync: this);
    mainTabController.addListener(() {
      if (!mainTabController.indexIsChanging) {
        setState(() {});
      }
    });
    tabController.addListener(() {
      if (!tabController.indexIsChanging) {
        setState(() {});
      }
    });
    _previousNeedsAttention = _needsAttention;
    _showBanner = !(storage.read<bool>(AppKeys.bannerDismissedKey) ?? false);
  }

  @override
  void dispose() {
    searchController.dispose();
    mainTabController.dispose();
    tabController.dispose();
    diagnosisSearchController.dispose();
    super.dispose();
  }

  void _updateBannerState() {
    final needsAttention = _needsAttention;

    if (_previousNeedsAttention != needsAttention) {
      setState(() {
        _showBanner = true;
        _previousNeedsAttention = needsAttention;
      });
    }
  }

  Future<void> _dismissBanner() async {
    await storage.write(AppKeys.bannerDismissedKey, true);

    if (!mounted) return;

    setState(() {
      _showBanner = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ScrollConfiguration(
          behavior: NoGlowScrollBehavior(),
          child: Stack(
            children: [
              Column(
                children: [
                  _buildMainTabs(),
                  Expanded(
                    child: TabBarView(
                      controller: mainTabController,
                      children: [
                        _buildMyPlantsTab(),
                        _buildDiagnosisHistoryTab(),
                      ],
                    ),
                  ),
                ],
              ),
              const BottomBlurOverlay(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDiagnosisHistoryTab() {
    return Column(
      children: [
        _buildHeader(),
        _buildSearchBar(),
        _buildBanner(),
        Expanded(child: _buildPlantList()),
      ],
    );
  }

  Widget _buildMainTabs() {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 12),
      child: TabBar(
        controller: mainTabController,
        dividerColor: AppColors.transparent,
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.label,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.darkGrey,
        splashFactory: NoSplash.splashFactory,
        labelStyle: TextStyle(fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w400),
        overlayColor: WidgetStateProperty.all(AppColors.transparent),
        tabs: const [
          Tab(text: 'Мои растения'),
          Tab(text: 'История фото'),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Мои растения', style: TextStyle(fontSize: AppSizes.fontSizeXl, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text('Твой маленький зелёный мир 🌱', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w400)),
              ],
            ),
          ),
          IconButton.filled(
            style: IconButton.styleFrom(backgroundColor: AppColors.greenColor, foregroundColor: AppColors.white, side: BorderSide.none),
            icon: const Icon(Icons.add_rounded, size: 25, color: AppColors.white),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildMyPlantsTab() {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 6, bottom: 12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 42,
                    decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(35)),
                    child: TextSelectionTheme(
                      data: TextSelectionThemeData(
                        cursorColor: AppColors.primary,
                        selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
                        selectionHandleColor: AppColors.primary,
                      ),
                      child: TextField(
                        controller: diagnosisSearchController,
                        readOnly: true,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SearchScreen(
                                controller: diagnosisSearchController,
                                onChanged: (_) {
                                  setState(() {});
                                },
                                userPlants: userPlants,
                                allPlants: plants,
                              ),
                            ),
                          );
                        },
                        style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                        decoration: InputDecoration(
                          hintText: 'Поиск растений',
                          hintStyle: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                          prefixIcon: Icon(Icons.search_rounded, size: 22, color: AppColors.darkGrey),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.only(left: 8, right: 8, top: 6),
                          prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _buildHistoryActionButton(
                  icon: SvgPicture.asset(AppVectors.clock, width: 21, height: 21, colorFilter: ColorFilter.mode(context.isDarkMode ? AppColors.white : AppColors.black, BlendMode.srcIn)),
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const RemindersScreen()));
                  },
                ),
                const SizedBox(width: 7),
                _buildHistoryActionButton(
                  icon: const Icon(Icons.favorite_outline, size: 23),
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoriteListScreen()));
                  },
                ),
                const SizedBox(width: 7),
                _buildHistoryActionButton(
                  icon: const Icon(Icons.more_horiz, size: 25),
                  onPressed: () {},
                  child: SizedBox(
                    width: 52,
                    height: 42,
                    child: Center(
                      child: AppPopupMenuButton(
                        menuWidth: 230,
                        icon: Icons.more_horiz,
                        iconSize: 25,
                        offset: const Offset(0, 50),
                        splashFactory: NoSplash.splashFactory,
                        menuColor: AppColors.bottomDialogGreenDark,
                        iconColor: context.isDarkMode ? AppColors.white : AppColors.black,
                        items: [
                          AppPopupMenuItem(
                            text: 'Создать коллекцию',
                            icon: const Icon(Icons.edit_outlined),
                            onTap: () {},
                          ),
                          AppPopupMenuItem(
                            text: 'Сортировать',
                            icon: const Icon(Icons.copy_outlined),
                            onTap: () {},
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.only(bottom: 90),
                itemCount: userPlants.length + 2,
                separatorBuilder: (_, index) {
                  return const SizedBox(height: 12);
                },
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _buildPromoCard();
                  }

                  if (index == filteredPlants.length) {
                    return const SizedBox(height: 2);
                  }

                  if (index == userPlants.length + 1) {
                    return const LogoDivider();
                  }

                  final userPlant = userPlants[index - 1];
                  final plant = plants.firstWhere((plant) => plant.id == userPlant.plantId);

                  return _buildPlantCard(
                    image: Image.asset(plant.image, fit: BoxFit.cover),
                    name: plant.name,
                    latinName: plant.latinName,
                    reminderIcon: SvgPicture.asset(AppVectors.clockAdd, width: 23, height: 23, colorFilter: ColorFilter.mode(AppColors.green, BlendMode.srcIn)),
                    trailingIcon: SvgPicture.asset(AppVectors.articleAddOutline, width: 24, height: 23, colorFilter: ColorFilter.mode(AppColors.iconGrey, BlendMode.srcIn)),
                    moreButton: AppPopupMenuButton(
                      menuWidth: 265,
                      icon: Icons.more_horiz,
                      iconSize: 25,
                      offset: const Offset(5, 40),
                      splashFactory: NoSplash.splashFactory,
                      menuColor: AppColors.bottomDialogGreenDark,
                      iconColor: context.isDarkMode ? AppColors.darkGrey : AppColors.black,
                      items: [
                        AppPopupMenuItem(
                          text: 'Добавить в коллекцию',
                          icon: const Icon(Icons.edit_outlined),
                          onTap: () {},
                        ),
                        AppPopupMenuItem(
                          text: 'Переименовать растение',
                          icon: const Icon(Icons.copy_outlined),
                          onTap: () {},
                        ),
                        AppPopupMenuItem(
                          text: 'Добавить заметки',
                          icon: const Icon(Icons.copy_outlined),
                          onTap: () {},
                        ),
                        AppPopupMenuItem(
                          text: 'Удалить',
                          color: AppColors.error,
                          icon: const Icon(Icons.delete_outline, size: 25),
                          onTap: () {},
                        ),
                      ],
                    ),
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => PlantDetailsScreen(plant: plant, userPlant: userPlant)));
                    },
                    onReminderPressed: () {
                      showPlantReminderBottomSheetDialog(context, plantName: plant.name);
                    },
                    onTrailingPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => PlantDetailsScreen(plant: plant, userPlant: userPlant)));
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlantCard({
    required Widget image,
    required String name,
    required String latinName,
    required Widget reminderIcon,
    required Widget trailingIcon,
    VoidCallback? onTap,
    Widget? moreButton,
    VoidCallback? onReminderPressed,
    VoidCallback? onTrailingPressed,
  }) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(18)),
          child: Stack(
            children: [
              Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(borderRadius: BorderRadius.circular(12), child: SizedBox(width: 90, height: 90, child: image)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: moreButton != null ? 30 : 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 5),
                              Text(latinName, style: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeSm, fontStyle: FontStyle.italic)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 5, color: AppColors.dividerGreenDark),
                  ),
                  GestureDetector(
                    onTap: onReminderPressed,
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      children: [
                        reminderIcon,
                        const SizedBox(width: 6),
                        Text('Добавить напоминание', style: TextStyle(color: AppColors.green, fontSize: 17, fontWeight: FontWeight.w400)),
                        const Spacer(),
                        GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTrailingPressed, child: trailingIcon),
                      ],
                    ),
                  ),
                ],
              ),
              if (moreButton != null)
                Positioned(top: -12, right: -12, child: moreButton),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPromoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(AppVectors.plant, width: 42, height: 42, fit: BoxFit.contain),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Поисковику растений', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text('Выберите идеальные растения для вас!', style: TextStyle(color: AppColors.borderPrimary, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () {},
                  child: Text('Начать', style: TextStyle(color: AppColors.green, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryActionButton({required Widget icon, required VoidCallback onPressed, Widget? child}) {
    return Material(
      color: AppColors.greenCardDark,
      borderRadius: BorderRadius.circular(35),
      child: child ??
        InkWell(
          borderRadius: BorderRadius.circular(35),
          splashFactory: NoSplash.splashFactory,
          onTap: onPressed,
          child: SizedBox(width: 52, height: 42, child: Center(child: icon)),
        ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(35)),
              child: TextSelectionTheme(
                data: TextSelectionThemeData(
                  cursorColor: AppColors.primary,
                  selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
                  selectionHandleColor: AppColors.primary,
                ),
                child: TextField(
                  controller: searchController,
                  readOnly: true,
                  onChanged: (_) {
                    setState(() {});
                  },
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SearchScreen(
                          controller: searchController,
                          onChanged: (_) {
                            setState(() {});
                          },
                          userPlants: userPlants,
                          allPlants: plants,
                        ),
                      ),
                    );
                  },
                  textCapitalization: TextCapitalization.sentences,
                  style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                  decoration: InputDecoration(
                    hintText: 'Поиск по растениям',
                    hintStyle: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400),
                    prefixIcon: Icon(Icons.search, size: 23, color: AppColors.darkGrey),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.only(left: 8, right: 8, top: 6),
                    prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 40,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.greenCardDark,
                foregroundColor: AppColors.darkerGrey,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                side: BorderSide.none
              ),
              child: Text('Выбрать', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 56,
            height: 40,
            child: IconButton(
              onPressed: () {},
              style: IconButton.styleFrom(
                backgroundColor: AppColors.greenCardDark,
                foregroundColor: AppColors.darkerGrey,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
              ),
              icon: Icon(Icons.sort, size: 22, color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner() {
    final needsAttention = _needsAttention;
    final bannerColor = needsAttention ? Colors.orange : AppColors.primary;
    final title = needsAttention ? 'Растениям нужно внимание!' : 'Всё под контролем!';
    final subtitle = needsAttention ? 'Некоторым растениям требуется уход' : 'Заботься о своих растениях';

    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 12),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
        alignment: Alignment.topCenter,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 250),
          opacity: _showBanner ? 1 : 0,
          child: _showBanner
            ? Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: bannerColor, borderRadius: BorderRadius.circular(20)),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 20),
                      child: Row(
                        children: [
                          const Icon(Icons.eco, size: 38, color: AppColors.black),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title, style: TextStyle(color: AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
                                Text(subtitle, style: TextStyle(color: AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: -8,
                      right: -8,
                      child: GestureDetector(
                        onTap: _dismissBanner,
                        child: const Icon(Icons.close_rounded, size: 22, color: AppColors.black),
                      ),
                    ),
                  ],
                ),
              )
            : const SizedBox.shrink(),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 4),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(35)),
        child: TabBar(
          controller: tabController,
          dividerColor: Colors.transparent,
          indicatorSize: TabBarIndicatorSize.tab,
          indicator: BoxDecoration(color: AppColors.greenColorDark, borderRadius: BorderRadius.circular(30)),
          labelColor: AppColors.white,
          unselectedLabelColor: AppColors.darkGrey,
          splashFactory: NoSplash.splashFactory,
          overlayColor: WidgetStateProperty.all(AppColors.transparent),
          labelStyle: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w600),
          unselectedLabelStyle: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
          tabs: const [
            Tab(height: 42, text: 'Все'),
            Tab(height: 42, text: 'Требуют ухода'),
          ],
        ),
      ),
    );
  }

  Widget _buildPlantList() {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 100),
      itemCount: filteredPlants.length + 3,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(padding: const EdgeInsets.only(bottom: 8), child: _buildTabs());
        }

        if (index == filteredPlants.length + 1) {
          return const SizedBox(height: 13);
        }

        if (index == filteredPlants.length + 2) {
          return LogoDivider();
        }

        final userPlant = filteredPlants[index - 1];
        final plant = plants.firstWhere((plant) => plant.id == userPlant.plantId);

        return Padding(
          padding: const EdgeInsets.only(left: 20, right: 20, bottom: 12),
          child: PlantCard(
            plant: plant,
            userPlant: userPlant,
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (context) => PlantDetailsScreen(plant: plant, userPlant: userPlant)));

              if (!mounted) return;

              _updateBannerState();
            },
          ),
        );
      },
    );
  }
}
