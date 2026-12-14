import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/staff_remaining/staff_remaining_controller.dart';
import 'package:ignition_coworkingspace/core/services/staff_users_service.dart';

class StaffRemainingBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<StaffUsersService>()) {
      Get.lazyPut(StaffUsersService.new);
    }
    if (!Get.isRegistered<StaffRemainingController>()) {
      Get.lazyPut(StaffRemainingController.new);
    }
  }
}
