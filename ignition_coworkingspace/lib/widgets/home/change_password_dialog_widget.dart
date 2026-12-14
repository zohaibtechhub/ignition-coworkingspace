import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';
import 'package:ignition_coworkingspace/widgets/text_field/text_field_widget.dart';

class ChangePasswordDialogWidget extends StatefulWidget {
  const ChangePasswordDialogWidget({super.key});

  /// Returns the current and new passwords, or null if cancelled.
  static Future<({String current, String next})?> show() {
    return Get.dialog<({String current, String next})>(
      const ChangePasswordDialogWidget(),
    );
  }

  @override
  State<ChangePasswordDialogWidget> createState() =>
      _ChangePasswordDialogWidgetState();
}

class _ChangePasswordDialogWidgetState extends State<ChangePasswordDialogWidget> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  var _hideCurrent = true;
  var _hideNext = true;
  var _hideConfirm = true;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    final current = _current.text;
    final next = _next.text;
    if (current.trim().isEmpty) {
      setState(() => _error = 'Enter your current password.');
      return;
    }
    if (next.length < 6) {
      setState(() => _error = 'Use at least 6 characters.');
      return;
    }
    if (next != _confirm.text) {
      setState(() => _error = 'Those passwords do not match.');
      return;
    }
    if (current.trim() == next.trim()) {
      setState(() => _error = 'Choose a different password.');
      return;
    }
    Get.back(result: (current: current, next: next));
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
            SizedBox(height: AppSize.h1),
            const TextWidget(
              title: 'Enter your current password, then choose a new one.',
              textAlign: TextAlign.start,
              fontSize: 13,
              fontWeight: FontWeight.w400,
              textColor: AppColors.textSecondary,
            ),
            SizedBox(height: AppSize.h3),
            TextFieldWidget(
              controller: _current,
              hint: 'Current password',
              obscureText: _hideCurrent,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              suffixIcon: IconButton(
                onPressed: () => setState(() => _hideCurrent = !_hideCurrent),
                icon: Icon(
                  _hideCurrent
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            SizedBox(height: AppSize.h2),
            TextFieldWidget(
              controller: _next,
              hint: 'New password',
              obscureText: _hideNext,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              suffixIcon: IconButton(
                onPressed: () => setState(() => _hideNext = !_hideNext),
                icon: Icon(
                  _hideNext
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            SizedBox(height: AppSize.h2),
            TextFieldWidget(
              controller: _confirm,
              hint: 'Confirm password',
              obscureText: _hideConfirm,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              onSubmitted: (_) => _submit(),
              suffixIcon: IconButton(
                onPressed: () => setState(() => _hideConfirm = !_hideConfirm),
                icon: Icon(
                  _hideConfirm
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            if (_error != null) ...[
              SizedBox(height: AppSize.h2),
              TextWidget(
                title: _error!,
                textAlign: TextAlign.start,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                textColor: AppColors.error,
              ),
            ],
            SizedBox(height: AppSize.h3),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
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
                    onPressed: _submit,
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
