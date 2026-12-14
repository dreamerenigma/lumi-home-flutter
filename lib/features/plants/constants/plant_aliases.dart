class PlantAliases {
  static const Map<String, List<String>> aliases = {
    'томат': [
      'помидор',
      'помидоры',
      'tomato',
      'tomatoes',
      'solanum lycopersicum',
    ],
    'огурец': [
      'огурцы',
      'cucumber',
      'cucumbers',
      'cucumis sativus',
    ],
    'перец': [
      'болгарский перец',
      'сладкий перец',
      'pepper',
      'capsicum annuum',
    ],
    'картофель': [
      'картошка',
      'картофель',
      'potato',
      'potatoes',
      'solanum tuberosum',
    ],
  };

  static List<String> getSearchQueries(String query) {
    final normalizedQuery = query.trim().toLowerCase();

    if (normalizedQuery.isEmpty) return [];

    final result = <String>{normalizedQuery};

    aliases.forEach((mainName, synonyms) {
      final allNames = [mainName, ...synonyms];

      if (allNames.any((name) => name.toLowerCase() == normalizedQuery)) {
        result.addAll(allNames);
      }
    });

    return result.toList();
  }
}
