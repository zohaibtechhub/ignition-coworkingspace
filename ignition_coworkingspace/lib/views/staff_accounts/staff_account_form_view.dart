import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/staff_accounts/staff_accounts_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';
import 'package:ignition_coworkingspace/widgets/text_field/text_field_widget.dart';

class StaffAccountFormView extends GetView<StaffAccountsController> {
  const StaffAccountFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final isEdit = controller.isEditing;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.ink,
        title: TextWidget(
          title: isEdit ? 'Edit staff' : 'Add staff',
          fontSize: 18,
          fontWeight: FontWeight.w800,
          textColor: AppColors.ink,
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
                title: 'Name',
                textAlign: TextAlign.start,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                textColor: AppColors.textSecondary,
              ),
              SizedBox(height: AppSize.h1),
              TextFieldWidget(
                controller: controller.nameController,
                hint: 'Full name',
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
              ),
              SizedBox(height: AppSize.h3),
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
                hint: 'email@example.com',
                keyboardType: TextInputType.emailAddress,
                textInputAction: isEdit
                    ? TextInputAction.done
                    : TextInputAction.next,
                autocorrect: false,
              ),
              if (!isEdit) ...[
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
                    hint: 'Create a password',
                    obscureText: hidden,
                    textInputAction: TextInputAction.next,
                    autocorrect: false,
                    suffixIcon: IconButton(
                      onPressed: () =>
                          controller.obscurePassword.value = !hidden,
                      icon: Icon(
                        hidden
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.textMuted,
                      ),
                    ),
                  );
                }),
              ],
              SizedBox(height: AppSize.h3),
              const TextWidget(
                title: 'Role',
                textAlign: TextAlign.start,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                textColor: AppColors.textSecondary,
              ),
              SizedBox(height: AppSize.h1),
              Obx(() {
                return _DropdownShell(
                  child: DropdownButton<String>(
                    value: controller.selectedRole.value,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(value: 'manager', child: Text('Manager')),
                      DropdownMenuItem(
                        value: 'super_admin',
                        child: Text('Super Admin'),
                      ),
                      DropdownMenuItem(
                        value: 'office_boy',
                        child: Text('Office Boy'),
                      ),
                    ],
                    onChanged: controller.onRoleChanged,
                  ),
                );
              }),
              SizedBox(height: AppSize.h3),
              const TextWidget(
                title: 'Branch',
                textAlign: TextAlign.start,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                textColor: AppColors.textSecondary,
              ),
              SizedBox(height: AppSize.h1),
              Obx(() {
                final role = controller.selectedRole.value;
                final options = controller.branches.toList();
                final value = controller.selectedBranchId.value ?? '';
                final known = options.any((b) => '${b['id']}' == value);
                final selected = known
                    ? value
                    : (role == 'super_admin' ? '' : null);
                return _DropdownShell(
                  child: DropdownButton<String>(
                    value: selected,
                    isExpanded: true,
                    hint: const TextWidget(
                      title: 'Select branch',
                      textAlign: TextAlign.start,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      textColor: AppColors.textMuted,
                    ),
                    items: [
                      if (role == 'super_admin')
                        const DropdownMenuItem(
                          value: '',
                          child: Text('All branches'),
                        ),
                      ...options.map(
                        (b) => DropdownMenuItem<String>(
                          value: '${b['id']}',
                          child: Text('${b['name'] ?? 'Branch'}'),
                        ),
                      ),
                    ],
                    onChanged: options.isEmpty && role != 'super_admin'
                        ? null
                        : (next) => controller.selectedBranchId.value = next,
                  ),
                );
              }),
              SizedBox(height: AppSize.h4),
              Obx(() {
                final saving = controller.saving.value;
                return FilledButton(
                  onPressed: saving ? null : controller.saveStaff,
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
                  child: saving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : TextWidget(
                          title: isEdit ? 'Save changes' : 'Save staff',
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

class _DropdownShell extends StatelessWidget {
  const _DropdownShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: DropdownButtonHideUnderline(child: child),
      ),
    );
  }
}
