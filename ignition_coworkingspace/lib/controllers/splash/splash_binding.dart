import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/splash/splash_controller.dart';

import '../../core/services/booking_service.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(SplashController.new);
    Get.lazyPut(BookingService.new);
  }
}
