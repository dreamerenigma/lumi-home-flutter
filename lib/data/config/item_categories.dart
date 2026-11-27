class ItemCategoryConfig {
  final String type;
  final String dbType;
  final String jsonPath;

  const ItemCategoryConfig({
    required this.type,
    required this.dbType,
    required this.jsonPath,
  });
}

const itemCategories = [
  ItemCategoryConfig(type: 'strain', dbType: 'strain', jsonPath: 'assets/data/strains/strains.json'),
  ItemCategoryConfig(type: 'tent', dbType: 'tent', jsonPath: 'assets/data/tents/tents.json'),
  ItemCategoryConfig(type: 'controller', dbType: 'controller', jsonPath: 'assets/data/controllers/controllers.json'),
  ItemCategoryConfig(type: 'lampVeg', dbType: 'light', jsonPath: 'assets/data/lights/lights.json'),
  ItemCategoryConfig(type: 'lampFlower', dbType: 'light', jsonPath: 'assets/data/lights/lights.json'),
  ItemCategoryConfig(type: 'fan', dbType: 'fan', jsonPath: 'assets/data/fans/fans.json'),
  ItemCategoryConfig(type: 'filter', dbType: 'filter', jsonPath: 'assets/data/filters/filters.json'),
  ItemCategoryConfig(type: 'airConditioner', dbType: 'airConditioner', jsonPath: 'assets/data/air_conditioners/air_conditioners.json'),
  ItemCategoryConfig(type: 'substrate', dbType: 'substrate', jsonPath: 'assets/data/substrates/substrates.json'),
  ItemCategoryConfig(type: 'co2', dbType: 'co2', jsonPath: 'assets/data/co2/co2.json'),
  ItemCategoryConfig(type: 'growbox', dbType: 'growbox', jsonPath: 'assets/data/growboxs/growboxs.json'),
];

const Map<String, String> categoryJsonPaths = {
  'strain': 'assets/data/strains/strains.json',
  'tent': 'assets/data/tents/tents.json',
  'controller': 'assets/data/controllers/controllers.json',
  'lampVeg': 'assets/data/lights/lights.json',
  'lampFlower': 'assets/data/lights/lights.json',
  'fan': 'assets/data/fans/fans.json',
  'filter': 'assets/data/filters/filters.json',
  'airConditioner': 'assets/data/air_conditioners/air_conditioners.json',
  'substrate': 'assets/data/substrates/substrates.json',
  'co2': 'assets/data/co2/co2.json',
  'growBox': 'assets/data/growboxs/growboxs.json',
};

const Map<String, String> typeToFolder = {
  'strain': 'strains',
  'tent': 'tents',
  'controller': 'controllers',
  'lampVeg': 'lights',
  'lampFlower': 'lights',
  'fan': 'fans',
  'filter': 'filters',
  'airConditioner': 'air_conditioners',
  'substrate': 'substrates',
  'co2': 'co2',
  'growbox': 'growboxs',
};
