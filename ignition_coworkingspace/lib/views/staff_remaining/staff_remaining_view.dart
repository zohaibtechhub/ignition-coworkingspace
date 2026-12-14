import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/staff_remaining/staff_remaining_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/shimmer/shimmer_widget.dart';
import 'package:ignition_coworkingspace/widgets/staffbooking/staff_drawer_widget.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class StaffRemainingView extends GetView<StaffRemainingController> {
  const StaffRemainingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      drawer: const StaffDrawerWidget(section: StaffDrawerSection.remaining),
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.ink,
        iconTheme: const IconThemeData(color: AppColors.ink),
        title: const TextWidget(
          title: 'Booking remaining',
          fontSize: 20,
          fontWeight: FontWeight.w800,
          textColor: AppColors.ink,
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.ink,
        onRefresh: () => controller.load(reset: true),
        child: Obx(() {
          final items = controller.items.toList();
          final loading = controller.loading.value;
          final month = controller.monthLabel.value;

          if (items.isEmpty && loading) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(AppSize.w5, 8, AppSize.w5, AppSize.h4),
              children: const [
                Shimmer(child: _RemainingTileSkeleton()),
                Shimmer(child: _RemainingTileSkeleton()),
                Shimmer(child: _RemainingTileSkeleton()),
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
                        Icons.event_available_outlined,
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
                    ],
                  ),
                ),
              ],
            );
          }

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(AppSize.w5, 8, AppSize.w5, AppSize.h4),
            children: [
              if (month.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TextWidget(
                    title: 'This month · $month',
                    textAlign: TextAlign.start,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    textColor: AppColors.textSecondary,
                  ),
                ),
              ...items.map((user) => _RemainingTile(user: user)),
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

class _RemainingTile extends StatelessWidget {
  const _RemainingTile({required this.user});

  final Map<String, dynamic> user;

  int _int(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse('$value') ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final name = '${user['name'] ?? ''}'.trim();
    final email = '${user['email'] ?? ''}'.trim();
    final branch = '${user['branchName'] ?? ''}'.trim();
    final blocked = user['blocked'] == true;
    final remaining = _int(user['remainingThisMonth']);
    final used = _int(user['usedThisMonth']);
    final max = _int(user['maxPerMonth']);
    final noneLeft = remaining <= 0;
    final progress = max > 0 ? (remaining / max).clamp(0.0, 1.0) : 0.0;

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextWidget(
                          title: name.isEmpty ? '—' : name,
                          textAlign: TextAlign.start,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          textColor: AppColors.ink,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        TextWidget(
                          title: email.isEmpty ? '—' : email,
                          textAlign: TextAlign.start,
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          textColor: AppColors.textSecondary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    children: [
                      TextWidget(
                        title: '$remaining',
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        textColor: noneLeft ? AppColors.error : AppColors.ink,
                      ),
                      TextWidget(
                        title: 'left',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        textColor: noneLeft
                            ? AppColors.error
                            : AppColors.textSecondary,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: AppColors.line,
                  color: noneLeft ? AppColors.error : AppColors.primaryGold,
                ),
              ),
              const SizedBox(height: 6),
              TextWidget(
                title: [
                  if (branch.isNotEmpty) branch,
                  if (blocked) 'Blocked',
                  '$used of $max used',
                ].join(' · '),
                textAlign: TextAlign.start,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                textColor: AppColors.textSecondary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RemainingTileSkeleton extends StatelessWidget {
  const _RemainingTileSkeleton();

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
              ShimmerBone(height: 6, radius: 99),
              SizedBox(height: 8),
              ShimmerBone(width: 120, height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
