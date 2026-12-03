import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/features/utils/widgets/no_glow_scroll_behavior.dart';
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
  final Map<String, int> selectedItems = {};
  final titleController = TextEditingController();
  final titleKey = GlobalKey<TitleInputState>();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      titleKey.currentState?.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(left: 8, right: 16, top: 40),
            child: Row(
              children: [
                Material(
                  type: MaterialType.circle,
                  color: AppColors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(30),
                    splashColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                    highlightColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                    onTap: () {
                      titleKey.currentState?.reset();
                      Navigator.pop(context);
                    },
                    child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.arrow_back_ios_new_rounded, size: 24)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(child: Center(child: Text('Новый дневник', style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500)))),
                const SizedBox(width: 44),
              ],
            ),
          ),
          Expanded(
            child: ScrollConfiguration(
              behavior: NoGlowScrollBehavior(),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Название дневника', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.bold, color: context.isDarkMode ? AppColors.white : AppColors.black)),
                      const SizedBox(height: 8),
                      TitleInput(key: titleKey, controller: titleController),
                      const SizedBox(height: 24),
                      SectionBlock(
                        title: 'Сорта',
                        subtitle: Text('Можно добавить до 8 сортов', style: TextStyle(fontSize: AppSizes.fontSizeSm, color: context.isDarkMode ? AppColors.white : AppColors.black)),
                        children: [
                          ActionTile(
                            icon: AppVectors.seed,
                            title: '+ Добавить Сорт',
                            onTap: () async {
                              final result = await openAddItemScreen(context, AddItemType.strain);
                              if (result != null && result.isNotEmpty) {
                                setState(() {
                                  selectedItems['strain'] = 0;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                      SectionBlock(
                        title: 'Тип помещения',
                        children: [
                          ActionTile(icon: AppVectors.indoor, title: 'В помещении', isSelected: selectedItems['roomType'] == 0, onTap: () => setState(() => selectedItems['roomType'] = 0)),
                          ActionTile(icon: AppVectors.outdoor, title: 'Аутодор', isSelected: selectedItems['roomType'] == 1, onTap: () => setState(() => selectedItems['roomType'] = 1)),
                          ActionTile(icon: AppVectors.greenhouse, title: 'Теплица', isSelected: selectedItems['roomType'] == 2, onTap: () => setState(() => selectedItems['roomType'] = 2)),
                        ],
                      ),
                      SectionBlock(
                        title: 'Растущие палатки',
                        children: [
                          ActionTile(
                            icon: AppVectors.tent,
                            title: '+ Добавить палатку',
                            onTap: () async {
                              final result = await openAddItemScreen(context, AddItemType.tent);
                              if (result != null && result.isNotEmpty) {
                                setState(() {
                                  selectedItems['tents'] = 0;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                      SectionBlock(
                        title: 'Лампы для веги',
                        children: [
                          ActionTile(
                            icon: AppVectors.lamp,
                            title: '+ Добавить лампу',
                            onTap: () async {
                              final result = await openAddItemScreen(context, AddItemType.lampVeg);
                              if (result != null && result.isNotEmpty) {
                                setState(() {
                                  selectedItems['lampVeg'] = 0;
                                });
                              }
                            },
                          ),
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
                          ActionTile(
                            icon: AppVectors.lamp,
                            title: '+ Добавить лампу',
                            onTap: () async {
                              final result = await openAddItemScreen(context, AddItemType.lampFlower);
                              if (result != null && result.isNotEmpty) {
                                setState(() {
                                  selectedItems['lampsFlower'] = 0;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                      SectionBlock(
                        title: 'Вентиляторы',
                        children: [
                          ActionTile(
                            icon: AppVectors.fan,
                            title: '+ Добавить вентилятор',
                            onTap: () async {
                              final result = await openAddItemScreen(context, AddItemType.fan);
                              if (result != null && result.isNotEmpty) {
                                setState(() {
                                  selectedItems['fan'] = 0;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                      SectionBlock(
                        title: 'Воздушные фильтры',
                        children: [
                          ActionTile(
                            icon: AppVectors.airFilter,
                            title: '+ Добавить воздушный фильтр',
                            onTap: () async {
                              final result = await openAddItemScreen(context, AddItemType.filter);
                              if (result != null && result.isNotEmpty) {
                                setState(() {
                                  selectedItems['filters'] = 0;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                      SectionBlock(
                        title: 'Кондиционеры',
                        children: [
                          ActionTile(
                            icon: AppVectors.airConditioner,
                            title: '+ Добавить кондиционер',
                            onTap: () async {
                              final result = await openAddItemScreen(context, AddItemType.airConditioner);
                              if (result != null && result.isNotEmpty) {
                                setState(() {
                                  selectedItems['airConditioners'] = 0;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                      SectionBlock(
                        title: 'Тип полива',
                        children: [
                          ActionTile(icon: AppVectors.wateringManual, title: 'Руководство', isSelected: selectedItems['watering'] == 0, onTap: () => setState(() => selectedItems['watering'] = 0)),
                          ActionTile(icon: AppVectors.wateringDrip, title: 'Капля', isSelected: selectedItems['watering'] == 1, onTap: () => setState(() => selectedItems['watering'] = 1)),
                          ActionTile(icon: AppVectors.wateringHydroponics, title: 'Гидропоника', isSelected: selectedItems['watering'] == 2, onTap: () => setState(() => selectedItems['watering'] = 2)),
                          ActionTile(icon: AppVectors.wateringAeroponics, title: 'Аэропоника', isSelected: selectedItems['watering'] == 3, onTap: () => setState(() => selectedItems['watering'] = 3)),
                        ],
                      ),
                      SectionBlock(
                        title: 'Контроллеры',
                        children: [
                          ActionTile(
                            icon: AppVectors.controller, title: '+ Добавить контроллеры',
                            onTap: () async {
                              final result = await openAddItemScreen(context, AddItemType.controller);
                              if (result != null && result.isNotEmpty) {
                                setState(() {
                                  selectedItems['controllers'] = 0;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                      SectionBlock(
                        title: 'Субстраты',
                        children: [
                          ActionTile(
                            icon: AppVectors.substrate,
                            title: '+ Добавить субстраты',
                            onTap: () async {
                              final result = await openAddItemScreen(context, AddItemType.substrate);
                              if (result != null && result.isNotEmpty) {
                                setState(() {
                                  selectedItems['substrates'] = 0;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                      SectionBlock(
                        title: 'Генераторы СО2',
                        children: [
                          ActionTile(
                            icon: AppVectors.co2Generator,
                            title: '+ Добавить генераторы СО2',
                            onTap: () async {
                              final result = await openAddItemScreen(context, AddItemType.co2);
                              if (result != null && result.isNotEmpty) {
                                setState(() {
                                  selectedItems['co2'] = 0;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                      SectionBlock(
                        title: 'Гроубоксы',
                        children: [
                          ActionTile(
                            icon: AppVectors.growBox,
                            title: '+ Добавить гроубокс',
                            onTap: () async {
                              final result = await openAddItemScreen(context, AddItemType.growBox);
                              if (result != null && result.isNotEmpty) {
                                setState(() {
                                  selectedItems['growBox'] = 0;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text('Прогресс завершения дневника', style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: 17, fontWeight: FontWeight.w400)),
                            ),
                            Container(
                              decoration: BoxDecoration(color: AppColors.accentYellow, borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  Column(
                                    children: [
                                      Text('Название репорта', style: TextStyle(fontWeight: FontWeight.bold, fontSize: AppSizes.fontSizeMd)),
                                    ],
                                  ),
                                  Container(width: 1, height: 46, color: context.isDarkMode ? AppColors.black : AppColors.white),
                                  Column(
                                    children: [
                                      Text('Сорта', style: TextStyle(fontWeight: FontWeight.bold, fontSize: AppSizes.fontSizeMd)),
                                    ],
                                  ),
                                  Container(width: 1, height: 46, color: context.isDarkMode ? AppColors.black : AppColors.white),
                                  Column(
                                    children: [
                                      Text('Оборудование', style: TextStyle(fontWeight: FontWeight.bold, fontSize: AppSizes.fontSizeMd)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              alignment: Alignment.center,
                              child: Text('Чтобы сохранить ваш дневник, заполните все обязательные поля', textAlign: TextAlign.center, style: TextStyle(fontSize: AppSizes.fontSizeMd)),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  titleKey.currentState?.showError = true;
                                  final isValid = titleKey.currentState?.validate(null, true) ?? false;
                                  if (!isValid) return;
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.primaryDark,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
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
                      SizedBox(height: 65),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
