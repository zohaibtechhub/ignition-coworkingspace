import 'package:flutter/material.dart';

import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/core/utils/time_format_utils.dart';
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
    final pretty = TimeFormatUtils.prettyDate(dateLabel);
    return Material(
      color: AppColors.bgCard,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.line),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSize.w4,
              vertical: AppSize.h2,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  color: AppColors.ink,
                  size: 20,
                ),
                SizedBox(width: AppSize.w3),
                Expanded(
                  child: TextWidget(
                    title: pretty.isEmpty ? dateLabel : pretty,
                    textAlign: TextAlign.start,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    textColor: AppColors.ink,
                  ),
                ),
                const TextWidget(
                  title: 'Change',
                  textAlign: TextAlign.end,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  textColor: AppColors.primaryGold,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
