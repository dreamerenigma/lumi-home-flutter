import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lumi_home/common/widgets/animations/scale_on_tap.dart';
import 'package:lumi_home/common/widgets/dividers/custom_divider.dart';
import 'package:lumi_home/common/widgets/switches/custom_switch.dart';
import 'package:lumi_home/core/enum/plant_timeline_event_type.dart';
import 'package:lumi_home/features/personalization/widgets/dialogs/tools_bottom_dialog.dart';
import 'package:lumi_home/features/plants/models/plant_model.dart';
import 'package:lumi_home/features/plants/models/plant_timeline_event_model.dart';
import 'package:lumi_home/features/plants/models/user_plant_model.dart';
import 'package:lumi_home/features/plants/screens/plant_image_viewer_screen.dart';
import 'package:lumi_home/features/plants/widgets/bars/plant_details_bottom_bar.dart';
import 'package:lumi_home/features/plants/widgets/buttons/scale_on_tap_button.dart';
import 'package:lumi_home/features/plants/widgets/dialogs/plant_info_bottom_sheet_dialog.dart';
import 'package:lumi_home/features/plants/widgets/popups/plant_popup_menu.dart';
import 'package:lumi_home/features/utils/widgets/dividers/logo_divider.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import 'package:lumi_home/utils/helpers/date_util.dart';
import 'package:material_ui/material_ui.dart';

class PlantDetailsScreen extends StatefulWidget {
  final PlantModel plant;
  final UserPlantModel? userPlant;

  const PlantDetailsScreen({
    super.key,
    required this.plant,
    this.userPlant,
  });

  @override
  State<PlantDetailsScreen> createState() => _PlantDetailsScreenState();
}

class _PlantDetailsScreenState extends State<PlantDetailsScreen> with SingleTickerProviderStateMixin {
  late TabController tabController;
  bool isWateringEnabled = true;
  bool isFertilizingEnabled = false;

