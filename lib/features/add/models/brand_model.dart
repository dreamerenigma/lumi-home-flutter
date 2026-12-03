class BrandModel {
  final String id;
  final String name;
  final String? image;
  final String type;
  final bool isPopular;

  BrandModel({
    required this.id,
    required this.name,
    this.image,
    required this.type,
    this.isPopular = false,
  });

  factory BrandModel.fromJson(Map<String, dynamic> json) {
    final id = (json['brandId'] ?? json['id'] ?? '').toString();
    final name = (json['brandName'] ?? json['name'] ?? '').toString();
    final type = (json['type'] ?? '').toString().trim().toLowerCase();
    final rawPopular = json['isPopular'];
    final isPopularValue = rawPopular == true || rawPopular == 1 || rawPopular == '1';

    return BrandModel(
      id: id,
      name: name,
      image: json['image']?.toString(),
      type: type,
      isPopular: isPopularValue,
    );
  }
}
