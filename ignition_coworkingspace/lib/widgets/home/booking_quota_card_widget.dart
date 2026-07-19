import 'package:flutter/material.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/home/elevated_card_widget.dart';
import 'package:ignition_coworkingspace/widgets/home/round_icon_badge_widget.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class BookingQuotaCardWidget extends StatelessWidget {
  const BookingQuotaCardWidget({
    super.key,
    required this.isInitialLoading,
    required this.maxPerMonth,
    required this.usedThisMonth,
    required this.remainingThisMonth,
    required this.monthLabel,
  });

  final bool isInitialLoading;
  final int maxPerMonth;
  final int usedThisMonth;
  final int remainingThisMonth;
  final String monthLabel;

  @override
  Widget build(BuildContext context) {
    if (isInitialLoading && maxPerMonth == 0) {
      return ElevatedCardWidget(
        child: SizedBox(
          height: AppSize.h8,
          child: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final progress = maxPerMonth > 0
        ? (usedThisMonth / maxPerMonth).clamp(0.0, 1.0)
        : 0.0;
    final rem = remainingThisMonth;

    return ElevatedCardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const RoundIconBadgeWidget(
                icon: Icons.event_available_rounded,
                color: AppColors.success,
              ),
              SizedBox(width: AppSize.w3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const TextWidget(
                      title: 'Monthly booking allowance',
                      textAlign: TextAlign.start,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      textColor: AppColors.textMuted,
                    ),
                    SizedBox(height: AppSize.h0_5),
                    TextWidget(
                      title: monthLabel.isNotEmpty
                          ? '$rem of $maxPerMonth used · $monthLabel'
                          : '$rem of $maxPerMonth used this month',
                      textAlign: TextAlign.start,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      textColor: AppColors.textPrimary,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppSize.h3),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.bgMuted,
              color: rem == 0 ? AppColors.error : AppColors.success,
            ),
          ),
          SizedBox(height: AppSize.h2),
          TextWidget(
            title:
                'System limit: max $maxPerMonth active bookings per user per month (pending + approved).',
            textAlign: TextAlign.start,
            fontSize: 12,
            fontWeight: FontWeight.w400,
            textColor: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