  String _formatTimelineDate(DateTime date) {
    return DateFormat('d MMMM yyyy', 'ru').format(date);
  }

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  void _openImageViewer(PlantModel plant) {
    final rawImages = plant.images;
    final List<String> images = rawImages.whereType<String>().toList();

    if (images.isEmpty) {
      images.add(plant.image);
    }

    if (images.isEmpty) return;

    Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlantImageViewerScreen(images: images), fullscreenDialog: true));
  }

  void _addPlantToGarden(PlantModel plant) {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildPlantHeader(widget.plant, widget.userPlant),
          _buildTabs(),
          Expanded(
            child: ScrollConfiguration(
              behavior: NoGlowScrollBehavior(),
              child: TabBarView(
                controller: tabController,
                children: [
                  _buildNotesTab(),
                  _buildCareTab(),
                  _buildInfoTab(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: widget.userPlant == null
        ? PlantDetailsBottomBar(
            cameraIcon: AppVectors.camera,
            shareIcon: AppVectors.share,
            onNew: () {},
            onShare: () {},
            onAddToGarden: () {},
          )
        : null,
    );
  }

  Widget _buildPlantHeader(PlantModel plant, UserPlantModel? userPlant) {
    final topPadding = MediaQuery.of(context).padding.top;
    final isAddedToGarden = userPlant != null;

    return SizedBox(
      height: 250,
      width: double.infinity,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          _openImageViewer(plant);
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(plant.image, fit: BoxFit.cover),
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.black.withAlpha(70), AppColors.transparent, AppColors.black.withAlpha(180)],
                  ),
                ),
              ),
            ),
            Positioned(
              top: topPadding + 8,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildCircleButton(onTap: () => Navigator.pop(context)),
                  if (isAddedToGarden)
                    _buildHeaderActionButton(
                      child: PlantPopupMenu(
                        onOpen: () {},
                        onEdit: () {},
                        onWater: () {},
                        onDelete: () {},
                        icon: Icons.more_horiz,
                        offset: const Offset(0, 12),
                      ),
                    )
                  else
                    _buildHeaderActionButton(
                      child: IconButton(
                        onPressed: () {
                          _addPlantToGarden(plant);
                        },
                        icon: const Icon(Icons.settings, color: AppColors.white),
                      ),
                    ),
                ],
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(plant.name, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeGl, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 18, color: AppColors.white),
                      const SizedBox(width: 6),
                      Text(DateUtil.formatDate(userPlant?.addedAt), style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLm, fontWeight: FontWeight.w400)),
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

  Widget _buildHeaderActionButton({required Widget child}) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(color: AppColors.black.withValues(alpha: 0.5), shape: BoxShape.circle),
      child: child,
    );
  }

  Widget _buildCircleButton({required VoidCallback onTap}) {
    return Material(
      color: AppColors.black.withValues(alpha: 0.5),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: SvgPicture.asset(AppVectors.arrowLeft, width: 20, height: 20, colorFilter: ColorFilter.mode(AppColors.white, BlendMode.srcIn)),
          ),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TabBar(
        controller: tabController,
        dividerColor: AppColors.transparent,
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.darkGrey,
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStateProperty.all(AppColors.transparent),
        tabs: const [
          Tab(text: 'Заметки'),
          Tab(text: 'Уход'),
          Tab(text: 'Инфо о раст.'),
        ],
      ),
    );
  }

  Widget _buildNotesTab() {
    final events = [
      PlantTimelineEventModel(date: widget.userPlant!.addedAt, type: PlantTimelineEventType.added, title: 'Добавлено растение'),
      PlantTimelineEventModel(date: DateTime(2026, 12, 5), type: PlantTimelineEventType.watered, title: 'Полив растения'),
      PlantTimelineEventModel(date: DateTime(2026, 12, 8), type: PlantTimelineEventType.note, title: 'Добавлена заметка'),
    ];

    events.sort((a, b) => b.date.compareTo(a.date));

    return Column(
      children: [
        Expanded(
          child: ScrollConfiguration(
            behavior: NoGlowScrollBehavior(),
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(top: 14),
              child: Column(
                children: [
                  for (int i = 0; i < events.length; i++)
                    _buildTimelineItem(event: events[i], isLast: i == events.length - 1),
                  const LogoDivider(),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ),
        _buildNotesActions(),
      ],
    );
  }

  Widget _buildTimelineItem({required PlantTimelineEventModel event, required bool isLast}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 19,
              child: Column(
                children: [
                  SvgPicture.asset(AppVectors.time, width: 19, height: 19, colorFilter: const ColorFilter.mode(AppColors.steelGrey, BlendMode.srcIn)),
                  if (isLast)
                    Container(width: 2, height: 230, color: AppColors.steelGrey)
                  else
                    Expanded(child: Container(width: 2, color: AppColors.steelGrey)),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_formatTimelineDate(event.date), style: TextStyle(color: AppColors.darkGrey, fontSize: 15, fontWeight: FontWeight.w400)),
                    const SizedBox(height: 10),
                    if (event.type == PlantTimelineEventType.added)
                      _buildAddedPlantCard()
                    else
                      _buildTimelineEventCard(event),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddedPlantCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Добавлено растение', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500))),
              GestureDetector(
                child: const Icon(Icons.more_horiz, size: 28, color: AppColors.darkGrey),
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset(widget.plant.image, width: double.infinity, height: 150, fit: BoxFit.cover)),
        ],
      ),
    );
  }

  Widget _buildTimelineEventCard(PlantTimelineEventModel event) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          if (event.type == PlantTimelineEventType.watered) ...[
            SvgPicture.asset(AppVectors.waterCalculator, width: 22, height: 22, colorFilter: const ColorFilter.mode(AppColors.lightBlue, BlendMode.srcIn)),
            const SizedBox(width: 12),
          ],
          Expanded(child: Text(event.title, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500))),
          if (event.type == PlantTimelineEventType.watered)
            GestureDetector(
              child: const Icon(Icons.more_horiz, color: AppColors.darkGrey, size: 28),
              onTap: () {},
            ),
        ],
      ),
    );
  }

  Widget _buildNotesActions() {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(color: AppColors.bottomDialogGreenDark),
      child: Row(
        children: [
          Expanded(
            child: ScaleOnTapButton(
              onTap: () {},
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.greenColorDark,
                    foregroundColor: AppColors.transparent,
                    splashFactory: NoSplash.splashFactory,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                    side: BorderSide.none,
                  ),
                  child: Text('Добавить заметки', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ScaleOnTapButton(
              onTap: () {},
              child: SizedBox(
                height: 48,
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.transparent,
                    foregroundColor: AppColors.bottomDialogGreenDark,
                    splashFactory: NoSplash.splashFactory,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    side: const BorderSide(color: AppColors.greenColor, width: 1),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                  ),
                  child: Text('Диагноз', style: TextStyle(color: AppColors.greenColor, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTab() {
    final plant = widget.plant;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(plant.name, style: TextStyle(fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.w400)),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(plant.latinName, style: TextStyle(color: AppColors.borderSecondary, fontSize: 15, fontWeight: FontWeight.w400, fontStyle: FontStyle.italic)),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {},
                child: SvgPicture.asset(AppVectors.speakerFilled, width: 17, height: 17, colorFilter: ColorFilter.mode(AppColors.blueGreen, BlendMode.srcIn)),
              ),
            ],
          ),
          const SizedBox(height: 5),
          GestureDetector(
            onTap: () {
              showPlantInfoBottomSheetDialog(context, plant);
            },
            child: Text('Читать далее', style: TextStyle(color: AppColors.blueGreen, fontSize: 15, fontWeight: FontWeight.w400)),
          ),
          const SizedBox(height: 35),
          _buildPlantGallery(plant.images.isNotEmpty ? plant.images : [plant.image]),
        ],
      ),
    );
  }

  Widget _buildPlantGallery(List<String> images) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Изображения', style: TextStyle(fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.w600)),
            GestureDetector(
              onTap: () {},
              child: Icon(Icons.more_horiz, size: 28, color: AppColors.buttonDisabled),
            ),
          ],
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 180,
          child: ScrollConfiguration(
            behavior: NoGlowScrollBehavior(),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: images.length,
              separatorBuilder: (context, index) {
                return const SizedBox(width: 12);
              },
              itemBuilder: (context, index) {
                return _buildGalleryImage(images[index]);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGalleryImage(String image) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 130,
        height: 200,
        child: Image.asset(
          image,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(color: AppColors.youngNight, alignment: Alignment.center, child: const Icon(Icons.image_not_supported_outlined, size: 30));
          },
        ),
      ),
    );
  }

  Widget _buildCareTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('График ухода', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500))),
              GestureDetector(
                child: const Icon(Icons.more_horiz, size: 28, color: AppColors.grey),
                onTap: () {
                  showToolsBottomDialog(context, showIncorrectIdentification: true);
                },
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(14)),
            child: Column(
              children: [
                _buildCareOption(
                  icon: AppVectors.waterCalculator,
                  iconSize: 25,
                  title: 'Вода',
                  subtitle: 'Каждые 21 день в декабре',
                  switchValue: isWateringEnabled,
                  onSwitchChanged: (value) {
                    setState(() {
                      isWateringEnabled = value;
                    });
                  },
                ),
                CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 10, bottom: 10, color: AppColors.softNight),
                _buildCareOption(
                  icon: AppVectors.fertilizers,
                  iconSize: 29,
                  title: 'Удобрение',
                  subtitle: 'Не обязательно в декабре',
                  switchValue: isFertilizingEnabled,
                  onSwitchChanged: (value) {
                    setState(() {
                      isFertilizingEnabled = value;
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          Row(
            children: [
              Expanded(child: Text('Инструменты ухода', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500))),
              GestureDetector(
                child: const Icon(Icons.more_horiz, color: AppColors.grey, size: 28),
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildCareTools(),
          const SizedBox(height: 20),
          _buildGuide()
        ],
      ),
    );
  }

  Widget _buildCareOption({
    required String icon,
    required String title,
    required String subtitle,
    required bool switchValue,
    required ValueChanged<bool> onSwitchChanged,
    double iconSize = 21,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: AppColors.darkBackground, shape: BoxShape.circle),
            child: Center(child: SvgPicture.asset(icon, width: iconSize, height: iconSize, colorFilter: ColorFilter.mode(AppColors.steelGrey, BlendMode.srcIn))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                const SizedBox(height: 5),
                Text(subtitle, style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          CustomSwitch(value: switchValue, onChanged: onSwitchChanged, activeColor: AppColors.greenColorDark, switchWidth: 46, switchHeight: 30, thumbSize: 23, thumbPadding: 3),
        ],
      ),
    );
  }

  Widget _buildCareTools() {
    return Column(
      children: [
        _buildPlantSettingsCard(),
        const SizedBox(height: 12),
        _buildWaterCalculatorCard(),
        const SizedBox(height: 12),
        _buildCareToolCard(
          icon: AppVectors.sun,
          title: 'Люксометр',
          subtitle: 'Определите наилучшее место для роста с помощью измерения освещённости',
          buttonText: 'Проверить',
          onTap: () {},
        ),
        const SizedBox(height: 12),
        _buildCareToolCard(
          icon: AppVectors.plant,
          title: 'Инструмент ухода',
          subtitle: 'Описание инструмента ухода',
          buttonText: 'Проверить',
          onTap: () {},
        ),
        const SizedBox(height: 12),
        _buildCareToolCard(
          icon: AppVectors.lampBulb,
          title: 'Дополнительный инструмент',
          subtitle: 'Описание дополнительного инструмента',
          buttonText: 'Проверить',
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildPlantSettingsCard() {
    return Container(
      decoration: BoxDecoration(color: AppColors.info.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.only(top: 2), child: SvgPicture.asset(AppVectors.infoFilled, width: 17, height: 17)),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Проверка ухода обновит настройки вашего растения, помогая нам предложить индивидуальнеы советы по уходу.', style: TextStyle(color: AppColors.white, fontSize: 15, fontWeight: FontWeight.w400, height: 1.5)),
                  const SizedBox(height: 8),
                  Text('Просмотреть настройки растения', style: TextStyle(color: AppColors.greenColorDark, fontSize: 15, fontWeight: FontWeight.w400)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaterCalculatorCard() {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {},
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(8)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Калькулятор воды', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(child: Text('≈229ml (7,7oz) воды на одно поливание', style: TextStyle(color: AppColors.greenColorDark, fontSize: 17, fontWeight: FontWeight.w600, height: 1.5))),
                  const SizedBox(width: 5),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(color: AppColors.circleGreenDark, borderRadius: BorderRadius.circular(30)),
                    child: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.darkGrey),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCareToolCard({required String icon, required String title, required String subtitle, required String buttonText, required VoidCallback onTap}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(14)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.asset(icon, width: 26, height: 26),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.w600)),
                const SizedBox(height: 5),
                Text(subtitle, style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.3)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onTap,
            child: ScaleOnTap(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                decoration: BoxDecoration(color: AppColors.greenColor, borderRadius: BorderRadius.circular(35)),
                child: Text(buttonText, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuide() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('Гиды', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500))),
            GestureDetector(
              onTap: () {},
              child: const Icon(Icons.more_horiz, size: 28, color: AppColors.grey),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _buildSmallCareCard(
                icon: AppVectors.waterCalculator,
                title: 'Полив в декабре',
                subtitle: 'Каждые 30 дней',
                onTap: () {},
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSmallCareCard(
                icon: AppVectors.fertilizers,
                iconColor: AppColors.blueGreen,
                iconSize: 30,
                title: 'Удобрение',
                subtitle: 'Один раз весной',
                onTap: () {},
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildWideCareCard(
          icon: AppVectors.flower,
          iconColor: AppColors.greenColorDark,
          iconSize: 30,
          title: 'Распространение',
          subtitle: 'Порезы',
          onTap: () {},
        ),
        const SizedBox(height: 12),
        _buildWideCareCard(
          icon: AppVectors.reproduction,
          iconColor: AppColors.buttonRed,
          iconSize: 30,
          title: 'Размножение',
          subtitle: 'Рання весна, осень',
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildSmallCareCard({required String icon, required String title, required String subtitle, required VoidCallback onTap, Color? iconColor, double iconSize = 25}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SvgPicture.asset(icon, width: iconSize, height: iconSize, colorFilter: iconColor != null ? ColorFilter.mode(iconColor, BlendMode.srcIn) : null),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(color: AppColors.circleGreenDark, shape: BoxShape.circle),
                  child: const Icon(Icons.keyboard_arrow_right_rounded, size: 23, color: AppColors.white),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(title, style: TextStyle(color: AppColors.buttonDisabled, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
            const SizedBox(height: 2),
            Text(subtitle, style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: 17, fontWeight: FontWeight.w400, height: 1.3)),
          ],
        ),
      ),
    );
  }

  Widget _buildWideCareCard({required String icon, required String title, required String subtitle, required VoidCallback onTap, Color? iconColor, double iconSize = 25}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            SvgPicture.asset(icon, width: iconSize, height: iconSize, colorFilter: iconColor != null ? ColorFilter.mode(iconColor, BlendMode.srcIn) : null),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 5),
                  Text(subtitle, style: TextStyle(color: AppColors.grey, fontSize: 15, fontWeight: FontWeight.w400, height: 1.3)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(color: AppColors.circleGreenDark, shape: BoxShape.circle),
              child: const Icon(Icons.keyboard_arrow_right_rounded, size: 23, color: AppColors.white),
            ),
          ],
        ),
      ),
    );
  }
}
