import 'package:flutter/material.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/utils/time_format_utils.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class SlotChipWidget extends StatelessWidget {
  const SlotChipWidget({
    super.key,
    required this.slot,
    required this.bookingBusy,
    required this.canBook,
    required this.onAvailableTap,
    this.onConfirmExtraBooking,
  });

  final Map<String, dynamic> slot;
  final bool bookingBusy;
  final bool canBook;
  final VoidCallback onAvailableTap;
  final VoidCallback? onConfirmExtraBooking;

  @override
  Widget build(BuildContext context) {
    final status = '${slot['status'] ?? ''}';
    final fullLabel = TimeFormatUtils.fromSlot(slot);
    final available = status == 'available';

    final accent = switch (status) {
      'available' => AppColors.primaryGold,
      'pending' => AppColors.warning,
      _ => AppColors.line,
    };

    return Material(
      color: available ? AppColors.bgCard : AppColors.canvas,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: !available
            ? null
            : () {
                if (bookingBusy) return;
                if (!canBook) {
                  if (onConfirmExtraBooking != null) {
                    onConfirmExtraBooking!();
                  } else {
                    onAvailableTap();
                  }
                  return;
                }
                onAvailableTap();
              },
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.line),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                Container(
                  width: 3,
                  height: 16,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextWidget(
                    title: fullLabel,
                    textAlign: TextAlign.start,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    textColor: available ? AppColors.ink : AppColors.textMuted,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
