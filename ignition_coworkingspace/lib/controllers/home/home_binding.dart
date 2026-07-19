import 'package:get/get.dart';

import 'package:ignition_coworkingspace/controllers/home/home_controller.dart';
import 'package:ignition_coworkingspace/core/services/booking_service.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(BookingService.new);
    Get.lazyPut(HomeController.new);
  }
}
