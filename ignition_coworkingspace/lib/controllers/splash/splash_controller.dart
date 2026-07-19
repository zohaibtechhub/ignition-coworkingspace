import 'package:flutter/animation.dart';
import 'package:get/get.dart';

import 'package:ignition_coworkingspace/controllers/auth/auth_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_routes.dart';

class SplashController extends GetxController
    with GetSingleTickerProviderStateMixin {
  static const Duration splashDuration = Duration(seconds: 3);

  late final AnimationController animController;
  late final Animation<double> opacity;
  late final Animation<double> scale;

  @override
  void onInit() {
    super.onInit();
    animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    opacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: animController, curve: Curves.easeOutCubic),
    );
    scale = Tween<double>(begin: 0.84, end: 1).animate(
      CurvedAnimation(parent: animController, curve: Curves.easeOutBack),
    );
    animController.forward();
    _navigateAfterSplash();
  }

  Future<void> _navigateAfterSplash() async {
    await Future<void>.delayed(splashDuration);
    if (!Get.isRegistered<AuthController>()) return;
    final auth = Get.find<AuthController>();
    if (auth.isLoggedIn) {
      Get.offAllNamed(AppRoutes.homeView);
    } else {
      Get.offAllNamed(AppRoutes.loginView);
    }
  }

  @override
  void onClose() {
    animController.dispose();
    super.onClose();
  }
}
