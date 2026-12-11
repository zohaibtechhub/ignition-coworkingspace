import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/login/login_controller.dart';
import 'package:ignition_coworkingspace/core/services/booking_service.dart';
import 'package:ignition_coworkingspace/core/services/user_auth_service.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(UserAuthService.new);
    Get.lazyPut(StaffAuthService.new);
    Get.lazyPut(LoginController.new);
    Get.lazyPut(BookingService.new);
  }
}
