import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import '../utils/constants/app_images.dart';
import '../utils/constants/app_vectors.dart';

class ToolsItem {
  final Widget icon;
  final String text;
  final VoidCallback? onTap;

  const ToolsItem({required this.icon, required this.text, this.onTap});
}

final toolsItems = [
  ToolsItem(icon: SvgPicture.asset(AppVectors.plant, width: 36), text: "Поисковик растений"),
  ToolsItem(icon: SvgPicture.asset(AppVectors.medkit, width: 36), text: "Диагноз"),
  ToolsItem(icon: SvgPicture.asset(AppVectors.waterCalculator, width: 36), text: "Калькулятор воды"),
  ToolsItem(icon: SvgPicture.asset(AppVectors.luxMeter, width: 36), text: "Люксометр"),
  ToolsItem(icon: SvgPicture.asset(AppVectors.transfer, width: 36), text: "Проверка пересадки"),
  ToolsItem(icon: SvgPicture.asset(AppVectors.advisor, width: 36), text: "Советник по растениям"),
];

class GridCardItem {
  final String topText;
  final String bottomText;
  final String image;
  final double imageSize;

  const GridCardItem({required this.topText, required this.bottomText, required this.image, this.imageSize = 70});
}

final List<GridCardItem> gridItems = [
  GridCardItem(topText: "Сорники", bottomText: "Управление и ", image: AppVectors.weed, imageSize: 80),
  GridCardItem(topText: "Аллергия", bottomText: "Распознавайте и ", image: AppVectors.virus, imageSize: 70),
  GridCardItem(topText: "Токсичные растения", bottomText: "Опознай и ", image: AppVectors.toxic, imageSize: 70),
  GridCardItem(topText: "Деревья", bottomText: "Распознавайте", image: AppVectors.tree, imageSize: 80),
  GridCardItem(topText: "ID колец дерева", bottomText: "Анализ роста", image: AppVectors.treeCut, imageSize: 80),
  GridCardItem(topText: "360 ID", bottomText: "Полная идентификация", image: AppVectors.id, imageSize: 80),
  GridCardItem(topText: "Птицы", bottomText: "Наблюдайте", image: AppVectors.bird, imageSize: 70),
  GridCardItem(topText: "Насекомые", bottomText: "Обнаружить и", image: AppVectors.butterfly, imageSize: 70),
];

final List<Map<String, String>> books = const [
  {'image': AppImages.book1, 'title': 'Книга 1'},
  {'image': AppImages.book2, 'title': 'Книга 2'},
  {'image': AppImages.book3, 'title': 'Книга 3'},
  {'image': AppImages.book3, 'title': 'Книга 4'},
];
