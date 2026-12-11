import 'package:lumi_home/data/mock_plants_data.dart';
import 'package:lumi_home/data/mock_user_plants_data.dart';
import 'package:lumi_home/features/plants/models/plant_model.dart';
import 'package:lumi_home/features/plants/models/user_plant_model.dart';
import 'package:lumi_home/features/plants/screens/plant_details_screen.dart';
import 'package:lumi_home/features/plants/screens/search_screen.dart';
import 'package:lumi_home/features/plants/widgets/cards/plant_card.dart';
import 'package:lumi_home/features/utils/widgets/dividers/logo_divider.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ScrollConfiguration(
          behavior: NoGlowScrollBehavior(),
          child: Column(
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
        ),
      ),
    );
  }

  Widget _buildMyPlantsTab() {
    return Column(
      children: [
        _buildHeader(),
        _buildSearchBar(),
        _buildBanner(),
        _buildTabs(),
        Expanded(child: _buildPlantList()),
      ],
    );
  }

  Widget _buildMainTabs() {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 12),
      child: TabBar(
        controller: mainTabController,
        dividerColor: Colors.transparent,
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.darkGrey,
        splashFactory: NoSplash.splashFactory,
        labelStyle: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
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
      padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 12),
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

  Widget _buildDiagnosisHistoryTab() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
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
                  onChanged: (_) {
                    setState(() {});
                  },
                  style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400),
                  decoration: InputDecoration(
                    hintText: 'Поиск по истории',
                    hintStyle: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeSm),
                    prefixIcon: Icon(Icons.search_rounded, size: 22, color: AppColors.darkGrey),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.only(right: 10, top: 8),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _buildHistoryActionButton(
            icon: Icons.calendar_month_outlined,
            onPressed: () {},
          ),
          const SizedBox(width: 7),
          _buildHistoryActionButton(
            icon: Icons.tune_rounded,
            onPressed: () {},
          ),
          const SizedBox(width: 7),
          _buildHistoryActionButton(
            icon: Icons.sort_rounded,
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryActionButton({required IconData icon, required VoidCallback onPressed}) {
    return Material(
      color: AppColors.greenCardDark,
      borderRadius: BorderRadius.circular(35),
      child: InkWell(
        borderRadius: BorderRadius.circular(35),
        splashFactory: NoSplash.splashFactory,
        onTap: onPressed,
        child: SizedBox(width: 40, height: 42, child: Icon(icon, size: 21, color: AppColors.white)),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
                    contentPadding: const EdgeInsets.only(right: 8, top: 6),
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
      padding: const EdgeInsets.symmetric(horizontal: 20),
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
                        onTap: () {
                          setState(() {
                            _showBanner = false;
                          });
                        },
                        child: const Icon(Icons.close, size: 25, color: AppColors.black),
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
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 12),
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
    return ScrollConfiguration(
      behavior: NoGlowScrollBehavior(),
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 50),
        itemCount: filteredPlants.length + 2,
        itemBuilder: (context, index) {
          if (index == filteredPlants.length) {
            return const SizedBox(height: 13);
          }
          if (index == filteredPlants.length + 1) {
            return LogoDivider();
          }
          final userPlant = filteredPlants[index];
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
      ),
    );
  }
}
