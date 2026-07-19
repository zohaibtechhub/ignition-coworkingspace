import 'package:flutter/material.dart';

import 'package:ignition_coworkingspace/core/constant/app_size.dart';

class RoundIconBadgeWidget extends StatelessWidget {
  const RoundIconBadgeWidget({
    super.key,
    required this.icon,
    required this.color,
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSize.w2 + 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}
