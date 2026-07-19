import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ignition_coworkingspace/controllers/auth/auth_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_routes.dart';
import 'package:ignition_coworkingspace/core/utils/app_snackbar.dart';
import 'package:ignition_coworkingspace/core/services/user_auth_service.dart';

class LoginController extends GetxController {
  final UserAuthService _authService = Get.find<UserAuthService>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isLoading = false.obs;

  Future<void> submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      AppSnackbar.warning(
        'Missing fields',
        'Enter email and password.',
      );
      return;
    }

    isLoading.value = true;
    try {
      final data = await _authService.login(email: email, password: password);
      Get.find<AuthController>().setSession(data);
      Get.offAllNamed(AppRoutes.homeView);
    } catch (e) {
      AppSnackbar.errorFrom(e, title: 'Login failed');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
