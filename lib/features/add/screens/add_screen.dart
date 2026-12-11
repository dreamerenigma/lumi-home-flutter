import 'dart:developer';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:lumi_home/common/widgets/overlays/bottom_blur_overlay.dart';
import 'package:lumi_home/core/enum/planting_material_type.dart';
import 'package:lumi_home/core/enum/progress_item_position_type.dart';
import 'package:lumi_home/core/services/journals/journal_firestore_service.dart';
import 'package:lumi_home/features/add/models/add_item_selection_model.dart';
import 'package:lumi_home/features/add/models/add_plant_entry.dart';
import 'package:lumi_home/features/add/widgets/tiles/selected_item_tile.dart';
import 'package:lumi_home/features/journals/screens/journal_details_screen.dart';
import 'package:lumi_home/features/utils/widgets/dividers/logo_divider.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_sizes.dart';
import '../../../utils/constants/app_vectors.dart';
import '../../../utils/helpers/navigation_helper.dart';
import '../../../core/enum/add_item_type.dart';
import '../widgets/inputs/title_input.dart';
import '../widgets/sections/section_block.dart';
import '../widgets/tiles/action_tile_widget.dart';

class AddScreen extends StatefulWidget {
  const AddScreen({super.key});

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  final titleController = TextEditingController();
  final titleKey = GlobalKey<TitleInputState>();
  final Map<String, int> itemQuantities = {};
  final Map<AddItemType, List<AddItemSelectionModel>> selectedCatalogItems = {};
  final List<AddPlantEntryModel> plantEntries = [];
  final GlobalKey titleSectionKey = GlobalKey();
  final GlobalKey plantingSectionKey = GlobalKey();
  final GlobalKey roomSectionKey = GlobalKey();
  final GlobalKey lampSectionKey = GlobalKey();
  final GlobalKey substrateSectionKey = GlobalKey();
  final JournalFirestoreService journalService = JournalFirestoreService();
  int? selectedRoomType;
  int? selectedWateringType;
  bool isSaving = false;

  bool get hasDiaryTitle {
    return titleController.text.trim().isNotEmpty;
  }

  bool get hasPlantingMaterial {
    return (selectedCatalogItems[AddItemType.strain]?.isNotEmpty ?? false) || (selectedCatalogItems[AddItemType.seeds]?.isNotEmpty ?? false) || plantEntries.isNotEmpty;
  }

  bool get hasRoomType {
    return selectedRoomType != null;
  }

  bool get hasLamp {
    return (selectedCatalogItems[AddItemType.lampVeg]?.isNotEmpty ?? false) || (selectedCatalogItems[AddItemType.lampFlower]?.isNotEmpty ?? false);
  }

  bool get hasSubstrate {
    return selectedCatalogItems[AddItemType.substrate]?.isNotEmpty ?? false;
  }

  bool get hasEquipment {
    return hasRoomType && hasLamp && hasSubstrate;
  }

  bool get isDiaryReady {
    return hasDiaryTitle && hasPlantingMaterial && hasRoomType && hasLamp && hasSubstrate;
  }

  String getItemKey(AddItemType type, AddItemSelectionModel item) {
    return '${type.name}_${item.id}';
  }

  Map<String, dynamic> _serializePlantEntry(AddPlantEntryModel entry) {
    return {
      'id': entry.id,
      'plantName': entry.plantName,
      'variety': entry.variety,
      'image': entry.image,
      'materialType': entry.materialType.name,
      'quantity': entry.quantity,
      'description': entry.description,
    };
  }

  Map<String, dynamic> _serializeSelectedItems() {
    return selectedCatalogItems.map((type, items) {
      return MapEntry(
        type.name,
        items.map((item) {
          return {
            'id': item.id,
            'name': item.name,
            'type': item.type,
            'subtitle': item.subtitle,
            'image': item.image,
            'brandName': item.brandName,
            'quantity': itemQuantities[getItemKey(type, item)] ?? 1,
          };
        }).toList(),
      );
    });
  }

