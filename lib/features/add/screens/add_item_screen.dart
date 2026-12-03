import 'package:material_ui/material_ui.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/features/utils/widgets/no_glow_scroll_behavior.dart';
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
  List<BrandModel> brands = [];
  List<ItemModel> items = [];
  BrandModel? selectedBrand;
  String? error;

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

  @override
  void initState() {
    super.initState();
    loadBrands();
    controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    controller.dispose();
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

  void validate() {
    if (controller.text.trim().isEmpty) {
      setState(() => error = 'Поле не может быть пустым');
    } else {
      setState(() => error = null);
    }
  }

  void close() => Navigator.pop(context);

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
                    child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.arrow_back_ios_new_rounded, size: 24)),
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
              height: 45,
              child: TextSelectionTheme(
                data: TextSelectionThemeData(
                  cursorColor: AppColors.primary,
                  selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
                  selectionHandleColor: AppColors.primary,
                ),
                child: TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    hintText: 'Поиск...',
                    hintStyle: TextStyle(color: context.isDarkMode ? AppColors.darkGrey : AppColors.grey, fontSize: AppSizes.fontSizeMd),
                    errorText: error,
                    filled: true,
                    fillColor: AppColors.blackGrey,
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.darkerGrey, width: 1.5)),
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
                  style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.greenColorDark,
                  foregroundColor: AppColors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  side: BorderSide.none,
                ),
                child: Text('Добавить Пользовательский', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ScrollConfiguration(
              behavior: NoGlowScrollBehavior(),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (selectedBrand == null) ...[
                      if (popularBrands.isNotEmpty) ...[
                        Text('Популярный', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        ...popularBrands.map((brand) => GestureDetector(
                          onTap: () => loadItems(brand),
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: context.isDarkMode ? AppColors.blackGrey : AppColors.lightGrey,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                buildImage(brand.image),
                                const SizedBox(width: 12),
                                Text(brand.name, style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black)),
                              ],
                            ),
                          ),
                        )),
                      ],
                      Text('Все', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      ...allBrands.map((brand) => GestureDetector(
                        onTap: () => loadItems(brand),
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: context.isDarkMode ? AppColors.blackGrey : AppColors.lightGrey, borderRadius: BorderRadius.circular(12)),
                          child: Row(
                            children: [
                              buildImage(brand.image),
                              const SizedBox(width: 12),
                              Text(brand.name, style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black)),
                            ],
                          ),
                        ),
                      )),
                    ]
                    else
                      ...filteredItems.map((item) => Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            buildImage(item.image),
                            const SizedBox(width: 12),
                            Text(item.name, style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black)),
                          ],
                        ),
                      )),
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
          color: context.isDarkMode ? AppColors.youngNight : AppColors.white,
          border: Border(top: BorderSide(color: context.isDarkMode ? AppColors.softNight : AppColors.lightGrey, width: 1)),
        ),
        padding: const EdgeInsets.only(left: 20, right: 12, top: 20, bottom: 20),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: close,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.softNight,
              foregroundColor: AppColors.steelGrey,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              side: BorderSide.none,
            ),
            child: Text('Закрыть', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
          ),
        ),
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

    return Image.asset('assets/images/placeholders/strain.png', width: 40, height: 40);
  }
}
