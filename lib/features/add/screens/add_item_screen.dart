import 'dart:async';
import 'dart:developer';
import 'package:flutter_svg/svg.dart';
import 'package:lumi_home/common/widgets/dividers/custom_divider.dart';
import 'package:lumi_home/core/enum/planting_material_type.dart';
import 'package:lumi_home/features/add/models/add_item_selection_model.dart';
import 'package:lumi_home/features/add/models/add_plant_entry.dart';
import 'package:lumi_home/features/add/services/plant_search_service.dart';
import 'package:lumi_home/features/add/widgets/dialogs/add_custom_brand_dialog.dart';
import 'package:lumi_home/features/plants/models/plant_model.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/utils/constants/app_images.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_sizes.dart';
import '../../../utils/helpers/db_helper.dart';
import '../../../core/enum/add_item_type.dart';
import '../models/brand_model.dart';
import '../models/item_model.dart';

class AddItemScreen extends StatefulWidget {
  final AddItemType type;

  const AddItemScreen({
    super.key,
    required this.type,
  });

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final TextEditingController controller = TextEditingController();
  final TextEditingController varietyController = TextEditingController();
  final TextEditingController quantityController = TextEditingController(text: '1');
  final TextEditingController descriptionController = TextEditingController();
  final FocusNode varietyFocusNode = FocusNode();
  final FocusNode quantityFocusNode = FocusNode();
  final PlantSearchService plantSearchService = PlantSearchService();
  final Map<String, Future<String?>> plantImageCache = {};
  List<PlantModel> plantResults = [];
  List<BrandModel> brands = [];
  List<ItemModel> items = [];
  PlantModel? selectedPlant;
  BrandModel? selectedBrand;
  bool isSearchingPlants = false;
  String? error;
  Timer? searchDebounce;

  bool get isPlantMaterial {
    return {
      AddItemType.seeds,
      AddItemType.seedling,
      AddItemType.cutting,
      AddItemType.bulb,
    }.contains(widget.type);
  }

  List<ItemModel> get filteredItems {
    final query = controller.text.toLowerCase();
    if (query.isEmpty) return items;
    return items.where((item) => item.name.toLowerCase().contains(query) || (item.subtitle).toLowerCase().contains(query)).toList();
  }

  List<BrandModel> get filteredBrands {
    final query = controller.text.toLowerCase();

    if (query.isEmpty) return brands;
    return brands.where((brand) {
      return brand.name.toLowerCase().contains(query);
    }).toList();
  }

  PlantingMaterialType get materialType {
    switch (widget.type) {
      case AddItemType.seeds:
        return PlantingMaterialType.seeds;
      case AddItemType.seedling:
        return PlantingMaterialType.seedling;
      case AddItemType.cutting:
        return PlantingMaterialType.cutting;
      case AddItemType.bulb:
        return PlantingMaterialType.bulb;
      default:
        throw StateError('Неподдерживаемый тип посадочного материала');
    }
  }

  @override
  void initState() {
    super.initState();
    controller.addListener(() {
      if (isPlantMaterial) {
        onPlantSearchChanged();
      } else {
        setState(() {});
      }
    });
    if (!isPlantMaterial) {
      loadBrands();
    }
  }

  @override
  void dispose() {
    searchDebounce?.cancel();
    controller.dispose();
    varietyController.dispose();
    plantSearchService.dispose();
    quantityController.dispose();
    descriptionController.dispose();
    varietyFocusNode.dispose();
    quantityFocusNode.dispose();
    super.dispose();
  }

  Future<void> loadBrands() async {
    final db = await DBHelper.getDatabase();
    final type = widget.type.dbType;
    final brandRows = await db.query('brands', where: 'LOWER(type) = ?', whereArgs: [type], orderBy: 'name ASC');

    if (!mounted) return;

    setState(() {
      brands = brandRows.map((b) => BrandModel.fromJson(b)).toList();
    });
  }

  Future<void> loadItems(BrandModel brand) async {
    final db = await DBHelper.getDatabase();
    final rows = await db.query('items', where: 'brandId = ? AND type = ?', whereArgs: [brand.id, widget.type.dbType]);

    if (!mounted) return;

    setState(() {
      items = rows.map((e) => ItemModel.fromJson(e)).toList();
      selectedBrand = brand;
    });
  }

