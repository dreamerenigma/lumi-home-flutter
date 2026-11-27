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
    final id = json['brandId'] ?? json['id'] ?? '';
    final name = json['brandName'] ?? json['name'] ?? '';

    final rawPopular = json['isPopular'];
    bool isPopularValue;
    if (rawPopular is bool) {
      isPopularValue = rawPopular ;
    } else if (rawPopular  is int) {
      isPopularValue = rawPopular == 1;
    } else {
      isPopularValue = false;
    }

    final type = (json['type'] ?? 'strain').toString().toLowerCase();

    return BrandModel(
      id: id,
      name: name,
      image: json['image'],
      type: type,
      isPopular: isPopularValue,
    );
  }
}
