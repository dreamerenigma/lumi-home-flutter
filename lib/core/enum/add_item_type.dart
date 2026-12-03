enum AddItemType {
  strain,
  tent,
  lampVeg,
  lampFlower,
  fan,
  filter,
  airConditioner,
  controller,
  substrate,
  co2,
  growBox,
}

extension AddItemTypeX on AddItemType {
  String get title {
    switch (this) {
      case AddItemType.strain:
        return 'Добавить сорт';
      case AddItemType.tent:
        return 'Добавить палатку';
      case AddItemType.lampVeg:
        return 'Добавить лампу (вега)';
      case AddItemType.lampFlower:
        return 'Добавить лампу (цвет)';
      case AddItemType.fan:
        return 'Добавить вентилятор';
      case AddItemType.filter:
        return 'Добавить фильтр';
      case AddItemType.airConditioner:
        return 'Добавить кондиционер';
      case AddItemType.controller:
        return 'Добавить контроллер';
      case AddItemType.substrate:
        return 'Добавить субстрат';
      case AddItemType.co2:
        return 'Добавить CO₂ генератор';
      case AddItemType.growBox:
        return 'Добавить гроубокс';
    }
  }

  String get dbType {
    switch (this) {
      case AddItemType.lampVeg:
      case AddItemType.lampFlower:
        return 'light';
      default:
        return name.toLowerCase();
    }
  }
}
