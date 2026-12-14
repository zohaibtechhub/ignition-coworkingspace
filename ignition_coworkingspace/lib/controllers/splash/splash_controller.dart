import 'dart:developer';

import 'package:flutter/animation.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/auth/auth_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_routes.dart';
import 'package:ignition_coworkingspace/core/constant/master_data.dart';
import 'package:ignition_coworkingspace/core/services/app_update_service.dart';
import 'package:ignition_coworkingspace/core/utils/notification_utils.dart';
import 'package:ignition_coworkingspace/core/utils/pref_utils.dart';

class SplashController extends GetxController
    with GetSingleTickerProviderStateMixin {
  static const Duration splashDuration = Duration(seconds: 3);

  final AppUpdateService _updates = AppUpdateService();
  final updateRequired = false.obs;
  final versionLabel = ''.obs;
  final minBuildLabel = ''.obs;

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
    NotificationUtil().allTasks();
  }

  Future<void> openStore() => _updates.openStore();

  Future<void> _navigateAfterSplash() async {
    await Future.wait<void>([
      Future<void>.delayed(splashDuration),
      _checkForUpdate(),
    ]);
    if (updateRequired.value) return;
    if (!Get.isRegistered<AuthController>()) return;
    final auth = Get.find<AuthController>();
    final role = PrefUtil.getString(PrefUtil.role);
    log("Role is $role");

    if (auth.isLoggedIn) {
      if (role == MasterData.user) {
        Get.offAllNamed(AppRoutes.homeView);
      } else {
        Get.offAllNamed(AppRoutes.usersBookings);
      }
    } else {
      Get.offAllNamed(AppRoutes.loginView);
    }
  }

  Future<void> _checkForUpdate() async {
    try {
      await _updates.check();
      updateRequired.value = _updates.updateRequired;
      versionLabel.value =
          '${_updates.installedVersion} (${_updates.installedBuild})';
      minBuildLabel.value = '${_updates.minBuild}';
    } catch (_) {
      // A failed check must not trap the user on the splash screen.
    }
  }

  @override
  void onClose() {
    animController.dispose();
    super.onClose();
  }
}
