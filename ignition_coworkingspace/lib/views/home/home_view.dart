import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/home/home_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/home/booking_date_card_widget.dart';
import 'package:ignition_coworkingspace/widgets/home/booking_quota_card_widget.dart';
import 'package:ignition_coworkingspace/widgets/home/home_drawer_widget.dart';
import 'package:ignition_coworkingspace/widgets/home/home_header_widget.dart';
import 'package:ignition_coworkingspace/widgets/home/section_title_widget.dart';
import 'package:ignition_coworkingspace/widgets/home/slots_grid_section_widget.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      drawer: const HomeDrawerWidget(),
      body: RefreshIndicator(
        color: AppColors.ink,
        onRefresh: controller.refreshAll,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(child: HomeHeaderWidget()),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                AppSize.w5,
                12,
                AppSize.w5,
                AppSize.h4,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Obx(
                      () => BookingQuotaCardWidget(
                        isInitialLoading: controller.quotaLoading.value,
                        maxPerMonth: controller.quotaMax.value,
                        usedThisMonth: controller.quotaUsed.value,
                        remainingThisMonth: controller.quotaRemaining.value,
                        monthLabel: controller.quotaMonthLabel.value,
                        extraPrice: controller.quotaExtraPrice.value,
                      ),
                    ),
                    SizedBox(height: 20),
                    const SectionTitleWidget(title: 'Date'),
                    const SizedBox(height: 8),
                    Obx(
                      () => BookingDateCardWidget(
                        dateLabel: HomeController.formatYmd(
                          controller.selectedDate.value,
                        ),
                        onTap: controller.pickDate,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const SectionTitleWidget(title: 'Open slots'),
                    const SizedBox(height: 8),
                    Obx(
                      () => SlotsGridSectionWidget(
                        isLoading: controller.slotsLoading.value,
                        slots: controller.visibleSlots,
                        bookingBusy: controller.bookingSubmitting.value,
                        canBook: controller.quotaRemaining.value > 0,
                        onSlotTap: controller.confirmAndBook,
                        onConfirmExtraBooking: controller.confirmAndBook,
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
