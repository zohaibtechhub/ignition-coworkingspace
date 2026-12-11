import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/auth/auth_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_routes.dart';
import 'package:ignition_coworkingspace/core/constant/master_data.dart';
import 'package:ignition_coworkingspace/core/services/user_auth_service.dart';
import 'package:ignition_coworkingspace/core/utils/app_snackbar.dart';

class LoginController extends GetxController {
  final UserAuthService _userAuthService = Get.find<UserAuthService>();
  final StaffAuthService _staffAuthService = Get.find<StaffAuthService>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isLoading = false.obs;
  final obscurePassword = true.obs;

  void togglePassword() => obscurePassword.value = !obscurePassword.value;

  Future<void> submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      AppSnackbar.warning('Missing fields', 'Enter email and password.');
      return;
    }

    isLoading.value = true;
    try {
      final session = await _loginAsUserOrStaff(
        email: email,
        password: password,
      );
      final data = session.data;
      final role = session.role;

      log('Login role is $role');
      Get.find<AuthController>().setSession({...data, 'role': role});

      if (role == MasterData.user) {
        Get.offAllNamed(AppRoutes.homeView);
      } else {
        Get.offAllNamed(AppRoutes.usersBookings);
      }
    } catch (e) {
      AppSnackbar.errorFrom(e, title: 'Login failed');
    } finally {
      isLoading.value = false;
    }
  }

  /// Same login UI: try coworking user first, then staff (manager / office_boy / super_admin).
  Future<({Map<String, dynamic> data, String role})> _loginAsUserOrStaff({
    required String email,
    required String password,
  }) async {
    try {
      final data = await _userAuthService.login(
        email: email,
        password: password,
      );
      return (data: data, role: MasterData.user);
    } catch (userError) {
      final msg = userError.toString().toLowerCase();
      if (msg.contains('blocked')) rethrow;

      try {
        final data = await _staffAuthService.login(
          email: email,
          password: password,
        );
        final role = data['role']?.toString().trim() ?? '';
        if (role.isEmpty) {
          throw Exception('Staff login did not return a role');
        }
        return (data: data, role: role);
      } catch (_) {
        throw userError;
      }
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
