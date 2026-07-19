import 'package:flutter/material.dart';

import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

Color bookingStatusColor(String status) {
  switch (status) {
    case 'approved':
      return AppColors.success;
    case 'pending':
      return AppColors.warning;
    case 'rejected':
    case 'cancelled':
      return AppColors.error;
    default:
      return AppColors.textSecondary;
  }
}

class BookingHistoryTileWidget extends StatelessWidget {
  const BookingHistoryTileWidget({super.key, required this.booking});

  final Map<String, dynamic> booking;

  @override
  Widget build(BuildContext context) {
    final range = '${booking['timeRange'] ?? '—'}';
    final branch = '${booking['branchName'] ?? ''}';
    final status = '${booking['status'] ?? ''}';
    final color = bookingStatusColor(status);

    return Padding(
      padding: EdgeInsets.only(bottom: AppSize.h2),
      child: Material(
        color: AppColors.bgCard,
        elevation: 2,
        shadowColor: const Color(0x140F172A),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: EdgeInsets.all(AppSize.w4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextWidget(
                title: range,
                textAlign: TextAlign.start,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                textColor: AppColors.textPrimary,
              ),
              if (branch.isNotEmpty && branch != '—') ...[
                SizedBox(height: AppSize.h1),
                TextWidget(
                  title: branch,
                  textAlign: TextAlign.start,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  textColor: AppColors.textSecondary,
                ),
              ],
              SizedBox(height: AppSize.h2),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSize.w2,
                  vertical: AppSize.h0_5,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: TextWidget(
                  title: status.toUpperCase(),
                  textAlign: TextAlign.start,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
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
