import 'package:flutter/material.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/utils/time_format_utils.dart';
import 'package:ignition_coworkingspace/widgets/home/booking_history_tile_widget.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class StaffBookingTileWidget extends StatelessWidget {
  const StaffBookingTileWidget({
    super.key,
    required this.booking,
    required this.isOfficeBoy,
    required this.onApprove,
    required this.onReject,
  });

  final Map<String, dynamic> booking;
  final bool isOfficeBoy;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final status = '${booking['status'] ?? 'pending'}';
    final isExtra = booking['isExtraBooking'] == true;
    final price = booking['price'] ?? 0;
    final userName = '${booking['userName'] ?? 'Guest'}';
    final branchName = '${booking['branchName'] ?? ''}';
    final range = TimeFormatUtils.fromBooking(booking);
    final color = bookingStatusColor(status);
    final needsDecision =
        !isOfficeBoy && (status == 'pending' || status == 'requested_more');

    var when = range;
    final sep = range.indexOf('·');
    if (sep >= 0) {
      final day = TimeFormatUtils.prettyDate(range.substring(0, sep));
      final time = range.substring(sep + 1).trim();
      when = '$day · $time';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.line),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextWidget(
                      title: userName,
                      textAlign: TextAlign.start,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      textColor: AppColors.ink,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: TextWidget(
                      title: bookingStatusLabel(status),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      textColor: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              TextWidget(
                title: when,
                textAlign: TextAlign.start,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                textColor: AppColors.textSecondary,
              ),
              if (branchName.isNotEmpty && branchName != '—')
                TextWidget(
                  title: isExtra ? '$branchName · Extra PKR $price' : branchName,
                  textAlign: TextAlign.start,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  textColor: AppColors.textMuted,
                )
              else if (isExtra)
                TextWidget(
                  title: 'Extra PKR $price',
                  textAlign: TextAlign.start,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  textColor: AppColors.primaryGold,
                ),
              if (needsDecision) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onReject,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          minimumSize: const Size.fromHeight(40),
                          side: const BorderSide(color: AppColors.line),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
                        child: const TextWidget(
                          title: 'Reject',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          textColor: AppColors.error,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: onApprove,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.ink,
                          minimumSize: const Size.fromHeight(40),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
                        child: const TextWidget(
                          title: 'Approve',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          textColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
