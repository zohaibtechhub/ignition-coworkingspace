import 'package:flutter/material.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/home/elevated_card_widget.dart';
import 'package:ignition_coworkingspace/widgets/home/slot_chip_widget.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class SlotsGridSectionWidget extends StatelessWidget {
  const SlotsGridSectionWidget({
    super.key,
    required this.isLoading,
    required this.slots,
    required this.bookingBusy,
    required this.canBook,
    required this.onSlotTap,
  });

  final bool isLoading;
  final List<Map<String, dynamic>> slots;
  final bool bookingBusy;
  final bool canBook;
  final void Function(Map<String, dynamic> slot) onSlotTap;

  static int _crossAxisCount(double maxWidth) {
    if (maxWidth >= 720) return 5;
    if (maxWidth >= 520) return 4;
    return 3;
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: AppSize.h8),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (slots.isEmpty) {
      return const ElevatedCardWidget(
        child: TextWidget(
          title:
              'No slots for this day (or nothing left after hiding past times).',
          textAlign: TextAlign.start,
          fontSize: 14,
          textColor: AppColors.textMuted,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final count = _crossAxisCount(constraints.maxWidth);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: count,
            crossAxisSpacing: AppSize.w3,
            mainAxisSpacing: AppSize.h3,
            childAspectRatio: 2.15,
          ),
          itemCount: slots.length,
          itemBuilder: (context, index) {
            final s = slots[index];
            return SlotChipWidget(
              slot: s,
              enabled: !bookingBusy && canBook,
              onAvailableTap: () => onSlotTap(s),
            );
          },
        );
      },
    );
  }
}
