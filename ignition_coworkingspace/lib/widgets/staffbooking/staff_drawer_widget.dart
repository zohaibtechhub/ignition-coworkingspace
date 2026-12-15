import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/auth/auth_controller.dart';
import 'package:ignition_coworkingspace/controllers/home/staff_booking_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_routes.dart';
import 'package:ignition_coworkingspace/widgets/dialog/confirm_dialog_widget.dart';
import 'package:ignition_coworkingspace/widgets/drawer/drawer_item_widget.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

enum StaffDrawerSection { dashboard, bookings, users, staff, remaining }

class StaffDrawerWidget extends StatelessWidget {
  const StaffDrawerWidget({super.key, required this.section});

  final StaffDrawerSection section;

  String _displayName(Map<String, dynamic>? user) {
    final name = user?['name']?.toString().trim() ?? '';
    if (name.isNotEmpty) return name;
    final email = user?['email']?.toString().trim() ?? '';
    if (email.contains('@')) return email.split('@').first;
    return 'Staff';
  }

  String _roleLabel(String? role) {
    switch (role) {
      case 'super_admin':
        return 'Super Admin';
      case 'office_boy':
        return 'Office Boy';
      case 'manager':
        return 'Manager';
      default:
        return 'Staff';
    }
  }

  void _closeThen(BuildContext context, VoidCallback action) {
    Navigator.pop(context);
    action();
  }

  bool get _canManageAccounts {
    final role = Get.find<AuthController>().user.value?['role']?.toString();
    return role == 'super_admin' || role == 'manager';
  }

  void _openSection(StaffDrawerSection target) {
    final managing =
        target == StaffDrawerSection.users || target == StaffDrawerSection.staff;
    if (managing && !_canManageAccounts) return;
    final home =
        target == StaffDrawerSection.dashboard ||
        target == StaffDrawerSection.bookings;
    if (home && Get.isRegistered<StaffBookingController>()) {
      final staff = Get.find<StaffBookingController>();
      if (target == StaffDrawerSection.dashboard) {
        staff.homeTab.value = 0;
      } else {
        staff.showBookings(staff.statusFilter.value);
      }
    }
    if (target == section) return;
    if (home) {
      Get.until((route) => route.settings.name == AppRoutes.usersBookings);
      return;
    }
    final route = switch (target) {
      StaffDrawerSection.users => AppRoutes.staffUsersView,
      StaffDrawerSection.staff => AppRoutes.staffAccountsView,
      StaffDrawerSection.remaining => AppRoutes.staffRemainingView,
      StaffDrawerSection.dashboard => AppRoutes.usersBookings,
      StaffDrawerSection.bookings => AppRoutes.usersBookings,
    };
    final onHome =
        section == StaffDrawerSection.dashboard ||
        section == StaffDrawerSection.bookings;
    if (onHome) {
      Get.toNamed(route);
    } else {
      Get.offNamed(route);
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
          final roleKey = user?['role']?.toString() ?? '';
          final role = _roleLabel(roleKey);
          final canManageAccounts =
              roleKey == 'super_admin' || roleKey == 'manager';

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
                    const SizedBox(height: 10),
                    TextWidget(
                      title: role,
                      textAlign: TextAlign.start,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      textColor: AppColors.ink,
                    ),
                    if (branch.isNotEmpty) ...[
                      const SizedBox(height: 8),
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
                icon: Icons.home_rounded,
                title: 'Dashboard',
                selected: section == StaffDrawerSection.dashboard,
                onTap: () => _closeThen(context, () {
                  _openSection(StaffDrawerSection.dashboard);
                }),
              ),
              DrawerItemWidget(
                icon: Icons.calendar_today_rounded,
                title: 'Bookings',
                selected: section == StaffDrawerSection.bookings,
                onTap: () => _closeThen(context, () {
                  _openSection(StaffDrawerSection.bookings);
                }),
              ),
              if (canManageAccounts) ...[
                DrawerItemWidget(
                  icon: Icons.group_outlined,
                  title: 'Users',
                  selected: section == StaffDrawerSection.users,
                  onTap: () => _closeThen(
                    context,
                    () => _openSection(StaffDrawerSection.users),
                  ),
                ),
                DrawerItemWidget(
                  icon: Icons.badge_outlined,
                  title: 'Staff',
                  selected: section == StaffDrawerSection.staff,
                  onTap: () => _closeThen(
                    context,
                    () => _openSection(StaffDrawerSection.staff),
                  ),
                ),
              ],
              DrawerItemWidget(
                icon: Icons.event_available_outlined,
                title: 'Remaining',
                selected: section == StaffDrawerSection.remaining,
                onTap: () => _closeThen(
                  context,
                  () => _openSection(StaffDrawerSection.remaining),
                ),
              ),
              const Spacer(),
              const Divider(height: 1, color: AppColors.line),
              DrawerItemWidget(
                icon: Icons.logout_rounded,
                title: 'Log out',
                destructive: true,
                onTap: () async {
                  Navigator.pop(context);
                  final confirmed = await AppConfirmDialog.show(
                    title: 'Log out',
                    message: 'Sign out of your staff account?',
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