  Future<String?> getPlantImage(PlantModel plant) {
    return plantImageCache.putIfAbsent(plant.id, () => plantSearchService.getPlantImage(plant.id));
  }

  void validate() {
    if (controller.text.trim().isEmpty) {
      setState(() => error = 'Поле не может быть пустым');
    } else {
      setState(() => error = null);
    }
  }

  Future<void> submitPlant() async {
    if (selectedPlant == null) {
      setState(() {
        error = 'Выберите растение';
      });
      return;
    }

    final quantity = int.tryParse(quantityController.text.trim());

    if (quantity == null || quantity <= 0) {
      setState(() {
        error = 'Укажите корректное количество';
      });
      return;
    }

    final image = await getPlantImage(selectedPlant!);

    if (!mounted) return;

    final entry = AddPlantEntryModel(
      id: selectedPlant!.id,
      plantName: selectedPlant!.latinName,
      variety: varietyController.text.trim().isEmpty ? null : varietyController.text.trim(),
      image: image,
      materialType: materialType,
      quantity: quantity,
      description: descriptionController.text.trim().isEmpty ? null : descriptionController.text.trim(),
    );

    Navigator.pop(context, entry);
  }

  void onPlantSearchChanged() {
    searchDebounce?.cancel();

    final query = controller.text.trim();

    setState(() {
      selectedPlant = null;
      error = null;
    });

    if (query.length < 2) {
      setState(() {
        plantResults = [];
        isSearchingPlants = false;
      });
      return;
    }

    searchDebounce = Timer(
      const Duration(milliseconds: 400), () async {
        if (!mounted) return;

        setState(() {
          isSearchingPlants = true;
        });

        try {
          final results = await plantSearchService.searchPlants(query);

          if (!mounted || controller.text.trim() != query) return;

          setState(() {
            plantResults = results;
            isSearchingPlants = false;
          });
        } catch (e) {
          if (!mounted) return;

          setState(() {
            plantResults = [];
            isSearchingPlants = false;
            error = 'Не удалось загрузить растения. Попробуйте ещё раз.';
          });
        }
      },
    );
  }

  void selectItem(ItemModel item) {
    final isLight = {AddItemType.lampVeg, AddItemType.lampFlower}.contains(widget.type);

    final result = AddItemSelectionModel(
      id: item.id,
      name: isLight && item.subtitle.isNotEmpty ? item.subtitle : item.title,
      type: widget.type.dbType,
      subtitle: isLight ? null : (item.subtitle.isEmpty ? null : item.subtitle),
      image: selectedBrand?.image ?? item.image,
      brandName: selectedBrand?.name,
    );

    Navigator.pop(context, result);
  }

  void selectBrand(BrandModel brand) {
    setState(() {
      selectedBrand = brand;
    });

    loadItems(brand);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = filteredBrands;
    final popularBrands = filtered.where((b) => b.isPopular).toList();
    final allBrands = filtered;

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
                    onTap: () => Navigator.pop(context),
                    child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.arrow_back_ios_new_rounded, size: 25)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(child: Center(child: Text(widget.type.title, style: TextStyle(fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500)))),
                const SizedBox(width: 44),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              height: 48,
              child: TextSelectionTheme(
                data: TextSelectionThemeData(
                  cursorColor: AppColors.primary,
                  selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
                  selectionHandleColor: AppColors.primary,
                ),
                child: TextField(
                  controller: controller,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Поиск...',
                    hintStyle: TextStyle(color: context.isDarkMode ? AppColors.darkGrey : AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                    errorText: error,
                    filled: true,
                    fillColor: AppColors.circleGreenDark,
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.dividerGreenDark, width: 1.5)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.primary, width: 1.5)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    suffixIcon: controller.text.isNotEmpty
                      ? GestureDetector(
                          onTap: () {
                            controller.clear();
                            setState(() => error = null);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            margin: const EdgeInsets.only(right: 2, top: 11, bottom: 11),
                            decoration: BoxDecoration(color: context.isDarkMode ? AppColors.darkerGrey : AppColors.lightGrey, shape: BoxShape.circle),
                            child: Icon(Icons.close_rounded, size: 16, color: context.isDarkMode ? AppColors.white : AppColors.black),
                          ),
                        )
                      : null,
                  ),
                  style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final brandName = await showAddCustomBrandDialog(context);

