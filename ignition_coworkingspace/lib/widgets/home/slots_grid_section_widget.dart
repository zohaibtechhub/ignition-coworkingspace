import 'package:flutter/material.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/home/slot_chip_widget.dart';
import 'package:ignition_coworkingspace/widgets/shimmer/shimmer_widget.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class SlotsGridSectionWidget extends StatelessWidget {
  const SlotsGridSectionWidget({
    super.key,
    required this.isLoading,
    required this.slots,
    required this.bookingBusy,
    required this.canBook,
    required this.onSlotTap,
    this.onConfirmExtraBooking,
  });

  final bool isLoading;
  final List<Map<String, dynamic>> slots;
  final bool bookingBusy;
  final bool canBook;
  final void Function(Map<String, dynamic> slot) onSlotTap;
  final void Function(Map<String, dynamic> slot)? onConfirmExtraBooking;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const _SlotsGridSkeleton();
    }

    if (slots.isEmpty) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.line),
        ),
        child: Padding(
          padding: EdgeInsets.all(AppSize.w4),
          child: const TextWidget(
            title: 'No open times on this day.',
            textAlign: TextAlign.start,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            textColor: AppColors.textSecondary,
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final count = constraints.maxWidth >= 700 ? 3 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: count,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            mainAxisExtent: 52,
          ),
          itemCount: slots.length,
          itemBuilder: (context, index) {
            final slot = slots[index];
            return SlotChipWidget(
              slot: slot,
              bookingBusy: bookingBusy,
              canBook: canBook,
              onAvailableTap: () => onSlotTap(slot),
              onConfirmExtraBooking: () {
                if (onConfirmExtraBooking != null) {
                  onConfirmExtraBooking!(slot);
                } else {
                  onSlotTap(slot);
                }
              },
            );
          },
        );
      },
    );
  }
}

class _SlotsGridSkeleton extends StatelessWidget {
  const _SlotsGridSkeleton();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = constraints.maxWidth >= 700 ? 3 : 2;
        return Shimmer(
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: count,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              mainAxisExtent: 52,
            ),
            itemCount: count * 3,
            itemBuilder: (context, index) {
              return DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.line),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: [
                      ShimmerBone(width: 3, height: 16, radius: 4),
                      SizedBox(width: 8),
                      ShimmerBone(width: 88, height: 12, radius: 6),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
