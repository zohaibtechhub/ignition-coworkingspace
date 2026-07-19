import 'package:flutter/material.dart';

import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class SlotChipWidget extends StatelessWidget {
  const SlotChipWidget({
    super.key,
    required this.slot,
    required this.enabled,
    required this.onAvailableTap,
  });

  final Map<String, dynamic> slot;
  final bool enabled;
  final VoidCallback onAvailableTap;

  @override
  Widget build(BuildContext context) {
    final status = '${slot['status'] ?? ''}';
    final label = '${slot['label'] ?? slot['startTime'] ?? '—'}';

    final bg = switch (status) {
      'available' => AppColors.bgCard,
      'pending' => AppColors.warning.withValues(alpha: 0.15),
      'booked' => AppColors.bgMuted,
      _ => AppColors.bgMuted,
    };
    final fg = switch (status) {
      'available' => AppColors.primaryBlue,
      'pending' => AppColors.warning,
      'booked' => AppColors.textMuted,
      _ => AppColors.textMuted,
    };
    final borderColor = switch (status) {
      'available' => AppColors.primaryBlue.withValues(alpha: 0.35),
      'pending' => AppColors.warning.withValues(alpha: 0.4),
      _ => const Color(0xFFE2E8F0),
    };

    return Material(
      color: bg,
      elevation: status == 'available' ? 2 : 0,
      shadowColor: const Color(0x180F172A),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: status == 'available' && enabled ? onAvailableTap : null,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(
            horizontal: AppSize.w2,
            vertical: AppSize.h2,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: borderColor),
          ),
          child: TextWidget(
            title: label,
            textAlign: TextAlign.center,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            textColor: fg,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
