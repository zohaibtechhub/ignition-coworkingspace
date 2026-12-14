import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/auth/auth_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_routes.dart';
import 'package:ignition_coworkingspace/core/services/api_services.dart';
import 'package:ignition_coworkingspace/core/services/user_auth_service.dart';
import 'package:ignition_coworkingspace/core/utils/app_snackbar.dart';
import 'package:ignition_coworkingspace/views/home/booking_history_view.dart';
import 'package:ignition_coworkingspace/widgets/dialog/confirm_dialog_widget.dart';
import 'package:ignition_coworkingspace/widgets/drawer/drawer_item_widget.dart';
import 'package:ignition_coworkingspace/widgets/home/change_password_dialog_widget.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class HomeDrawerWidget extends StatelessWidget {
  const HomeDrawerWidget({super.key, this.bookingsActive = false});

  /// True when this drawer is shown on the bookings screen.
  final bool bookingsActive;

  String _displayName(Map<String, dynamic>? user) {
    final name = user?['name']?.toString().trim() ?? '';
    if (name.isNotEmpty) return name;
    final email = user?['email']?.toString().trim() ?? '';
    if (email.contains('@')) return email.split('@').first;
    return 'Member';
  }

  void _closeThen(BuildContext context, VoidCallback action) {
    Navigator.pop(context);
    action();
  }

  Future<void> _changePassword(AuthController auth) async {
    final result = await ChangePasswordDialogWidget.show();
    if (result == null) return;

    final token = auth.sessionToken?.trim() ?? '';
    if (token.isEmpty) {
      AppSnackbar.warning('Password', 'Sign in again to change your password.');
      return;
    }

    try {
      await UserAuthService().changePassword(
        bearerToken: token,
        currentPassword: result.current,
        newPassword: result.next,
      );
      AppSnackbar.success('Password updated');
    } on UnauthorizedException {
      // Session expiry already sends the user to login.
    } catch (e) {
      AppSnackbar.errorFrom(e, title: 'Password');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Drawer(
      width: 280,
      backgroundColor: AppColors.canvas,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Obx(() {
          final user = auth.user.value;
          final email = user?['email']?.toString().trim() ?? '';
          final branch = user?['branchName']?.toString().trim() ?? '';

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextWidget(
                      title: _displayName(user),
                      textAlign: TextAlign.start,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      textColor: AppColors.ink,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (email.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      TextWidget(
                        title: email,
                        textAlign: TextAlign.start,
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        textColor: AppColors.textSecondary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (branch.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 16,
                            color: AppColors.primaryGold,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: TextWidget(
                              title: branch,
                              textAlign: TextAlign.start,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              textColor: AppColors.ink,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.line),
              const SizedBox(height: 8),
              DrawerItemWidget(
                icon: Icons.calendar_today_rounded,
                title: 'Book a desk',
                selected: !bookingsActive,
                onTap: () => _closeThen(context, () {
                  if (bookingsActive) Get.back();
                }),
              ),
              DrawerItemWidget(
                icon: Icons.receipt_long_rounded,
                title: 'Your bookings',
                selected: bookingsActive,
                onTap: () => _closeThen(context, () {
                  if (!bookingsActive) {
                    Get.to(() => const BookingHistoryView());
                  }
                }),
              ),
              const Spacer(),
              const Divider(height: 1, color: AppColors.line),
              DrawerItemWidget(
                icon: Icons.lock_outline_rounded,
                title: 'Change password',
                onTap: () => _closeThen(context, () => _changePassword(auth)),
              ),
              DrawerItemWidget(
                icon: Icons.logout_rounded,
                title: 'Log out',
                destructive: true,
                onTap: () async {
                  Navigator.pop(context);
                  final confirmed = await AppConfirmDialog.show(
                    title: 'Log out',
                    message: 'Sign out of your Ignition account?',
                    confirmLabel: 'Log out',
                    destructive: true,
                  );
                  if (!confirmed) return;
                  auth.logout();
                  Get.offAllNamed(AppRoutes.loginView);
                },
              ),
            ],
          );
        }),
      ),
    );
  }
}
