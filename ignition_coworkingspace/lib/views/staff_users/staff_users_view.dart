import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/staff_users/staff_users_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/shimmer/shimmer_widget.dart';
import 'package:ignition_coworkingspace/widgets/staff_users/staff_user_tile_widget.dart';
import 'package:ignition_coworkingspace/widgets/staffbooking/staff_drawer_widget.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class StaffUsersView extends GetView<StaffUsersController> {
  const StaffUsersView({super.key});

  void _onAction(Map<String, dynamic> user, String action) {
    switch (action) {
      case 'edit':
        controller.openEdit(user);
      case 'password':
        controller.changePassword(user);
      case 'block':
        controller.toggleBlock(user);
      case 'delete':
        controller.deleteUser(user);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      drawer: const StaffDrawerWidget(section: StaffDrawerSection.users),
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.ink,
        iconTheme: const IconThemeData(color: AppColors.ink),
        title: const TextWidget(
          title: 'Users',
          fontSize: 20,
          fontWeight: FontWeight.w800,
          textColor: AppColors.ink,
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.openCreate,
        backgroundColor: AppColors.ink,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const TextWidget(
          title: 'Add user',
          fontSize: 14,
          fontWeight: FontWeight.w700,
          textColor: Colors.white,
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.ink,
        onRefresh: () => controller.loadUsers(reset: true),
        child: Obx(() {
          final items = controller.items.toList();
          final loading = controller.loading.value;

          if (items.isEmpty && loading) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                AppSize.w5,
                8,
                AppSize.w5,
                AppSize.h10,
              ),
              children: const [
                Shimmer(child: _UserTileSkeleton()),
                Shimmer(child: _UserTileSkeleton()),
                Shimmer(child: _UserTileSkeleton()),
              ],
            );
          }

          if (items.isEmpty) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.55,
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.group_outlined,
                        size: 40,
                        color: AppColors.textMuted,
                      ),
                      SizedBox(height: 14),
                      TextWidget(
                        title: 'No users yet',
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        textColor: AppColors.ink,
                      ),
                      SizedBox(height: 6),
                      TextWidget(
                        title: 'Add a member account to get started.',
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        textColor: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ],
            );
          }

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              AppSize.w5,
              8,
              AppSize.w5,
              AppSize.h10,
            ),
            children: [
              ...items.map(
                (user) => StaffUserTileWidget(
                  user: user,
                  branchLabel: controller.branchLabel(
                    user['branchId']?.toString(),
                  ),
                  onMenuSelected: (action) => _onAction(user, action),
                ),
              ),
              if (loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              else if (controller.page.value < controller.totalPages.value)
                Padding(
                  padding: EdgeInsets.only(top: AppSize.h1),
                  child: OutlinedButton(
                    onPressed: controller.loadMore,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.ink,
                      side: const BorderSide(color: AppColors.ink),
                      padding: EdgeInsets.symmetric(vertical: AppSize.h2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                    ),
                    child: const TextWidget(
                      title: 'Load more',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      textColor: AppColors.ink,
                    ),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _UserTileSkeleton extends StatelessWidget {
  const _UserTileSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSize.h1),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.line),
        ),
        child: Padding(
          padding: EdgeInsets.all(AppSize.w4),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerBone(width: 140, height: 14),
              SizedBox(height: 8),
              ShimmerBone(width: 180, height: 12),
              SizedBox(height: 12),
              ShimmerBone(width: 100, height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
