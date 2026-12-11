import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/auth/auth_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_images.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class HomeHeaderWidget extends StatelessWidget {
  const HomeHeaderWidget({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _displayName(Map<String, dynamic>? user) {
    final name = user?['name']?.toString().trim() ?? '';
    if (name.isNotEmpty) return name;
    final email = user?['email']?.toString().trim() ?? '';
    if (email.contains('@')) return email.split('@').first;
    return 'there';
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Obx(() {
      final user = auth.user.value;
      final branch = user?['branchName']?.toString().trim() ?? '';

      return Padding(
        padding: EdgeInsets.fromLTRB(
          AppSize.w4,
          MediaQuery.paddingOf(context).top + 8,
          AppSize.w4,
          4,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Menu',
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                  visualDensity: VisualDensity.compact,
                  color: AppColors.ink,
                  icon: const Icon(Icons.menu_rounded),
                ),
                const Spacer(),
                Image.asset(
                  AppImages.logo,
                  height: 36,
                  fit: BoxFit.contain,
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextWidget(
              title: _greeting(),
              textAlign: TextAlign.start,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              textColor: AppColors.textSecondary,
            ),
            const SizedBox(height: 2),
            TextWidget(
              title: _displayName(user),
              textAlign: TextAlign.start,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              textColor: AppColors.ink,
              height: 1.15,
            ),
            if (branch.isNotEmpty) ...[
              const SizedBox(height: 4),
              TextWidget(
                title: branch,
                textAlign: TextAlign.start,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                textColor: AppColors.textSecondary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      );
    });
  }
}
