import 'dart:developer';
import 'dart:io';
import 'package:file_picker/file_picker.dart';

class FileHelper {
  static Future<void> pickFile() async {
    final userProfile = Platform.environment['USERPROFILE'];
    final picturesDir = userProfile != null ? '$userProfile\\Pictures' : null;

    final PlatformFile? file = await FilePicker.pickFile(
      initialDirectory: picturesDir,
      type: FileType.custom,
      allowedExtensions: ['png', 'pjp', 'jfif', 'jpe', 'pjpeg', 'jpeg', 'jpg', 'pdf'],
    );

    if (file != null) {
      final filePath = file.path;
      log('Выбран файл: $filePath');
    } else {
      log('Файл не выбран');
    }
  }
}
