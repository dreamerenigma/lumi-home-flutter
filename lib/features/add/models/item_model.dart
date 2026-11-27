class ItemModel {
  final String id;
  final String name;
  final String brandId;
  final String? image;
  final bool isPopular;

  ItemModel({
    required this.id,
    required this.name,
    required this.brandId,
    this.image,
    this.isPopular = false,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    return ItemModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      brandId: json['brandId'] ?? '',
      image: json['image'],
      isPopular: json['isPopular'] == 1 || json['isPopular'] == true,
    );
  }

  String get title {
    return name.split('/').first.trim();
  }

  String get subtitle {
    final parts = name.split('/');
    return parts.length > 1 ? parts.sublist(1).join('/').trim() : '';
  }
}
