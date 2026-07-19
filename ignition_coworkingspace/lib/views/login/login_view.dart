import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/login/login_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_images.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';
import 'package:ignition_coworkingspace/widgets/text_field/text_field_widget.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: AppSize.w6,
            vertical: AppSize.h3,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: AppSize.h4),
              Center(
                child: Image.asset(
                  AppImages.logo,
                  fit: BoxFit.contain,
                  width: AppSize.getWidth(58),
                ),
              ),
              SizedBox(height: AppSize.h6),
              TextWidget(
                title: 'Sign in',
                textAlign: TextAlign.start,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                textColor: AppColors.textPrimary,
              ),
              SizedBox(height: AppSize.h1),
              TextWidget(
                title: 'Sign in with your coworking account email and password.',
                textAlign: TextAlign.start,
                fontSize: 14,
                fontWeight: FontWeight.w400,
                textColor: AppColors.textSecondary,
              ),
              SizedBox(height: AppSize.h5),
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
                hint: 'you@company.com',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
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
              TextFieldWidget(
                controller: controller.passwordController,
                obscureText: true,
                textInputAction: TextInputAction.done,
                autocorrect: false,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => controller.submit(),
              ),
              SizedBox(height: AppSize.h5),
              Obx(() {
                final loading = controller.isLoading.value;
                return FilledButton(
                  onPressed: loading ? null : controller.submit,
                  style: FilledButton.styleFrom(
                    minimumSize: Size(double.infinity, AppSize.h6),
                  ),
                  child: loading
                      ? SizedBox(
                          height: AppSize.h3,
                          width: AppSize.h3,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: theme.colorScheme.onPrimary,
                          ),
                        )
                      : const TextWidget(
                          title: 'Login',
                          textColor: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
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
