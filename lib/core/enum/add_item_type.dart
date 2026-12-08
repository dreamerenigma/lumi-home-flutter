enum AddItemType {
  strain,
  seeds,
  seedling,
  cutting,
  bulb,
  tent,
  lampVeg,
  lampFlower,
  fan,
  filter,
  airConditioner,
  dripSystem,
  hydroponicSystem,
  controller,
  substrate,
  co2,
  growBox,
  additionalEquipment,
}

extension AddItemTypeX on AddItemType {
  String get title {
    switch (this) {
      case AddItemType.strain:
        return 'Добавить сорт';
      case AddItemType.seeds:
        return 'Добавить семена';
      case AddItemType.seedling:
        return 'Добавить саженец';
      case AddItemType.cutting:
        return 'Добавить черенок';
      case AddItemType.bulb:
        return 'Добавить луковицу';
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
      case AddItemType.dripSystem:
        return 'Добавить капельную систему';
      case AddItemType.hydroponicSystem:
        return 'Добавить гидропонную систему';
      case AddItemType.controller:
        return 'Добавить контроллер';
      case AddItemType.substrate:
        return 'Добавить субстрат';
      case AddItemType.co2:
        return 'Добавить CO₂ генератор';
      case AddItemType.growBox:
        return 'Добавить гроубокс';
      case AddItemType.additionalEquipment:
        return 'Добавить доп. оборудование';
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
