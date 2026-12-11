import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/login/login_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_routes.dart';
import 'package:ignition_coworkingspace/core/constant/app_images.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';
import 'package:ignition_coworkingspace/widgets/text_field/text_field_widget.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSize.w6,
            AppSize.h4,
            AppSize.w6,
            AppSize.h4,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Image.asset(
                  AppImages.logo,
                  height: 72,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: AppSize.h4),
              const TextWidget(
                title: 'Welcome back',
                textAlign: TextAlign.start,
                fontSize: 32,
                fontWeight: FontWeight.w800,
                textColor: AppColors.ink,
                height: 1.1,
              ),
              SizedBox(height: AppSize.h1),
              const TextWidget(
                title: 'Sign in to book a desk at your Ignition branch.',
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
                textInputAction: TextInputAction.next,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                prefixIcon: const Icon(
                  Icons.mail_outline_rounded,
                  size: 20,
                  color: AppColors.textMuted,
                ),
              ),
              SizedBox(height: AppSize.h3),
              const TextWidget(
                title: 'Password',
                textAlign: TextAlign.start,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                textColor: AppColors.textSecondary,
              ),
              SizedBox(height: AppSize.h1),
              Obx(() {
                final hidden = controller.obscurePassword.value;
                return TextFieldWidget(
                  controller: controller.passwordController,
                  hint: 'Your password',
                  obscureText: hidden,
                  textInputAction: TextInputAction.done,
                  autocorrect: false,
                  autofillHints: const [AutofillHints.password],
                  onSubmitted: (_) => controller.submit(),
                  prefixIcon: const Icon(
                    Icons.lock_outline_rounded,
                    size: 20,
                    color: AppColors.textMuted,
                  ),
                  suffixIcon: IconButton(
                    tooltip: hidden ? 'Show password' : 'Hide password',
                    visualDensity: VisualDensity.compact,
                    onPressed: controller.togglePassword,
                    icon: Icon(
                      hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                      color: AppColors.textMuted,
                    ),
                  ),
                );
              }),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Get.toNamed(AppRoutes.forgotPasswordView),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.ink,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const TextWidget(
                    title: 'Forgot password?',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    textColor: AppColors.ink,
                  ),
                ),
              ),
              SizedBox(height: AppSize.h3),
              Obx(() {
                final loading = controller.isLoading.value;
                return FilledButton(
                  onPressed: loading ? null : controller.submit,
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
                          title: 'Sign in',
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
