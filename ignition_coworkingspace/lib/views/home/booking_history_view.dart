import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/home/home_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/home/booking_history_section_widget.dart';
import 'package:ignition_coworkingspace/widgets/home/home_drawer_widget.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class BookingHistoryView extends StatefulWidget {
  const BookingHistoryView({super.key});

  @override
  State<BookingHistoryView> createState() => _BookingHistoryViewState();
}

class _BookingHistoryViewState extends State<BookingHistoryView> {
  late final HomeController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<HomeController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadHistory(reset: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      drawer: const HomeDrawerWidget(bookingsActive: true),
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: Get.back,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const TextWidget(
          title: 'Your bookings',
          fontSize: 17,
          fontWeight: FontWeight.w700,
          textColor: AppColors.ink,
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              tooltip: 'Menu',
              onPressed: () => Scaffold.of(context).openDrawer(),
              icon: const Icon(Icons.menu_rounded),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.ink,
        onRefresh: () => controller.loadHistory(reset: true),
        child: Obx(
          () => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              AppSize.w5,
              8,
              AppSize.w5,
              AppSize.h6,
            ),
            children: [
              BookingHistorySectionWidget(
                items: controller.historyItems.toList(),
                isLoading: controller.historyLoading.value,
                currentPage: controller.historyPage.value,
                totalPages: controller.historyTotalPages.value,
                onLoadMore: controller.loadMoreHistory,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
