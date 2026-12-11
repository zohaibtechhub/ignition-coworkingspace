import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/auth/auth_controller.dart';
import 'package:ignition_coworkingspace/controllers/home/staff_booking_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_routes.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/dialog/confirm_dialog_widget.dart';
import 'package:ignition_coworkingspace/widgets/shimmer/shimmer_widget.dart';
import 'package:ignition_coworkingspace/widgets/staffbooking/staff_booking.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class StaffBooking extends GetView<StaffBookingController> {
  const StaffBooking({super.key});

  static const statusFilters = [
    'all',
    'pending',
    'requested_more',
    'approved',
    'rejected',
    'cancelled',
  ];

  String _filterLabel(String filter) {
    switch (filter) {
      case 'all':
        return 'All';
      case 'requested_more':
        return 'Extra';
      case 'pending':
        return 'Pending';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      case 'cancelled':
        return 'Cancelled';
      default:
        return filter;
    }
  }

  Future<void> _logout() async {
    final confirmed = await AppConfirmDialog.show(
      title: 'Log out',
      message: 'Sign out of your staff account?',
      confirmLabel: 'Log out',
      destructive: true,
    );
    if (!confirmed) return;
    Get.find<AuthController>().logout();
    Get.offAllNamed(AppRoutes.loginView);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: false,
        title: const TextWidget(
          title: 'Bookings',
          textAlign: TextAlign.start,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          textColor: AppColors.ink,
        ),
        actions: [
          IconButton(
            tooltip: 'Log out',
            onPressed: _logout,
            color: AppColors.ink,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 36,
            child: Obx(() {
              final selected = controller.statusFilter.value;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: AppSize.w5),
                itemCount: statusFilters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 18),
                itemBuilder: (context, index) {
                  final filter = statusFilters[index];
                  final isSelected = filter == selected;
                  return GestureDetector(
                    onTap: () => controller.statusFilter.value = filter,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextWidget(
                          title: _filterLabel(filter),
                          fontSize: 14,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          textColor: isSelected
                              ? AppColors.ink
                              : AppColors.textMuted,
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: 2,
                          width: 18,
                          color: isSelected
                              ? AppColors.primaryGold
                              : Colors.transparent,
                        ),
                      ],
                    ),
                  );
                },
              );
            }),
          ),
          const SizedBox(height: 8),
          Obx(() {
            if (!controller.isBranchScoped) return const SizedBox.shrink();
            final label = controller.missingBranch.value
                ? 'No branch assigned to this account.'
                : controller.branchLabel;
            if (label.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: EdgeInsets.fromLTRB(AppSize.w5, 0, AppSize.w5, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextWidget(
                  title: label,
                  textAlign: TextAlign.start,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  textColor: controller.missingBranch.value
                      ? AppColors.error
                      : AppColors.textSecondary,
                ),
              ),
            );
          }),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.ink,
              onRefresh: controller.refreshAll,
              child: Obx(() {
                final filter = controller.statusFilter.value;
                final items = filter == 'all'
                    ? controller.bookingsList.toList()
                    : controller.bookingsList
                          .where((b) => '${b['status']}' == filter)
                          .toList();
                final loading = controller.bookingsLoading.value;

                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    AppSize.w5,
                    4,
                    AppSize.w5,
                    AppSize.h6,
                  ),
                  children: [
                    if (items.isEmpty && loading)
                      const Shimmer(
                        child: Column(
                          children: [
                            _StaffTileSkeleton(),
                            _StaffTileSkeleton(),
                            _StaffTileSkeleton(),
                            _StaffTileSkeleton(),
                          ],
                        ),
                      )
                    else if (items.isEmpty)
                      SizedBox(
                        height: MediaQuery.sizeOf(context).height * 0.42,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.inbox_outlined,
                              size: 28,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(height: 12),
                            TextWidget(
                              title: controller.missingBranch.value
                                  ? 'No branch assigned'
                                  : filter == 'all'
                                  ? 'No bookings yet'
                                  : 'Nothing in ${_filterLabel(filter)}',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              textColor: AppColors.ink,
                            ),
                            const SizedBox(height: 4),
                            TextWidget(
                              title: controller.missingBranch.value
                                  ? 'Ask an admin to assign your branch.'
                                  : filter == 'all'
                                  ? 'New requests for this branch will show up here.'
                                  : 'Try another status above.',
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              textColor: AppColors.textSecondary,
                            ),
                          ],
                        ),
                      )
                    else
                      for (final booking in items)
                        StaffBookingTileWidget(
                          booking: booking,
                          isOfficeBoy: controller.isOfficeBoy,
                          onApprove: () => controller.updateStatus(
                            '${booking['id']}',
                            'approved',
                          ),
                          onReject: () => controller.updateStatus(
                            '${booking['id']}',
                            'rejected',
                          ),
                        ),
                    if (loading && items.isNotEmpty)
                      const Shimmer(child: _StaffTileSkeleton()),
                    if (!loading &&
                        controller.page.value < controller.totalPages.value &&
                        items.isNotEmpty)
                      OutlinedButton(
                        onPressed: controller.loadMoreBookings,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.ink,
                          minimumSize: const Size.fromHeight(46),
                          side: const BorderSide(color: AppColors.line),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
                        child: const TextWidget(
                          title: 'Load more',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          textColor: AppColors.ink,
                        ),
                      ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _StaffTileSkeleton extends StatelessWidget {
  const _StaffTileSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.line),
        ),
        child: const Padding(
          padding: EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ShimmerBone(width: 140, height: 16),
                    ),
                  ),
                  SizedBox(width: 8),
                  ShimmerBone(width: 68, height: 22, radius: 999),
                ],
              ),
              SizedBox(height: 8),
              ShimmerBone(width: 180, height: 12),
              SizedBox(height: 6),
              ShimmerBone(width: 110, height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
