import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/staff_accounts/staff_accounts_controller.dart';
import 'package:ignition_coworkingspace/core/services/booking_service.dart';
import 'package:ignition_coworkingspace/core/services/staff_accounts_service.dart';

class StaffAccountsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<BookingService>()) {
      Get.lazyPut(BookingService.new);
    }
    if (!Get.isRegistered<StaffAccountsService>()) {
      Get.lazyPut(StaffAccountsService.new);
    }
    if (!Get.isRegistered<StaffAccountsController>()) {
      Get.lazyPut(StaffAccountsController.new);
    }
  }
}
