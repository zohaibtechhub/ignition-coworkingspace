import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class AppConfirmDialog extends StatelessWidget {
  const AppConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel = 'Cancel',
    this.destructive = false,
    this.details = const [],
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;
  final List<String> details;

  static Future<bool> show({
    required String title,
    required String message,
    required String confirmLabel,
    String cancelLabel = 'Cancel',
    bool destructive = false,
    List<String> details = const [],
  }) async {
    final result = await Get.dialog<bool>(
      AppConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        destructive: destructive,
        details: details,
      ),
    );
    return result == true;
  }

  @override
  Widget build(BuildContext context) {
    final confirmColor = destructive ? AppColors.error : AppColors.ink;

    return Dialog(
      backgroundColor: AppColors.bgCard,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextWidget(
              title: title,
              textAlign: TextAlign.start,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              textColor: AppColors.ink,
            ),
            const SizedBox(height: 8),
            TextWidget(
              title: message,
              textAlign: TextAlign.start,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              textColor: AppColors.textSecondary,
              height: 1.4,
            ),
            if (details.isNotEmpty) ...[
              const SizedBox(height: 14),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < details.length; i++) ...[
                        if (i > 0) const SizedBox(height: 4),
                        TextWidget(
                          title: details[i],
                          textAlign: TextAlign.start,
                          fontSize: i == 0 ? 15 : 14,
                          fontWeight: i == 0
                              ? FontWeight.w700
                              : FontWeight.w500,
                          textColor: AppColors.ink,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(result: false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.ink,
                      minimumSize: const Size.fromHeight(46),
                      side: const BorderSide(color: AppColors.line),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    child: TextWidget(
                      title: cancelLabel,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      textColor: AppColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Get.back(result: true),
                    style: FilledButton.styleFrom(
                      backgroundColor: confirmColor,
                      minimumSize: const Size.fromHeight(46),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    child: TextWidget(
                      title: confirmLabel,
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
