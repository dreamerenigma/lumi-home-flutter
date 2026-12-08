class AddItemSelectionModel {
  final String id;
  final String name;
  final String type;
  final String? subtitle;
  final String? image;
  final String? brandName;

  const AddItemSelectionModel({
    required this.id,
    required this.name,
    required this.type,
    this.subtitle,
    this.image,
    this.brandName,
  });
}
