import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/home/home_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/home/booking_date_card_widget.dart';
import 'package:ignition_coworkingspace/widgets/home/booking_history_section_widget.dart';
import 'package:ignition_coworkingspace/widgets/home/booking_quota_card_widget.dart';
import 'package:ignition_coworkingspace/widgets/home/home_sliver_app_bar_widget.dart';
import 'package:ignition_coworkingspace/widgets/home/section_title_widget.dart';
import 'package:ignition_coworkingspace/widgets/home/slots_grid_section_widget.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: RefreshIndicator(
        onRefresh: controller.refreshAll,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const HomeSliverAppBarWidget(),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                AppSize.w5,
                AppSize.h3,
                AppSize.w5,
                AppSize.h8,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Obx(
                    //   () => BranchLocationCardWidget(
                    //     branchId: controller.userBranchId,
                    //     branchName: controller.userBranchName,
                    //   ),
                    // ),
                    SizedBox(height: AppSize.h1),
                    Obx(
                      () => BookingQuotaCardWidget(
                        isInitialLoading: controller.quotaLoading.value,
                        maxPerMonth: controller.quotaMax.value,
                        usedThisMonth: controller.quotaUsed.value,
                        remainingThisMonth: controller.quotaRemaining.value,
                        monthLabel: controller.quotaMonthLabel.value,
                      ),
                    ),
                    SizedBox(height: AppSize.h4),
                    const SectionTitleWidget(title: 'When'),
                    SizedBox(height: AppSize.h2),
                    Obx(
                      () => BookingDateCardWidget(
                        dateLabel: HomeController.formatYmd(
                          controller.selectedDate.value,
                        ),
                        onTap: controller.pickDate,
                      ),
                    ),
                    SizedBox(height: AppSize.h4),
                    const SectionTitleWidget(title: 'Available slots'),
                    // SizedBox(height: AppSize.h3),
                    Obx(
                      () => SlotsGridSectionWidget(
                        isLoading: controller.slotsLoading.value,
                        slots: controller.visibleSlots,
                        bookingBusy: controller.bookingSubmitting.value,
                        canBook: controller.quotaRemaining.value > 0,
                        onSlotTap: controller.confirmAndBook,
                      ),
                    ),
                    Obx(() {
                      final message = controller.slotsMessage.value.trim();
                      if (message.isEmpty) return const SizedBox.shrink();
                      return Padding(
                        padding: EdgeInsets.only(top: AppSize.h2),
                        child: TextWidget(
                          title: message,
                          textAlign: TextAlign.start,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          textColor: AppColors.warning,
                        ),
                      );
                    }),
                    SizedBox(height: AppSize.h6),
                    const SectionTitleWidget(title: 'My bookings'),
                    SizedBox(height: AppSize.h1),
                    const TextWidget(
                      title: 'Your requests at this branch.',
                      textAlign: TextAlign.start,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      textColor: AppColors.textMuted,
                    ),
                    SizedBox(height: AppSize.h3),
                    Obx(
                      () => BookingHistorySectionWidget(
                        items: controller.historyItems.toList(),
                        isLoading: controller.historyLoading.value,
                        currentPage: controller.historyPage.value,
                        totalPages: controller.historyTotalPages.value,
                        onLoadMore: controller.loadMoreHistory,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
