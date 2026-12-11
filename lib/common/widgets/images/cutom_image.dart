import 'package:material_ui/material_ui.dart';

class CustomImage extends StatelessWidget {
  final String? image;
  final double width;
  final double height;
  final BoxFit fit;
  final Widget placeholder;

  const CustomImage({
    super.key,
    required this.image,
    required this.width,
    required this.height,
    this.fit = BoxFit.contain,
    required this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    if (image == null || image!.trim().isEmpty) {
      return placeholder;
    }

    final imagePath = image!.trim();
    final isNetworkImage = imagePath.startsWith('http://') || imagePath.startsWith('https://');

    if (isNetworkImage) {
      return Image.network(
        imagePath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => placeholder,
      );
    }

    return Image.asset(
      imagePath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
