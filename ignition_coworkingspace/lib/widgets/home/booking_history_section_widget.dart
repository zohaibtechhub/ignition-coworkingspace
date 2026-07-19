import 'package:flutter/material.dart';

import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/home/booking_history_tile_widget.dart';
import 'package:ignition_coworkingspace/widgets/home/elevated_card_widget.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class BookingHistorySectionWidget extends StatelessWidget {
  const BookingHistorySectionWidget({
    super.key,
    required this.items,
    required this.isLoading,
    required this.currentPage,
    required this.totalPages,
    required this.onLoadMore,
  });

  final List<Map<String, dynamic>> items;
  final bool isLoading;
  final int currentPage;
  final int totalPages;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (items.isEmpty && isLoading)
          Padding(
            padding: EdgeInsets.symmetric(vertical: AppSize.h6),
            child: const Center(child: CircularProgressIndicator()),
          )
        else if (items.isEmpty)
          const ElevatedCardWidget(
            child: TextWidget(
              title: 'No bookings yet.',
              textAlign: TextAlign.start,
              fontSize: 14,
              textColor: AppColors.textMuted,
            ),
          )
        else ...[
          ...items.map((b) => BookingHistoryTileWidget(booking: b)),
          if (isLoading)
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSize.h3),
              child: const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
        if (!isLoading && currentPage < totalPages && items.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: AppSize.h3),
            child: OutlinedButton(
              onPressed: onLoadMore,
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: AppSize.h2),
                side: const BorderSide(color: AppColors.primaryBlue),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              child: const TextWidget(
                title: 'Load more',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                textColor: AppColors.primaryBlue,
              ),
            ),
          ),
      ],
    );
  }
}
