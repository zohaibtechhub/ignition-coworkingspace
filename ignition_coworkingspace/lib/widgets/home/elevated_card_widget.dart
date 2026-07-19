import 'package:flutter/material.dart';

import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';

class ElevatedCardWidget extends StatelessWidget {
  const ElevatedCardWidget({
    super.key,
    required this.child,
    this.padding,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bgCard,
      elevation: 3,
      shadowColor: const Color(0x240F172A),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Padding(
        padding: padding ?? EdgeInsets.all(AppSize.w4),
        child: child,
      ),
    );
  }
}
