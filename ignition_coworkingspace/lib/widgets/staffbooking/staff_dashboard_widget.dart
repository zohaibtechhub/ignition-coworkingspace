import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/home/staff_booking_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/shimmer/shimmer_widget.dart';
import 'package:ignition_coworkingspace/widgets/staffbooking/staff_booking.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class StaffDashboardWidget extends GetView<StaffBookingController> {
  const StaffDashboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final loading =
          controller.bookingsLoading.value && controller.recentBookings.isEmpty;
      final waiting = controller.countFor('pending');

      return RefreshIndicator(
        color: AppColors.ink,
        onRefresh: controller.refreshDashboard,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(AppSize.w5, 8, AppSize.w5, AppSize.h4),
          children: [
            if (controller.missingBranch.value) ...[
              const TextWidget(
                title: 'No branch assigned',
                textAlign: TextAlign.start,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                textColor: AppColors.error,
              ),
              const SizedBox(height: 12),
            ],
            if (loading)
              const Shimmer(
                child: Column(
                  children: [
                    ShimmerBone(height: 148, radius: 22),
                    SizedBox(height: 10),
                    ShimmerBone(height: 72, radius: 16),
                  ],
                ),
              )
            else ...[
              _WaitingCard(
                waiting: waiting,
                onReview: () => controller.showBookings('pending'),
              ),
              const SizedBox(height: 10),
              _CountStrip(
                approved: controller.countFor('approved'),
                today: controller.countFor('today'),
                onApproved: () => controller.showBookings('approved'),
                onToday: () => controller.showBookings('all'),
              ),
            ],
            const SizedBox(height: 22),
            Row(
              children: [
                const Expanded(
                  child: TextWidget(
                    title: 'Latest bookings',
                    textAlign: TextAlign.start,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    textColor: AppColors.ink,
                  ),
                ),
                GestureDetector(
                  onTap: () => controller.showBookings('all'),
                  child: const TextWidget(
                    title: 'View all',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    textColor: AppColors.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!loading && controller.recentBookings.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: TextWidget(
                  title: 'No bookings yet',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  textColor: AppColors.textSecondary,
                ),
              )
            else
              for (final booking in controller.recentBookings)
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
          ],
        ),
      );
    });
  }
}

class _WaitingCard extends StatelessWidget {
  const _WaitingCard({required this.waiting, required this.onReview});

  final int waiting;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final clear = waiting == 0;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TextWidget(
              title: 'WAITING',
              textAlign: TextAlign.start,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              textColor: AppColors.primaryGold,
              letterSpacing: 1.1,
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                TextWidget(
                  title: '$waiting',
                  textAlign: TextAlign.start,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  textColor: Colors.white,
                  height: 1,
                ),
                SizedBox(width: AppSize.w2),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: TextWidget(
                    title: waiting == 1 ? 'request' : 'requests',
                    textAlign: TextAlign.start,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    textColor: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextWidget(
              title: clear
                  ? 'Nothing is waiting for a decision.'
                  : 'These bookings still need approve or reject.',
              textAlign: TextAlign.start,
              fontSize: 13,
              fontWeight: FontWeight.w400,
              textColor: Colors.white.withValues(alpha: 0.62),
            ),
            if (!clear) ...[
              const SizedBox(height: 14),
              GestureDetector(
                onTap: onReview,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.primaryGold,
                    borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: TextWidget(
                      title: 'Review',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      textColor: AppColors.ink,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CountStrip extends StatelessWidget {
  const _CountStrip({
    required this.approved,
    required this.today,
    required this.onApproved,
    required this.onToday,
  });

  final int approved;
  final int today;
  final VoidCallback onApproved;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          _Count(
            value: approved,
            label: 'Approved',
            onTap: onApproved,
          ),
          const _Divider(),
          _Count(
            value: today,
            label: 'Today',
            onTap: onToday,
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 36, color: AppColors.line);
  }
}

class _Count extends StatelessWidget {
  const _Count({
    required this.value,
    required this.label,
    required this.onTap,
  });

  final int value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              TextWidget(
                title: '$value',
                fontSize: 20,
                fontWeight: FontWeight.w800,
                textColor: AppColors.ink,
                height: 1,
              ),
              const SizedBox(height: 4),
              TextWidget(
                title: label,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                textColor: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
