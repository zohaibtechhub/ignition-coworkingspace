import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/staff_users/staff_users_controller.dart';
import 'package:ignition_coworkingspace/core/services/booking_service.dart';
import 'package:ignition_coworkingspace/core/services/staff_users_service.dart';

class StaffUsersBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<BookingService>()) {
      Get.lazyPut(BookingService.new);
    }
    if (!Get.isRegistered<StaffUsersService>()) {
      Get.lazyPut(StaffUsersService.new);
    }
    if (!Get.isRegistered<StaffUsersController>()) {
      Get.lazyPut(StaffUsersController.new);
    }
  }
}