                  if (!mounted || brandName == null || brandName.isEmpty) {
                    return;
                  }

                  log('Пользовательский бренд: $brandName');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.dialogGreenDark,
                  foregroundColor: AppColors.steelGrey,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  side: BorderSide.none,
                  splashFactory: NoSplash.splashFactory,
                ),
                child: Text('Добавить пользовательский', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: isPlantMaterial
              ? buildPlantSearchResults()
              : controller.text.trim().isNotEmpty && filtered.isEmpty
                ? buildEmptySearchState()
                : ScrollConfiguration(
                    behavior: NoGlowScrollBehavior(),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (selectedBrand == null) ...[
                            if (popularBrands.isNotEmpty) ...[
                              Text('Популярный', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                              const SizedBox(height: 8),
                              ...popularBrands.map((brand) => GestureDetector(
                                onTap: () => selectBrand(brand),
                                child: Container(
                                  margin: const EdgeInsets.symmetric(vertical: 4),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: context.isDarkMode ? AppColors.greenCardDark : AppColors.lightGrey,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      buildImage(brand.image),
                                      const SizedBox(width: 12),
                                      Text(brand.name, style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                              )),
                            ],
                            Text('Все', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                            const SizedBox(height: 8),
                            ...allBrands.map((brand) => GestureDetector(
                              onTap: () => selectBrand(brand),
                              child: Container(
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: context.isDarkMode ? AppColors.greenCardDark : AppColors.lightGrey, borderRadius: BorderRadius.circular(12)),
                                child: Row(
                                  children: [
                                    buildImage(brand.image),
                                    const SizedBox(width: 12),
                                    Text(brand.name, style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
                                  ],
                                ),
                              ),
                            )),
                          ] else ...[
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.zero,
                              itemCount: filteredItems.length,
                              separatorBuilder: (context, index) => CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 5, bottom: 5, color: context.isDarkMode ? AppColors.dividerGreenDark : AppColors.lightGrey),
                              itemBuilder: (context, index) {
                                final item = filteredItems[index];

                                return GestureDetector(
                                  onTap: () => selectItem(item),
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(vertical: 4),
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      children: [
                                        buildImage(item.image),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            item.name,
                                            style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                          if (selectedBrand == null)
                            const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: context.isDarkMode ? AppColors.circleGreenDark : AppColors.white,
          border: Border(top: BorderSide(color: context.isDarkMode ? AppColors.dialogGreenDark : AppColors.lightGrey, width: 1)),
        ),
        padding: const EdgeInsets.only(left: 20, right: 12, top: 20, bottom: 20),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isPlantMaterial ? selectedPlant == null ? null : submitPlant : () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.greenColorDark,
              foregroundColor: AppColors.black,
              disabledBackgroundColor: AppColors.disabledButtonDark,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              side: BorderSide.none,
            ),
            child: Text(
              isPlantMaterial ? 'Добавить' : 'Закрыть',
              style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildEmptySearchState() {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(AppVectors.emptyPlant, width: 120, height: 120),
          const SizedBox(height: 16),
          Text(
            'Результат пустой, пожалуйста, используйте собственное имя.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }

  Widget buildImage(String? image, {String? brandImage}) {
    if (image != null && image.isNotEmpty) {
      if (image.startsWith('http')) {
        return Image.network(image, width: 40, height: 40, fit: BoxFit.cover);
      }
      return Image.asset(image, width: 40, height: 40, fit: BoxFit.cover);
    }

    if (brandImage != null) {
      return Image.asset(brandImage, width: 40, height: 40, fit: BoxFit.cover);
    }

    return Image.asset(AppImages.strain, width: 40, height: 40);
  }

  Widget buildPlantImage(PlantModel plant) {
    return FutureBuilder<String?>(
      future: getPlantImage(plant),
      builder: (context, snapshot) {
        final imageUrl = snapshot.data;

        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: context.isDarkMode ? AppColors.blackGrey : AppColors.lightGrey, borderRadius: BorderRadius.circular(10)),
            child: const Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: AppColors.greenColorDark, strokeWidth: 2))),
          );
        }

        if (imageUrl == null || imageUrl.isEmpty) {
          return buildPlantPlaceholder();
        }

        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(imageUrl, width: 40, height: 40, fit: BoxFit.cover, errorBuilder: (_, _, _) => buildPlantPlaceholder()),
        );
      },
    );
  }

  Widget buildPlantPlaceholder() {
    return ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset(AppImages.strain, width: 44, height: 44, fit: BoxFit.cover));
  }

  Widget buildPlantSearchResults() {
    if (isSearchingPlants) {
      return const Center(child: CircularProgressIndicator(color: AppColors.greenColorDark, strokeWidth: 3));
    }

    if (selectedPlant != null) {
      return buildSelectedPlantForm();
    }

    if (plantResults.isEmpty) {
      return Center(
        child: Text(
          controller.text.trim().length < 2 ? 'Введите название растения' : 'Растения не найдены',
          style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500),
        ),
      );
    }

    return ScrollConfiguration(
      behavior: NoGlowScrollBehavior(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: plantResults.length,
        itemBuilder: (context, index) {
          final plant = plantResults[index];

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedPlant = plant;
                error = null;
                plantResults = [];
              });
            },
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 5),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: selectedPlant?.id == plant.id ? AppColors.blackGrey : context.isDarkMode ? AppColors.greenCardDark : AppColors.lightGrey,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  buildPlantImage(plant),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plant.name,
                          style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          plant.latinName,
                          style: TextStyle(color: context.isDarkMode ? AppColors.darkGrey : AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400, fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                  ),
                  if (selectedPlant?.id == plant.id)
                    Icon(Icons.check_circle, size: 25, color: AppColors.primary),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildSelectedPlantForm() {
    final plant = selectedPlant!;

    return ScrollConfiguration(
      behavior: NoGlowScrollBehavior(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                buildPlantImage(plant),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plant.name,
                        style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      Text(plant.latinName, style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500, fontStyle: FontStyle.italic)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      selectedPlant = null;
                    });
                  },
                  icon: Icon(Icons.close_rounded, size: 25, color: AppColors.iconGrey),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Сорт'),
            const SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: TextSelectionTheme(
                data: TextSelectionThemeData(
                  cursorColor: AppColors.primary,
                  selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
                  selectionHandleColor: AppColors.primary,
                ),
                child: TextField(
                  controller: varietyController,
                  focusNode: varietyFocusNode,
                  textCapitalization: TextCapitalization.sentences,
                  style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                  decoration: InputDecoration(
                    hintText: 'Например, собственное название сорта',
                    hintStyle: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                    suffixIcon: buildClearButton(varietyController, varietyFocusNode),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.darkerGrey, width: 1.5)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.primary, width: 1.5)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Количество'),
            const SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: TextSelectionTheme(
                data: TextSelectionThemeData(
                  cursorColor: AppColors.primary,
                  selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
                  selectionHandleColor: AppColors.primary,
                ),
                child: TextField(
                  controller: quantityController,
                  focusNode: quantityFocusNode,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                  decoration: InputDecoration(
                    hintText: 'Количество',
                    hintStyle: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                    suffixIcon: buildClearButton(varietyController, quantityFocusNode),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.darkerGrey, width: 1.5)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.primary, width: 1.5)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Описание'),
            const SizedBox(height: 8),
            SizedBox(
              height: 150,
              child: TextSelectionTheme(
                data: TextSelectionThemeData(
                  cursorColor: AppColors.primary,
                  selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
                  selectionHandleColor: AppColors.primary,
                ),
                child: TextField(
                  controller: descriptionController,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                  decoration: InputDecoration(
                    hintText: 'Дополнительная информация',
                    hintStyle: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.darkerGrey, width: 1.5)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.primary, width: 1.5)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildClearButton(TextEditingController controller, FocusNode focusNode) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, child) {
        return ListenableBuilder(
          listenable: focusNode,
          builder: (context, child) {
            if (value.text.isEmpty || !focusNode.hasFocus) {
              return const SizedBox.shrink();
            }

            return IconButton(onPressed: controller.clear, icon: const Icon(Icons.close_rounded, size: 25, color: AppColors.iconGrey), splashRadius: 18, tooltip: 'Очистить');
          },
        );
      },
    );
  }
}
