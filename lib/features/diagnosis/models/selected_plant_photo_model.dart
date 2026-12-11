import 'dart:io';

import 'package:camera/camera.dart';
import 'package:photo_manager/photo_manager.dart';

class SelectedPlantPhoto {
  final File file;

  const SelectedPlantPhoto({
    required this.file,
  });

  factory SelectedPlantPhoto.fromCamera(XFile image) {
    return SelectedPlantPhoto(file: File(image.path));
  }

  static Future<SelectedPlantPhoto?> fromGallery(AssetEntity asset) async {
    final file = await asset.file;

    if (file == null) return null;

    return SelectedPlantPhoto(file: file);
  }
}
