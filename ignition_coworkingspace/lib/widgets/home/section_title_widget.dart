import 'package:flutter/material.dart';

import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class SectionTitleWidget extends StatelessWidget {
  const SectionTitleWidget({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            color: AppColors.brandGold,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SizedBox(width: AppSize.w2),
        Expanded(
          child: TextWidget(
            title: title,
            textAlign: TextAlign.start,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            textColor: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
