import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/core/services/api_services.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

/// Centralized snackbars (success / error / warning / info) for consistent UX.
abstract final class AppSnackbar {
  AppSnackbar._();

  static const Duration _defaultDuration = Duration(seconds: 3);
  static const Duration _errorDuration = Duration(seconds: 4);

  static void _show({
    required String title,
    String? message,
    required Color accent,
    required IconData icon,
    required Duration duration,
  }) {
    Get.closeAllSnackbars();

    final body = message?.trim();
    final hasBody = body != null && body.isNotEmpty;

    Get.snackbar(
      '',
      '',
      snackPosition: SnackPosition.BOTTOM,
      duration: duration,
      margin: EdgeInsets.fromLTRB(AppSize.w5, 0, AppSize.w5, AppSize.h4),
      padding: EdgeInsets.zero,
      borderRadius: AppRadius.lg,
      backgroundColor: Colors.transparent,
      barBlur: 0,
      isDismissible: true,
      forwardAnimationCurve: Curves.easeOutCubic,
      reverseAnimationCurve: Curves.easeInCubic,
      titleText: const SizedBox.shrink(),
      messageText: Material(
        elevation: 0,
        color: AppColors.bgCard,
        shadowColor: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: Color.fromRGBO(226, 232, 240, 0.95),
            ),
            boxShadow: AppShadows.shadowMd,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(width: 4, color: accent),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSize.w4,
                        vertical: AppSize.h3,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(icon, color: accent, size: 24),
                          SizedBox(width: AppSize.w3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextWidget(
                                  title: title,
                                  textAlign: TextAlign.start,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  textColor: AppColors.textPrimary,
                                ),
                                if (hasBody) ...[
                                  SizedBox(height: AppSize.h1),
                                  TextWidget(
                                    title: body,
                                    textAlign: TextAlign.start,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w400,
                                    textColor: AppColors.textSecondary,
                                    maxLines: 6,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static void success(String title, [String? message]) {
    _show(
      title: title,
      message: message,
      accent: AppColors.success,
      icon: Icons.check_circle_rounded,
      duration: _defaultDuration,
    );
  }

  static void error(String title, [String? message]) {
    _show(
      title: title,
      message: message,
      accent: AppColors.error,
      icon: Icons.error_outline_rounded,
      duration: _errorDuration,
    );
  }

  static void warning(String title, [String? message]) {
    _show(
      title: title,
      message: message,
      accent: AppColors.warning,
      icon: Icons.warning_amber_rounded,
      duration: _defaultDuration,
    );
  }

  static void info(String title, [String? message]) {
    _show(
      title: title,
      message: message,
      accent: AppColors.info,
      icon: Icons.info_outline_rounded,
      duration: _defaultDuration,
    );
  }

  /// Strips a leading `Exception:` from thrown objects.
  static void errorFrom(Object err, {String title = 'Something went wrong'}) {
    if (err is UnauthorizedException) return;
    final raw = err.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
    error(title, raw);
  }
}
