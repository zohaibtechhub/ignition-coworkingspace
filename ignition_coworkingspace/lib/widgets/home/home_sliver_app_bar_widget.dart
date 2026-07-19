import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/auth/auth_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_routes.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class HomeSliverAppBarWidget extends StatelessWidget {
  const HomeSliverAppBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return SliverAppBar(
      expandedHeight: AppSize.getHeight(14),
      pinned: true,
      stretch: true,
      backgroundColor: AppColors.primaryBlue,
      foregroundColor: Colors.white,
      actions: [
        IconButton(
          tooltip: 'Log out',
          onPressed: () {
            auth.logout();
            Get.offAllNamed(AppRoutes.loginView);
          },
          icon: const Icon(Icons.logout_rounded),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.fadeTitle],
        title: const TextWidget(
          title: 'Ignition Coworking Space',
          textAlign: TextAlign.start,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          textColor: Colors.white,
        ),
        background: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primaryBlue,
                AppColors.primaryBlue.withValues(alpha: 0.85),
                AppColors.brandGold.withValues(alpha: 0.55),
              ],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSize.w5,
                AppSize.h6,
                AppSize.w5,
                AppSize.h8,
              ),
              child: Container(),
            ),
          ),
        ),
      ),
    );
  }
}
