import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class AvatarViewerScreen extends StatelessWidget {
  final String imageUrl;

  const AvatarViewerScreen({
    super.key,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Center(
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined, size: 48, color: AppColors.white),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 6,
              right: 8,
              child: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, size: 28, color: AppColors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
