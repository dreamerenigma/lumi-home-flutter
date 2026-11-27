import 'package:get/get.dart';
import '../features/personalization/controllers/colors_controller.dart';
import '../features/personalization/controllers/fonts_controller.dart';
import '../features/personalization/controllers/language_controller.dart';
import '../features/personalization/controllers/themes_controller.dart';
import '../features/personalization/controllers/user_controller.dart';

class GeneralBindings extends Bindings {
  @override
  void dependencies() {
    Get.put<UserController>(UserController());
    Get.put<LanguageController>(LanguageController());
    Get.put<ThemesController>(ThemesController());
    Get.put<ColorsController>(ColorsController());
    Get.put<FontsController>(FontsController());
  }
}
