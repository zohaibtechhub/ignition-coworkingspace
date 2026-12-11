import 'package:flutter/material.dart';

import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/core/utils/time_format_utils.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

Color bookingStatusColor(String status) {
  switch (status) {
    case 'approved':
      return AppColors.success;
    case 'pending':
    case 'requested_more':
      return AppColors.warning;
    case 'rejected':
    case 'cancelled':
      return AppColors.error;
    default:
      return AppColors.textSecondary;
  }
}

String bookingStatusLabel(String status) {
  final cleaned = status.trim().replaceAll('_', ' ');
  if (cleaned.isEmpty) return 'Unknown';
  return cleaned[0].toUpperCase() + cleaned.substring(1);
}

class BookingHistoryTileWidget extends StatelessWidget {
  const BookingHistoryTileWidget({super.key, required this.booking});

  final Map<String, dynamic> booking;

  @override
  Widget build(BuildContext context) {
    final range = TimeFormatUtils.fromBooking(booking);
    final branch = '${booking['branchName'] ?? ''}';
    final status = '${booking['status'] ?? ''}';
    final color = bookingStatusColor(status);

    var dateLabel = range;
    var timeLabel = '';
    final sep = range.indexOf('·');
    if (sep >= 0) {
      dateLabel = TimeFormatUtils.prettyDate(range.substring(0, sep));
      timeLabel = range.substring(sep + 1).trim();
    }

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
              Container(
                width: 4,
                height: 44,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              SizedBox(width: AppSize.w3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextWidget(
                      title: dateLabel,
                      textAlign: TextAlign.start,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      textColor: AppColors.ink,
                    ),
                    if (timeLabel.isNotEmpty) ...[
                      SizedBox(height: AppSize.h0_5),
                      TextWidget(
                        title: timeLabel,
                        textAlign: TextAlign.start,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        textColor: AppColors.textSecondary,
                      ),
                    ],
                    if (branch.isNotEmpty && branch != '—') ...[
                      SizedBox(height: AppSize.h0_5),
                      TextWidget(
                        title: branch,
                        textAlign: TextAlign.start,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        textColor: AppColors.textMuted,
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: AppSize.w2),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSize.w2,
                  vertical: AppSize.h0_5,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: TextWidget(
                  title: bookingStatusLabel(status),
                  textAlign: TextAlign.center,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  textColor: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
