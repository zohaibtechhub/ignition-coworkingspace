import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/core/constant/app_routes.dart';
import 'package:ignition_coworkingspace/core/services/user_auth_service.dart';
import 'package:ignition_coworkingspace/core/utils/app_snackbar.dart';

class ForgotPasswordController extends GetxController {
  ForgotPasswordController({UserAuthService? userAuthService})
    : _userAuthService = userAuthService ?? Get.find<UserAuthService>();

  final UserAuthService _userAuthService;

  final emailController = TextEditingController();
  final pinController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();
  final pinFocus = FocusNode();

  final pin = ''.obs;
  final obscurePassword = true.obs;
  final obscureConfirm = true.obs;
  final isLoading = false.obs;

  String? _resetToken;

  String get email => emailController.text.trim();

  void togglePassword() => obscurePassword.value = !obscurePassword.value;

  void toggleConfirm() => obscureConfirm.value = !obscureConfirm.value;

  void onPinChanged(String value) {
    pin.value = value;
  }

  Future<void> sendCode() async {
    if (isLoading.value) return;
    final value = email;
    if (value.isEmpty || !value.contains('@') || !value.contains('.')) {
      AppSnackbar.warning('Email', 'Enter the email on your account.');
      return;
    }

    isLoading.value = true;
    try {
      await _userAuthService.requestPasswordPin(email: value);
      pinController.clear();
      pin.value = '';
      _resetToken = null;
      Get.toNamed(AppRoutes.pinCodeView);
    } catch (error) {
      AppSnackbar.errorFrom(error, title: 'Could not send PIN');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> verifyPin() async {
    if (isLoading.value) return;
    final code = pinController.text.trim();
    if (code.length != 6) {
      AppSnackbar.warning('PIN', 'Enter the 6-digit code.');
      return;
    }

    isLoading.value = true;
    try {
      _resetToken = await _userAuthService.verifyPasswordPin(
        email: email,
        pin: code,
      );
      Get.toNamed(AppRoutes.resetPasswordView);
    } catch (error) {
      AppSnackbar.errorFrom(error, title: 'PIN');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> savePassword() async {
    if (isLoading.value) return;
    final password = passwordController.text;
    final confirm = confirmController.text;
    final resetToken = _resetToken;
    if (password.length < 6) {
      AppSnackbar.warning('Password', 'Use at least 6 characters.');
      return;
    }
    if (password != confirm) {
      AppSnackbar.warning('Password', 'Those passwords do not match.');
      return;
    }
    if (resetToken == null || resetToken.isEmpty) {
      AppSnackbar.warning('PIN', 'Enter the PIN from your email again.');
      return;
    }

    isLoading.value = true;
    try {
      await _userAuthService.resetPassword(
        resetToken: resetToken,
        password: password,
      );
      AppSnackbar.success(
        'Password updated',
        'Sign in with your new password.',
      );
      Get.until((route) => route.settings.name == AppRoutes.loginView);
    } catch (error) {
      AppSnackbar.errorFrom(error, title: 'Could not save password');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    pinController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    pinFocus.dispose();
    super.onClose();
  }
}