  @override
  void initState() {
    super.initState();
    titleController.addListener(_onFormChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      titleKey.currentState?.reset();
    });
  }

  @override
  void dispose() {
    titleController.removeListener(_onFormChanged);
    titleController.dispose();
    super.dispose();
  }

  void _onFormChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> addItem(AddItemType type) async {
    final result = await openAddItemScreen(context, type);

    if (!mounted || result == null) return;

    setState(() {
      if (result is AddPlantEntryModel) {
        plantEntries.add(result);
      } else if (result is AddItemSelectionModel) {
        selectedCatalogItems.putIfAbsent(type, () => []);
        selectedCatalogItems[type]!.add(result);
        itemQuantities[getItemKey(type, result)] = 1;
      }
    });
  }

  Future<void> scrollToSection(GlobalKey key) async {
    final targetContext = key.currentContext;

    if (targetContext == null) return;

    await Scrollable.ensureVisible(targetContext, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut, alignment: 0.05);
  }

  Future<void> _saveDiary() async {
    if (isSaving) return;

    titleKey.currentState?.showError = true;

    final isTitleValid = titleKey.currentState?.validate(null, true) ?? false;

    if (!isTitleValid) {
      await scrollToSection(titleSectionKey);
      return;
    }

    if (!hasPlantingMaterial) {
      await scrollToSection(plantingSectionKey);
      return;
    }

    if (!hasRoomType) {
      await scrollToSection(roomSectionKey);
      return;
    }

    if (!hasLamp) {
      await scrollToSection(lampSectionKey);
      return;
    }

    if (!hasSubstrate) {
      await scrollToSection(substrateSectionKey);
      return;
    }

    final String plantName;

    if (plantEntries.isNotEmpty) {
      plantName = plantEntries.first.plantName;
    } else if (selectedCatalogItems[AddItemType.strain]?.isNotEmpty ?? false) {
      plantName = selectedCatalogItems[AddItemType.strain]!.first.name;
    } else if (selectedCatalogItems[AddItemType.seeds]?.isNotEmpty ?? false) {
      plantName = selectedCatalogItems[AddItemType.seeds]!.first.name;
    } else {
      plantName = '';
    }

    final description = plantEntries.map((entry) => entry.description?.trim() ?? '').where((text) => text.isNotEmpty).join('\n\n');

    setState(() => isSaving = true);

    try {
      final createdJournal = await journalService.createJournal(
        title: titleController.text.trim(),
        plant: plantName,
        description: description,
        plantEntries: plantEntries.map(_serializePlantEntry).toList(),
        selectedItems: _serializeSelectedItems(),
        roomType: selectedRoomType!,
        wateringType: selectedWateringType,
        manufacturer: "Doctor's Choice",
      );

      if (!mounted) return;

      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => JournalDetailsScreen(journal: createdJournal)));

      Get.snackbar('Успешно', 'Дневник успешно создан');
    } catch (error) {
      if (!mounted) return;

      Get.snackbar('Ошибка', 'Не удалось создать дневник. Попробуйте ещё раз.');

      log('Journal creation error: $error');
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                    child: Padding(padding: const EdgeInsets.all(8), child: Icon(Icons.arrow_back_ios_new_rounded, size: 24)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Center(
                    child: Text('Новый дневник', style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500)),
                  ),
                ),
                const SizedBox(width: 44),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                ScrollConfiguration(
                  behavior: NoGlowScrollBehavior(),
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            key: titleSectionKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Название дневника', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.bold, color: context.isDarkMode ? AppColors.white : AppColors.black)),
                                const SizedBox(height: 8),
                                TitleInput(key: titleKey, controller: titleController),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          SectionBlock(
                            key: plantingSectionKey,
                            title: 'Посадочный материал',
                            subtitle: Text('Добавляйте сорта, семена и другие виды посадочного материала', style: TextStyle(color: context.isDarkMode ? AppColors.iconGrey : AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
                            children: [
                              ...buildSelectedItems(AddItemType.strain),
                              ActionTile(icon: AppVectors.strain, title: '+ Добавить сорт', onTap: () => addItem(AddItemType.strain)),
                              ...buildPlantEntries(PlantingMaterialType.seeds),
                              ActionTile(icon: AppVectors.seeds, title: '+ Добавить семена', onTap: () => addItem(AddItemType.seeds)),
                              ...buildPlantEntries(PlantingMaterialType.seedling),
                              ActionTile(icon: AppVectors.seedling, title: '+ Добавить саженец', onTap: () => addItem(AddItemType.seedling)),
                              ...buildPlantEntries(PlantingMaterialType.cutting),
                              ActionTile(icon: AppVectors.cutting, title: '+ Добавить черенок', onTap: () => addItem(AddItemType.cutting)),
                              ...buildPlantEntries(PlantingMaterialType.bulb),
                              ActionTile(icon: AppVectors.bulb, title: '+ Добавить луковицу', onTap: () => addItem(AddItemType.bulb)),
                            ],
                          ),
                          SectionBlock(
                            key: roomSectionKey,
                            title: 'Тип помещения',
                            children: [
                              ActionTile(icon: AppVectors.indoor, title: 'В помещении', isSelected: selectedRoomType == 0, onTap: () => setState(() => selectedRoomType = 0)),
                              ActionTile(icon: AppVectors.outdoor, title: 'Аутодор', isSelected: selectedRoomType == 1, onTap: () => setState(() => selectedRoomType = 1)),
                              ActionTile(icon: AppVectors.greenhouse, title: 'Теплица', isSelected: selectedRoomType == 2, onTap: () => setState(() => selectedRoomType = 2)),
                            ],
                          ),
                          SectionBlock(
                            title: 'Растущие палатки',
                            children: [
                              ...buildSelectedItems(AddItemType.tent),
                              ActionTile(icon: AppVectors.tent, title: '+ Добавить палатку', onTap: () => addItem(AddItemType.tent)),
                            ],
                          ),
                          SectionBlock(
                            key: lampSectionKey,
                            title: 'Лампы для веги',
                            children: [
                              ...buildSelectedItems(AddItemType.lampVeg),
                              ActionTile(icon: AppVectors.lamp, title: '+ Добавить лампу', onTap: () => addItem(AddItemType.lampVeg)),
                            ],
                          ),
                          SectionBlock(
                            title: 'Лампы для цвета',
                            subtitle: Row(
                              children: [
                                Icon(Icons.copy, size: 16, color: context.isDarkMode ? AppColors.white : AppColors.black),
                                const SizedBox(width: 6),
                                Text('Скопировать из Вегетации', style: TextStyle(fontSize: AppSizes.fontSizeSm, color: context.isDarkMode ? AppColors.white : AppColors.black)),
                              ],
                            ),
                            children: [
                              ...buildSelectedItems(AddItemType.lampFlower),
                              ActionTile(icon: AppVectors.lamp, title: '+ Добавить лампу', onTap: () => addItem(AddItemType.lampFlower)),
                            ],
                          ),
                          SectionBlock(
                            title: 'Вентиляторы',
                            children: [
                              ...buildSelectedItems(AddItemType.fan),
                              ActionTile(icon: AppVectors.fan, title: '+ Добавить вентилятор', onTap: () => addItem(AddItemType.fan)),
                            ],
                          ),
                          SectionBlock(
                            title: 'Воздушные фильтры',
                            children: [
                              ...buildSelectedItems(AddItemType.filter),
                              ActionTile(icon: AppVectors.airFilter, title: '+ Добавить воздушный фильтр', onTap: () => addItem(AddItemType.filter)),
                            ],
                          ),
                          SectionBlock(
                            title: 'Кондиционеры',
                            children: [
                              ...buildSelectedItems(AddItemType.airConditioner),
                              ActionTile(icon: AppVectors.airConditioner, title: '+ Добавить кондиционер', onTap: () => addItem(AddItemType.airConditioner)),
                            ],
                          ),
                          SectionBlock(
                            title: 'Тип полива',
                            children: [
                              ActionTile(icon: AppVectors.wateringManual, title: 'Руководство', isSelected: selectedWateringType == 0, onTap: () => setState(() => selectedWateringType = 0)),
                              ActionTile(icon: AppVectors.wateringDrip, title: 'Капля', isSelected: selectedWateringType == 1, onTap: () => setState(() => selectedWateringType = 1)),
                              ActionTile(icon: AppVectors.wateringHydroponics, title: 'Гидропоника', isSelected: selectedWateringType == 2, onTap: () => setState(() => selectedWateringType = 2)),
                              ActionTile(icon: AppVectors.wateringAeroponics, title: 'Аэропоника', isSelected: selectedWateringType == 3, onTap: () => setState(() => selectedWateringType = 3)),
                            ],
                          ),
                          if (selectedWateringType == 1)
                            SectionBlock(
                              title: 'Дождевальные системы',
                              children: [
                                ...buildSelectedItems(AddItemType.dripSystem),
                                ActionTile(
                                  icon: AppVectors.dripSystem,
                                  title: '+ Добавить капельную систему',
                                  onTap: () => addItem(AddItemType.dripSystem),
                                ),
                              ],
                            ),

                          if (selectedWateringType == 2)
                            SectionBlock(
                              title: 'Гидропонные системы',
                              children: [
                                ...buildSelectedItems(AddItemType.hydroponicSystem),
                                ActionTile(
                                  icon: AppVectors.hydroponicSystem,
                                  title: '+ Добавить гидропонную систему',
                                  onTap: () => addItem(AddItemType.hydroponicSystem),
                                ),
                              ],
                            ),
                          SectionBlock(
                            title: 'Контроллеры',
                            children: [
                              ...buildSelectedItems(AddItemType.controller),
                              ActionTile(icon: AppVectors.controller, title: '+ Добавить контроллеры', onTap: () => addItem(AddItemType.controller)),
                            ],
                          ),
                          SectionBlock(
                            key: substrateSectionKey,
                            title: 'Субстраты',
                            children: [
                              ...buildSelectedItems(AddItemType.substrate),
                              ActionTile(icon: AppVectors.substrate, title: '+ Добавить субстраты', onTap: () => addItem(AddItemType.substrate)),
                            ],
                          ),
                          SectionBlock(
                            title: 'Генераторы СО2',
                            children: [
                              ...buildSelectedItems(AddItemType.co2),
                              ActionTile(icon: AppVectors.co2Generator, title: '+ Добавить генераторы СО2', onTap: () => addItem(AddItemType.co2)),
                            ],
                          ),
                          SectionBlock(
                            title: 'Гроубоксы',
                            children: [
                              ...buildSelectedItems(AddItemType.growBox),
                              ActionTile(icon: AppVectors.growBox, title: '+ Добавить гроубокс', onTap: () => addItem(AddItemType.growBox)),
                            ],
                          ),
                          SectionBlock(
                            title: 'Доп. оборудование',
                            children: [
                              ...buildSelectedItems(AddItemType.additionalEquipment),
                              ActionTile(icon: AppVectors.additionalEquipment, title: '+ Добавить доп. оборудование', onTap: () => addItem(AddItemType.additionalEquipment)),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Text(
                                    'Прогресс завершения дневника',
                                    style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: 17, fontWeight: FontWeight.w400),
                                  ),
                                ),
                                Row(
                                  children: [
                                    buildProgressItem(title: 'Название Дневника', isCompleted: hasDiaryTitle, position: ProgressItemPositionType.first, onTap: () => scrollToSection(titleSectionKey)),
                                    const SizedBox(width: 1.5),
                                    buildProgressItem(title: 'Сорта', isCompleted: hasPlantingMaterial, position: ProgressItemPositionType.middle, onTap: () => scrollToSection(plantingSectionKey)),
                                    const SizedBox(width: 1.5),
                                    buildProgressItem(
                                      title: 'Оборудование',
                                      isCompleted: hasEquipment,
                                      position: ProgressItemPositionType.last,
                                      onTap: () {
                                        if (!hasRoomType) {
                                          scrollToSection(roomSectionKey);
                                        } else if (!hasLamp) {
                                          scrollToSection(lampSectionKey);
                                        } else if (!hasSubstrate) {
                                          scrollToSection(substrateSectionKey);
                                        } else {
                                          scrollToSection(roomSectionKey);
                                        }
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 32),
                                if (!isDiaryReady) ...[
                                  Container(
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    alignment: Alignment.center,
                                    child: Text('Чтобы сохранить ваш дневник, заполните все обязательные поля', textAlign: TextAlign.center, style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                                  ),
                                ] else ...[
                                  buildDiaryReadyMessage(),
                                ],
                                const SizedBox(height: 8),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: isSaving ? null : _saveDiary,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: AppColors.primaryDark,
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                      side: BorderSide.none,
                                    ),
                                    child: Text('Сохранить', style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Container(
                                  alignment: Alignment.center,
                                  child: Text('Черновик сохранен', style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 25),
                          const LogoDivider(),
                          const SizedBox(height: 25),
                        ],
                      ),
                    ),
                  ),
                ),
                const BottomBlurOverlay(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> buildSelectedItems(AddItemType type) {
    final items = selectedCatalogItems[type] ?? [];
    final showQuantityControls = {AddItemType.strain, AddItemType.seeds}.contains(type);

    return items.map((item) {
      final key = getItemKey(type, item);

      return SelectedItemTile(
        key: ValueKey(key),
        name: item.name,
        brandName: item.brandName,
        image: item.image,
        quantity: itemQuantities[key] ?? 1,
        showQuantityControls: showQuantityControls,
        onQuantityChanged: (quantity) {
          setState(() {
            itemQuantities[key] = quantity;
          });
        },
        onDelete: () {
          setState(() {
            selectedCatalogItems[type]?.remove(item);
            itemQuantities.remove(key);
          });
        },
      );
    }).toList();
  }

  List<Widget> buildPlantEntries(PlantingMaterialType type) {
    final entries = plantEntries.where((entry) => entry.materialType == type).toList();

    return entries.map((entry) {
      return Container(
        key: ValueKey(entry.id),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.isDarkMode ? AppColors.youngNight : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.isDarkMode ? AppColors.softNight : AppColors.lightGrey),
        ),
        child: Row(
          children: [
            buildPlantEntryImage(entry.image),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.plantName,
                    style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500),
                    maxLines: 1,
                  ),
                  if (entry.variety != null && entry.variety!.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text('Сорт: ${entry.variety}', style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
                  ],
                  const SizedBox(height: 3),
                  Text('Количество: ${entry.quantity}', style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
                ],
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  plantEntries.remove(entry);
                });
              },
              icon: const Icon(Icons.delete_outline_rounded, size: 25, color: AppColors.buttonRed),
            ),
          ],
        ),
      );
    }).toList();
  }

  Widget buildPlantEntryImage(String? image) {
    if (image == null || image.isEmpty) {
      return _buildPlantPlaceholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(image, width: 44, height: 44, fit: BoxFit.cover, errorBuilder: (_, _, _) => _buildPlantPlaceholder()),
    );
  }

  Widget _buildPlantPlaceholder() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(color: AppColors.softNight, borderRadius: BorderRadius.circular(10)),
      child: const Icon(Icons.eco_outlined, size: 28, color: AppColors.steelGrey),
    );
  }

  Widget buildDiaryReadyMessage() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.yellow, borderRadius: BorderRadius.circular(16)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(AppVectors.cup, width: 40, height: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Хорошая работа! Однако, если вы предоставите немного больше информации, мы будем рады увидеть ваш Дневник в конкурсе Дневник месяца.',
              style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildProgressItem({required String title, required bool isCompleted, required VoidCallback onTap, required ProgressItemPositionType position}) {
    final borderRadius = switch (position) {
      ProgressItemPositionType.first => const BorderRadius.horizontal(left: Radius.circular(12)),
      ProgressItemPositionType.middle => BorderRadius.zero,
      ProgressItemPositionType.last => const BorderRadius.horizontal(right: Radius.circular(12)),
    };

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          decoration: BoxDecoration(color: isCompleted ? AppColors.community : AppColors.accentYellow, borderRadius: borderRadius),
          alignment: Alignment.center,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ),
    );
  }
}
