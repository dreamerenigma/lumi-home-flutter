import 'dart:developer';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/common/widgets/dividers/custom_divider.dart';
import 'package:lumi_home/core/enum/recognize_mode_type.dart';
import 'package:lumi_home/core/enum/weather_icon_position_type.dart';
import 'package:lumi_home/data/mock_plants_data.dart';
import 'package:lumi_home/data/mock_user_plants_data.dart';
import 'package:lumi_home/features/home/screens/advice_screen.dart';
import 'package:lumi_home/features/home/screens/home_search_screen.dart';
import 'package:lumi_home/features/home/screens/recognize_screen.dart';
import 'package:lumi_home/features/home/widgets/cards/home_action_card.dart';
import 'package:lumi_home/features/home/widgets/dialogs/city_selection_bottom_sheet_dialog.dart';
import 'package:lumi_home/features/home/widgets/dialogs/reminder_bottom_sheet_dialog.dart';
import 'package:lumi_home/features/home/widgets/inputs/plant_search_field.dart';
import 'package:lumi_home/features/home/widgets/painters/focus_corner_painter.dart';
import 'package:lumi_home/features/personalization/widgets/dialogs/tools_bottom_dialog.dart';
import 'package:lumi_home/features/plants/models/plant_model.dart';
import 'package:lumi_home/features/plants/models/user_plant_model.dart';
import 'package:lumi_home/features/plants/screens/all_plants_screen.dart';
import 'package:lumi_home/features/utils/widgets/dividers/logo_divider.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/features/weather/models/city_model.dart';
import 'package:lumi_home/features/weather/models/user_location_model.dart';
import 'package:lumi_home/features/weather/models/weather_model.dart';
import 'package:lumi_home/features/weather/services/city_storage_service.dart';
import 'package:lumi_home/features/weather/services/location_service.dart';
import 'package:lumi_home/features/weather/services/weather_service.dart';
import 'package:lumi_home/features/weather/widgets/widget/weather_widget.dart';
import 'package:lumi_home/providers/navigation_controller.dart';
import 'package:lumi_home/utils/constants/app_images.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';
import '../../../utils/constants/app_colors.dart';

class HomeScreen extends StatefulWidget {
  final bool insideShell;
  final double shellAppBarHeight;

