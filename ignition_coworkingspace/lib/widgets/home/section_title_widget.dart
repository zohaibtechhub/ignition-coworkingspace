import 'package:flutter/material.dart';

import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class SectionTitleWidget extends StatelessWidget {
  const SectionTitleWidget({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextWidget(
          title: title,
          textAlign: TextAlign.start,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          textColor: AppColors.ink,
        ),
        if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
          SizedBox(height: AppSize.h0_5),
          TextWidget(
            title: subtitle!,
            textAlign: TextAlign.start,
            fontSize: 13,
            fontWeight: FontWeight.w400,
            textColor: AppColors.textSecondary,
          ),
        ],
      ],
    );
  }
}
