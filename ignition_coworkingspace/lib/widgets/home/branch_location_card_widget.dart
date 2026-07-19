import 'package:flutter/material.dart';

import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/home/elevated_card_widget.dart';
import 'package:ignition_coworkingspace/widgets/home/round_icon_badge_widget.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class BranchLocationCardWidget extends StatelessWidget {
  const BranchLocationCardWidget({
    super.key,
    required this.branchId,
    this.branchName,
  });

  final String? branchId;
  final String? branchName;

  @override
  Widget build(BuildContext context) {
    if (branchId == null || branchId!.isEmpty) {
      return ElevatedCardWidget(
        child: Row(
          children: [
            const RoundIconBadgeWidget(
              icon: Icons.location_off_rounded,
              color: AppColors.error,
            ),
            SizedBox(width: AppSize.w3),
            const Expanded(
              child: TextWidget(
                title:
                    'No branch assigned to your account. Contact support.',
                textAlign: TextAlign.start,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                textColor: AppColors.error,
              ),
            ),
          ],
        ),
      );
    }

    final label = (branchName != null && branchName!.isNotEmpty)
        ? branchName!
        : 'Branch #$branchId';

    return ElevatedCardWidget(
      child: Row(
        children: [
          const RoundIconBadgeWidget(
            icon: Icons.apartment_rounded,
            color: AppColors.primaryBlue,
          ),
          SizedBox(width: AppSize.w3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TextWidget(
                  title: 'Your location',
                  textAlign: TextAlign.start,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  textColor: AppColors.textMuted,
                ),
                SizedBox(height: AppSize.h0_5),
                TextWidget(
                  title: label,
                  textAlign: TextAlign.start,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  textColor: AppColors.textPrimary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
