import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/splash/splash_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_images.dart';
import 'package:ignition_coworkingspace/core/constant/app_size.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgCard,
      body: Center(
        child: AnimatedBuilder(
          animation: controller.animController,
          builder: (context, child) {
            return FadeTransition(
              opacity: controller.opacity,
              child: ScaleTransition(scale: controller.scale, child: child),
            );
          },
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSize.w8),
            child: Image.asset(
              AppImages.logo,
              fit: BoxFit.contain,
              width: AppSize.getWidth(72),
            ),
          ),
        ),
      ),
    );
  }
}
