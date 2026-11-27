import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import '../models/user_model.dart';

class UserController extends GetxController {
  Rx<UserModel> user = UserModel.empty().obs;

  bool get isLoggedIn => user.value.id.isNotEmpty;

  void setUser(UserModel newUser) {
    user.value = newUser;
  }

  void logout() {
    user.value = UserModel.empty();
  }

  final imageUploading = false.obs;
}
