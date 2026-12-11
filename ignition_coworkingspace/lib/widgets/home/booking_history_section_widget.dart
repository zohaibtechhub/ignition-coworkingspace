import 'package:flutter/material.dart';

import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/home/booking_history_tile_widget.dart';
import 'package:ignition_coworkingspace/widgets/shimmer/shimmer_widget.dart';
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
          const Shimmer(
            child: Column(
              children: [
                _HistoryTileSkeleton(),
                _HistoryTileSkeleton(),
                _HistoryTileSkeleton(),
                _HistoryTileSkeleton(),
              ],
            ),
          )
        else if (items.isEmpty)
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
                  title: 'No bookings yet',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  textColor: AppColors.ink,
                ),
                SizedBox(height: 6),
                TextWidget(
                  title:
                      'When you book a desk, your requests and past visits will show up here.',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  textColor: AppColors.textSecondary,
                  height: 1.4,
                ),
              ],
            ),
          )
        else ...[
          ...items.map((b) => BookingHistoryTileWidget(booking: b)),
          if (isLoading) const Shimmer(child: _HistoryTileSkeleton()),
        ],
        if (!isLoading && currentPage < totalPages && items.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: AppSize.h1),
            child: OutlinedButton(
              onPressed: onLoadMore,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.ink,
                padding: EdgeInsets.symmetric(vertical: AppSize.h2),
                side: const BorderSide(color: AppColors.ink),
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
  }
}

class _HistoryTileSkeleton extends StatelessWidget {
  const _HistoryTileSkeleton();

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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ShimmerBone(width: 4, height: 44, radius: 4),
              SizedBox(width: AppSize.w3),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBone(width: 132, height: 14),
                    SizedBox(height: 6),
                    ShimmerBone(width: 96, height: 12),
                    SizedBox(height: 6),
                    ShimmerBone(width: 72, height: 10),
                  ],
                ),
              ),
              SizedBox(width: AppSize.w2),
              const ShimmerBone(width: 64, height: 22, radius: 999),
            ],
          ),
        ),
      ),
    );
  }
}
