import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/login/forgot_password_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';
import 'package:ignition_coworkingspace/widgets/text_field/text_field_widget.dart';

class ForgotPasswordView extends GetView<ForgotPasswordController> {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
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
                title: 'Forgot password',
                textAlign: TextAlign.start,
                fontSize: 32,
                fontWeight: FontWeight.w800,
                textColor: AppColors.ink,
                height: 1.1,
              ),
              SizedBox(height: AppSize.h1),
              const TextWidget(
                title:
                    'Enter your account email. We will send a 6-digit PIN so you can choose a new password.',
                textAlign: TextAlign.start,
                fontSize: 15,
                fontWeight: FontWeight.w400,
                textColor: AppColors.textSecondary,
                height: 1.4,
              ),
              SizedBox(height: AppSize.h4),
              const TextWidget(
                title: 'Email',
                textAlign: TextAlign.start,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                textColor: AppColors.textSecondary,
              ),
              SizedBox(height: AppSize.h1),
              TextFieldWidget(
                controller: controller.emailController,
                hint: 'Your Email',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                onSubmitted: (_) => controller.sendCode(),
                prefixIcon: const Icon(
                  Icons.mail_outline_rounded,
                  size: 20,
                  color: AppColors.textMuted,
                ),
              ),
              SizedBox(height: AppSize.h4),
              Obx(() {
                final loading = controller.isLoading.value;
                return FilledButton(
                  onPressed: loading ? null : controller.sendCode,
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
                          title: 'Send PIN',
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
