import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';
import 'package:ignition_coworkingspace/widgets/text_field/text_field_widget.dart';

class ChangeUserPasswordDialogWidget extends StatelessWidget {
  const ChangeUserPasswordDialogWidget({
    super.key,
    required this.userName,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.obscurePassword,
    required this.obscureConfirm,
  });

  final String userName;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final RxBool obscurePassword;
  final RxBool obscureConfirm;

  static Future<bool> show({
    required String userName,
    required TextEditingController passwordController,
    required TextEditingController confirmPasswordController,
    required RxBool obscurePassword,
    required RxBool obscureConfirm,
  }) async {
    final result = await Get.dialog<bool>(
      ChangeUserPasswordDialogWidget(
        userName: userName,
        passwordController: passwordController,
        confirmPasswordController: confirmPasswordController,
        obscurePassword: obscurePassword,
        obscureConfirm: obscureConfirm,
      ),
    );
    return result == true;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.bgCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(AppSize.w5, AppSize.h3, AppSize.w5, AppSize.h3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TextWidget(
              title: 'Change password',
              textAlign: TextAlign.start,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              textColor: AppColors.ink,
            ),
            if (userName.isNotEmpty) ...[
              SizedBox(height: AppSize.h1),
              TextWidget(
                title: 'Set a new password for $userName.',
                textAlign: TextAlign.start,
                fontSize: 13,
                fontWeight: FontWeight.w400,
                textColor: AppColors.textSecondary,
              ),
            ],
            SizedBox(height: AppSize.h3),
            Obx(() {
              final hidden = obscurePassword.value;
              return TextFieldWidget(
                controller: passwordController,
                hint: 'New password',
                obscureText: hidden,
                suffixIcon: IconButton(
                  onPressed: () => obscurePassword.value = !hidden,
                  icon: Icon(
                    hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: AppColors.textMuted,
                  ),
                ),
              );
            }),
            SizedBox(height: AppSize.h2),
            Obx(() {
              final hidden = obscureConfirm.value;
              return TextFieldWidget(
                controller: confirmPasswordController,
                hint: 'Confirm password',
                obscureText: hidden,
                suffixIcon: IconButton(
                  onPressed: () => obscureConfirm.value = !hidden,
                  icon: Icon(
                    hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: AppColors.textMuted,
                  ),
                ),
              );
            }),
            SizedBox(height: AppSize.h3),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(result: false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.ink,
                      side: const BorderSide(color: AppColors.line),
                      minimumSize: const Size(0, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                    ),
                    child: const TextWidget(
                      title: 'Cancel',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      textColor: AppColors.ink,
                    ),
                  ),
                ),
                SizedBox(width: AppSize.w3),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Get.back(result: true),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.ink,
                      minimumSize: const Size(0, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                    ),
                    child: const TextWidget(
                      title: 'Update',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      textColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
