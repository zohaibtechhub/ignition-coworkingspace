import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/login/forgot_password_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';
import 'package:pinput/pinput.dart';

class PinCodeView extends GetView<ForgotPasswordController> {
  const PinCodeView({super.key});

  @override
  Widget build(BuildContext context) {
    final email = controller.email;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: Get.back,
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.ink),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSize.w6,
            AppSize.h2,
            AppSize.w6,
            AppSize.h4,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const TextWidget(
                title: 'Enter PIN',
                textAlign: TextAlign.start,
                fontSize: 32,
                fontWeight: FontWeight.w800,
                textColor: AppColors.ink,
                height: 1.1,
              ),
              SizedBox(height: AppSize.h1),
              TextWidget(
                title: email.isEmpty
                    ? 'Enter the 6-digit code from your email.'
                    : 'Enter the 6-digit code sent to $email.',
                textAlign: TextAlign.start,
                fontSize: 15,
                fontWeight: FontWeight.w400,
                textColor: AppColors.textSecondary,
                height: 1.4,
              ),
              SizedBox(height: AppSize.h4),
              _PinField(controller: controller),
              SizedBox(height: AppSize.h4),
              Obx(() {
                final loading = controller.isLoading.value;
                return FilledButton(
                  onPressed: loading ? null : controller.verifyPin,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    disabledBackgroundColor: AppColors.ink.withValues(
                      alpha: 0.45,
                    ),
                    minimumSize: const Size(double.infinity, 48),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                  ),
                  child: loading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const TextWidget(
                          title: 'Continue',
                          textColor: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinField extends StatelessWidget {
  const _PinField({required this.controller});

  final ForgotPasswordController controller;

  @override
  Widget build(BuildContext context) {
    const gap = 8.0;
    const height = 56.0;
    final available = MediaQuery.sizeOf(context).width - (AppSize.w6 * 2);
    final width = (available - (gap * 5)) / 6;

    final base = PinTheme(
      width: width,
      height: height,
      textStyle: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.line),
      ),
    );

    return Pinput(
      length: 6,
      controller: controller.pinController,
      focusNode: controller.pinFocus,
      autofocus: true,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      defaultPinTheme: base,
      focusedPinTheme: base.copyWith(
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.ink, width: 1.5),
        ),
      ),
      onChanged: controller.onPinChanged,
      onCompleted: (_) => controller.verifyPin(),
      onSubmitted: (_) => controller.verifyPin(),
    );
  }
}
