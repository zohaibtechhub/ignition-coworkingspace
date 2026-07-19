import 'package:flutter/material.dart';

import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class BookingDateCardWidget extends StatelessWidget {
  const BookingDateCardWidget({
    super.key,
    required this.dateLabel,
    required this.onTap,
  });

  final String dateLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bgCard,
      elevation: 2,
      shadowColor: const Color(0x1A0F172A),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: EdgeInsets.all(AppSize.w4),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(AppSize.w2),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  Icons.calendar_month_rounded,
                  color: AppColors.primaryBlue,
                  size: 26,
                ),
              ),
              SizedBox(width: AppSize.w4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const TextWidget(
                      title: 'Selected date',
                      textAlign: TextAlign.start,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      textColor: AppColors.textMuted,
                    ),
                    SizedBox(height: AppSize.h0_5),
                    TextWidget(
                      title: dateLabel,
                      textAlign: TextAlign.start,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      textColor: AppColors.textPrimary,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
