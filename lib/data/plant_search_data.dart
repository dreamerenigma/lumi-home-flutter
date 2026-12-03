class PlantSearchData {
  static final List<Map<String, dynamic>> plantHistory = [
    {
      'name': 'Монстера',
      'latinName': 'Monstera deliciosa',
      'image': 'assets/images/plants/monstera.png',
      'water': 'Через 3 дня',
      'status': 'Всё хорошо',
      'progress': 0.75,
    },
    {
      'name': 'Фиалка',
      'latinName': 'Saintpaulia',
      'image': 'assets/images/plants/violet.png',
      'water': 'Через 5 дней',
      'status': 'Всё хорошо',
      'progress': 0.85,
    },
    {
      'name': 'Сансевиерия',
      'latinName': 'Sansevieria',
      'image': 'assets/images/plants/sansevieria.png',
      'water': 'Сегодня',
      'status': 'Нужен полив',
      'progress': 0.25,
    },
    {
      'name': 'Орхидея',
      'latinName': 'Phalaenopsis',
      'image': 'assets/images/plants/orchid.png',
      'water': 'Через 7 дней',
      'status': 'Всё хорошо',
      'progress': 0.90,
    },
  ];

  static final List<Map<String, dynamic>> allPlants = [
    ...plantHistory,
    {
      'name': 'Алоэ',
      'latinName': 'Aloe vera',
      'image': 'assets/images/plants/aloe.png',
    },
    {
      'name': 'Спатифиллум',
      'latinName': 'Spathiphyllum',
      'image': 'assets/images/plants/spathiphyllum.png',
    },
    {
      'name': 'Фикус',
      'latinName': 'Ficus elastica',
      'image': 'assets/images/plants/ficus.png',
    },
  ];
}
