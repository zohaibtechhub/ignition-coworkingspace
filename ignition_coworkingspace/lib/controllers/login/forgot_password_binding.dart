import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/login/forgot_password_controller.dart';
import 'package:ignition_coworkingspace/core/services/user_auth_service.dart';

class ForgotPasswordBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<UserAuthService>()) {
      Get.lazyPut(UserAuthService.new);
    }
    if (!Get.isRegistered<ForgotPasswordController>()) {
      Get.lazyPut(ForgotPasswordController.new);
    }
  }
}
