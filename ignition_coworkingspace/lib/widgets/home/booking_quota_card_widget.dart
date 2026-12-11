import 'package:flutter/material.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/shimmer/shimmer_widget.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class BookingQuotaCardWidget extends StatelessWidget {
  const BookingQuotaCardWidget({
    super.key,
    required this.isInitialLoading,
    required this.maxPerMonth,
    required this.usedThisMonth,
    required this.remainingThisMonth,
    required this.monthLabel,
    this.extraPrice = 0,
  });

  final bool isInitialLoading;
  final int maxPerMonth;
  final int usedThisMonth;
  final int remainingThisMonth;
  final String monthLabel;
  final num extraPrice;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: isInitialLoading && maxPerMonth == 0
            ? const _QuotaSkeleton()
            : _body(),
      ),
    );
  }

  Widget _body() {
    final progress = maxPerMonth > 0
        ? (usedThisMonth / maxPerMonth).clamp(0.0, 1.0)
        : 0.0;
    final month = monthLabel.trim().isEmpty ? 'This month' : monthLabel.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextWidget(
          title: month.toUpperCase(),
          textAlign: TextAlign.start,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          textColor: AppColors.primaryGold,
          letterSpacing: 1.1,
        ),
        SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            TextWidget(
              title: '$remainingThisMonth',
              textAlign: TextAlign.start,
              fontSize: 32,
              fontWeight: FontWeight.w800,
              textColor: Colors.white,
              height: 1,
            ),
            SizedBox(width: AppSize.w2),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: TextWidget(
                title: remainingThisMonth == 1
                    ? 'booking left'
                    : 'bookings left',
                textAlign: TextAlign.start,
                fontSize: 15,
                fontWeight: FontWeight.w500,
                textColor: Colors.white.withValues(alpha: 0.72),
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: Colors.white.withValues(alpha: 0.12),
            color: remainingThisMonth == 0
                ? AppColors.error
                : AppColors.primaryGold,
          ),
        ),
        SizedBox(height: 8),
        TextWidget(
          title: '$usedThisMonth of $maxPerMonth included bookings used',
          textAlign: TextAlign.start,
          fontSize: 13,
          fontWeight: FontWeight.w400,
          textColor: Colors.white.withValues(alpha: 0.62),
        ),
        if (remainingThisMonth == 0 && extraPrice > 0) ...[
          SizedBox(height: AppSize.h2),
          TextWidget(
            title: 'Extra bookings are PKR $extraPrice each.',
            textAlign: TextAlign.start,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            textColor: AppColors.primaryGold,
          ),
        ],
      ],
    );
  }
}

class _QuotaSkeleton extends StatelessWidget {
  const _QuotaSkeleton();

  static const _base = Color(0x33FFFFFF);
  static const _highlight = Color(0x55FFFFFF);

  @override
  Widget build(BuildContext context) {
    return const Shimmer(
      baseColor: _base,
      highlightColor: _highlight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBone(width: 88, height: 12, radius: 4),
          SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ShimmerBone(width: 36, height: 32, radius: 6),
              SizedBox(width: 10),
              Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: ShimmerBone(width: 108, height: 14, radius: 4),
              ),
            ],
          ),
          SizedBox(height: 14),
          ShimmerBone(height: 6, radius: 99),
          SizedBox(height: 10),
          ShimmerBone(width: 180, height: 12, radius: 4),
        ],
      ),
    );
  }
}