  const HomeScreen({
    super.key,
    this.insideShell = false,
    this.shellAppBarHeight = 0,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController scrollController = ScrollController();
  final TextEditingController searchController = TextEditingController();
  final Map<int, bool> _pressedCards = {};
  final List<PlantModel> plants = mockPlants;
  final List<UserPlantModel> userPlants = mockUserPlants;
  final LocationService locationService = LocationService();
  final WeatherService weatherService = WeatherService();
  final CityStorageService cityStorage = CityStorageService();
  bool isLoadingLocation = true;
  bool isLoadingWeather = false;
  int selectedProtectIndex = 0;
  String selectedCity = 'Определяем город...';
  UserLocationModel? userLocation;
  WeatherModel? weather;
  CityModel? selectedCityModel;

  PlantModel get featuredPlant => mockPlants.first;

  @override
  void initState() {
    super.initState();
    _loadUserLocation();
  }

  @override
  void dispose() {
    scrollController.dispose();
    searchController.dispose();
    weatherService.dispose();
    super.dispose();
  }

  Future<void> _loadUserLocation() async {
    final savedCity = await cityStorage.getSavedCity();

    if (!mounted) return;

    if (savedCity != null) {
      setState(() {
        selectedCityModel = savedCity;
        selectedCity = savedCity.name;

        userLocation = UserLocationModel(
          city: savedCity.name,
          country: savedCity.country,
          countryCode: savedCity.countryCode,
          latitude: savedCity.latitude,
          longitude: savedCity.longitude,
          isFromGps: false,
        );

        isLoadingLocation = false;
      });

      await _loadWeather();
      return;
    }

    final location = await locationService.getUserLocation();

    if (!mounted) return;

    setState(() {
      userLocation = location;

      if (location.city != null && location.city!.isNotEmpty) {
        selectedCity = location.city!;
      } else {
        selectedCity = 'Выберите город';
      }

      isLoadingLocation = false;
    });

    await _loadWeather();
  }

  Future<void> _selectCity() async {
    final city = await showCitySelection(context, countryCode: userLocation?.countryCode);

    if (!mounted || city == null) return;

    setState(() {
      selectedCityModel = city;
      selectedCity = city.name;
    });

    await cityStorage.saveCity(city);

    await _loadWeather();
  }

  Future<void> _loadWeather() async {
    final latitude = selectedCityModel?.latitude ?? userLocation?.latitude;
    final longitude = selectedCityModel?.longitude ?? userLocation?.longitude;

    if (latitude == null || longitude == null) return;

    setState(() {
      isLoadingWeather = true;
    });

    try {
      final result = await weatherService.getWeather(latitude: latitude, longitude: longitude);

      if (!mounted) return;

      setState(() {
        weather = result;
        isLoadingWeather = false;
      });
    } catch (e) {
      log('Weather error: $e');

      if (!mounted) return;

      setState(() {
        isLoadingWeather = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            ScrollConfiguration(
              behavior: NoGlowScrollBehavior(),
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 20),
                child: Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildWelcomeSection(),
                        const SizedBox(height: 25),
                        PlantSearchField(
                          controller: searchController,
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const HomeSearchScreen()));
                          },
                        ),
                        const SizedBox(height: 25),
                        _buildActions(),
                        const SizedBox(height: 30),
                        _buildDashboardSection(title: 'Уход на сегодня', child: _buildTasksCard()),
                        const SizedBox(height: 25),
                        _buildDashboardSection(title: 'Рекомендации для садоводов', child: _buildRecommendationsGardenersCard()),
                        const SizedBox(height: 25),
                        _buildDashboardSection(title: 'Определяй и защищай', child: _buildDefineProtectCard()),
                        const SizedBox(height: 25),
                        _buildDashboardSection(title: 'Всё о растениях', child: _buildPlantsCard(allPlants: mockPlants, userPlants: userPlants)),
                        const SizedBox(height: 25),
                        const LogoDivider(),
                        const SizedBox(height: 80),
                      ],
                    ),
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
    );
  }

  Widget _buildWelcomeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: _selectCity,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(selectedCity, style: TextStyle(fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500)),
                  const SizedBox(width: 2),
                  const Icon(Icons.arrow_drop_down_rounded, size: 28),
                ],
              ),
            ),
            WeatherWidget(weather: weather, iconPosition: WeatherIconPositionType.inline),
          ],
        ),
        CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 10, thickness: 2, color: AppColors.softNight),
        Text('Ваш зелёный уголок', style: TextStyle(color: AppColors.greenDark, fontSize: AppSizes.fontSizeMg, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text('Всё о ваших растениях в одном месте', style: TextStyle(color: AppColors.borderSecondary, fontSize: 15, fontWeight: FontWeight.w400)),
      ],
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        HomeActionCard(
          icon: AppVectors.cameraFilled,
          iconColor: AppColors.greenColor,
          title: 'Распознать',
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => RecognizeScreen()));
          },
        ),
        const SizedBox(width: 12),
        HomeActionCard(
          icon: AppVectors.diagnosisFilled,
          iconColor: AppColors.yellow,
          title: 'Диагноз',
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const RecognizeScreen(mode: RecognizeModeType.diagnosis)));
          },
        ),
        const SizedBox(width: 12),
        HomeActionCard(
          icon: AppVectors.potPlant,
          iconColor: AppColors.lightBlue,
          title: 'Мой сад',
          onTap: () {
            Get.find<NavigationController>().changeTabIndex(3);
          },
        ),
      ],
    );
  }

  Widget _buildDashboardSection({required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(title, style: TextStyle(fontSize: AppSizes.fontSizeXl, fontWeight: FontWeight.w600))),
            const SizedBox(width: 8),
            GestureDetector(
              child: Icon(Icons.more_horiz, size: 28, color: AppColors.buttonDisabled),
              onTap: () {
                showToolsBottomDialog(context);
              },
            ),
          ],
        ),
        const SizedBox(height: 14),
        child,
      ],
    );
  }

  Widget _buildTasksCard() {
    final plant = featuredPlant;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 16),
      decoration: BoxDecoration(color: AppColors.youngNight, borderRadius: BorderRadius.circular(14)),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Text('1', style: TextStyle(color: AppColors.greenColor, fontSize: 48, fontWeight: FontWeight.w600, fontFamily: 'Roboto')),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Задача', style: TextStyle(color: AppColors.greenColor, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w600)),
                    Text('Отложенно', style: TextStyle(color: AppColors.buttonDisabled, fontSize: 15, fontWeight: FontWeight.w400)),
                  ],
                ),
              ),
              WeatherWidget(weather: weather, iconPosition: WeatherIconPositionType.top),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset(plant.image, width: 50, height: 50, fit: BoxFit.cover)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plant.name, maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Expanded(
                          child: RichText(
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              children: [
                                TextSpan(text: 'Полив · ', style: TextStyle(color: AppColors.borderPrimary, fontSize: 15)),
                                TextSpan(text: 'Опоздание на 2 дн.', style: TextStyle(color: AppColors.yellowDark, fontSize: 15)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildPlantActionButton(
                          icon: AppVectors.alarm,
                          iconColor: AppColors.greenColor,
                          backgroundColor: AppColors.transparent,
                          borderColor: AppColors.greenColor,
                          onTap: () {
                            showReminderBottomSheet(
                              context: context,
                              onConfirm: (date) {
                                setState(() {
                                  debugPrint('Напоминание: $date');
                                });
                              },
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        _buildPlantActionButton(
                          icon: AppVectors.waterCalculator,
                          iconColor: AppColors.white,
                          backgroundColor: AppColors.yellowDark,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 10, color: AppColors.lightSoftNight),
          const SizedBox(height: 2),
          Text('Увидеть все', style: TextStyle(color: AppColors.greenColor, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildPlantActionButton({required String icon, required VoidCallback onTap, required Color iconColor, required Color backgroundColor, Color? borderColor}) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        splashColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
        highlightColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
        onTap: onTap,
        child: Container(
          width: 48,
          height: 36,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), border: borderColor != null ? Border.all(color: borderColor, width: 1) : null),
          child: Center(child: SvgPicture.asset(icon, width: 19, height: 19, colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn))),
        ),
      ),
    );
  }

  Widget _buildRecommendationsGardenersCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(color: AppColors.youngNight, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text('В декабре', style: TextStyle(color: AppColors.buttonDisabled, fontSize: 17, fontWeight: FontWeight.w500)),
                const Spacer(),
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.orange.withValues(alpha: 0.4), width: 1.5)),
                  child: Center(child: SvgPicture.asset(AppVectors.lampBulb, width: 25, height: 25)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Material(
            color: AppColors.transparent,
            child: InkWell(
              splashFactory: NoSplash.splashFactory,
              splashColor: context.isDarkMode ? AppColors.mildNight : AppColors.grey,
              highlightColor: context.isDarkMode ? AppColors.mildNight : AppColors.grey,
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AdviceScreen()));
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('Прогрев почвы - как начать посев семян раньше в вашем саду.', style: TextStyle(color: AppColors.lightBackground, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500, height: 1.5)),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.mildNight),
                      child: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ),
          CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 0, bottom: 0, color: AppColors.softNight),
          Material(
            color: AppColors.transparent,
            child: InkWell(
              splashFactory: NoSplash.splashFactory,
              splashColor: context.isDarkMode ? AppColors.mildNight : AppColors.grey,
              highlightColor: context.isDarkMode ? AppColors.mildNight : AppColors.grey,
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AdviceScreen()));
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('Проверяйте влажность грунта перед поливом: зимой многим комнатным растениям требуется меньше воды.', style: TextStyle(color: AppColors.lightBackground, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500, height: 1.5)),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.mildNight),
                      child: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ),
          CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 0, bottom: 10, color: AppColors.softNight),
          Center(
            child: GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AdviceScreen()));
              },
              child: Text('Увидеть все', style: TextStyle(color: AppColors.greenColor, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefineProtectCard() {
    final protectItems = [
      {'title': 'Идентификация Сорняков', 'image': AppImages.weed},
      {'title': 'Токсичные Растения', 'image': AppImages.toxic},
      {'title': 'Идентификация аллергенов', 'image': AppImages.allergen},
    ];

    return SizedBox(
      height: 240,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: protectItems.length,
        separatorBuilder: (context, index) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final item = protectItems[index];
          final isPressed = _pressedCards[index] ?? false;

          return GestureDetector(
            onTapDown: (_) {
              setState(() {
                _pressedCards[index] = true;
              });
            },
            onTapUp: (_) {
              setState(() {
                _pressedCards[index] = false;
              });

              Navigator.push(context, MaterialPageRoute(builder: (context) => const RecognizeScreen()));
            },
            onTapCancel: () {
              setState(() {
                _pressedCards[index] = false;
              });
            },
            child: AnimatedScale(
              scale: isPressed ? 0.92 : 1.0,
              duration: Duration(milliseconds: isPressed ? 180 : 250),
              curve: isPressed ? Curves.easeOutCubic : Curves.easeOutBack,
              child: Container(
                width: 160,
                height: 200,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(color: AppColors.youngNight, borderRadius: BorderRadius.circular(12)),
                child: Column(
                  children: [
                    SizedBox(
                      width: 130,
                      height: 130,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          _buildFocusCorners(),
                          Container(
                            width: 110,
                            height: 110,
                            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.white),
                            clipBehavior: Clip.antiAlias,
                            child: Image.asset(item['image']!, fit: BoxFit.cover),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(child: Text(item['title']!, textAlign: TextAlign.start, style: TextStyle(fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500, height: 1.3))),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFocusCorners() {
    return Stack(
      children: [
        Positioned(top: 0, left: 0, child: CustomPaint(size: const Size(14, 14), painter: FocusCornerPainter(top: true, left: true, strokeWidth: 6, color: AppColors.darkerGrey))),
        Positioned(top: 0, right: 0, child: CustomPaint(size: const Size(14, 14), painter: FocusCornerPainter(top: true, right: true, strokeWidth: 6, color: AppColors.darkerGrey))),
        Positioned(bottom: 0, left: 0, child: CustomPaint(size: const Size(14, 14), painter: FocusCornerPainter(bottom: true, left: true, strokeWidth: 6, color: AppColors.darkerGrey))),
        Positioned(bottom: 0, right: 0, child: CustomPaint(size: const Size(14, 14), painter: FocusCornerPainter(bottom: true, right: true, strokeWidth: 6, color: AppColors.darkerGrey))),
      ],
    );
  }

  Widget _buildPlantsCard({required List<UserPlantModel> userPlants, required List<PlantModel> allPlants}) {
    final plantsById = {
      for (final plant in allPlants) plant.id: plant,
    };

    final plants = userPlants.map((userPlant) => plantsById[userPlant.plantId]).whereType<PlantModel>().toList();

    if (plants.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 170,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: plants.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          if (index == plants.length) {
            return GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => AllPlantsScreen(allPlants: mockPlants, userPlants: userPlants)));
              },
              child: SizedBox(
                width: 140,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Material(
                      color: AppColors.transparent,
                      child: InkWell(
                        splashFactory: NoSplash.splashFactory,
                        borderRadius: BorderRadius.circular(35),
                        splashColor: context.isDarkMode ? AppColors.youngNight : AppColors.grey,
                        highlightColor: context.isDarkMode ? AppColors.youngNight : AppColors.grey,
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => AllPlantsScreen(allPlants: mockPlants, userPlants: userPlants)));
                        },
                        child: Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.greenColorDark, width: 1.5)),
                          child: const Icon(Icons.arrow_forward_rounded, size: 30, color: AppColors.greenColorDark),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Увидеть все', textAlign: TextAlign.center, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            );
          }

          final plant = plants[index];

          return SizedBox(
            width: 220,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Column(
                children: [
                  Expanded(child: Image.asset(plant.image, width: double.infinity, fit: BoxFit.cover)),
                  Container(
                    width: double.infinity,
                    height: 42,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    color: AppColors.youngNight,
                    child: Text(
                      plant.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
