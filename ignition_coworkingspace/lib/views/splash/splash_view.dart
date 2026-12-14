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
    return Obx(() {
      if (controller.updateRequired.value) {
        return const _ForceUpdateScreen();
      }
      return _splash();
    });
  }

  Widget _splash() {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(
        children: [
          const Spacer(),
          AnimatedBuilder(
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
                width: AppSize.getWidth(70),
              ),
            ),
          ),
          const Spacer(),
          Obx(
            () => Text(
              controller.versionLabel.value.isEmpty
                  ? ''
                  : 'Version ${controller.versionLabel.value}\nFirebase min build ${controller.minBuildLabel.value}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
          SizedBox(height: AppSize.h4),
        ],
      ),
    );
  }
}

class _ForceUpdateScreen extends GetView<SplashController> {
  const _ForceUpdateScreen();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSize.w8),
            child: Column(
              children: [
                const Spacer(),
                Image.asset(
                  AppImages.logo,
                  fit: BoxFit.contain,
                  width: AppSize.getWidth(56),
                ),
                SizedBox(height: AppSize.h4),
                Text(
                  'Update required',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppSize.h2),
                Text(
                  'A new version of Ignition is available. Update to keep booking.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: AppSize.h2),
                Obx(
                  () => Text(
                    'This install ${controller.versionLabel.value}\nFirebase requires build ${controller.minBuildLabel.value}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: controller.openStore,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandGold,
                      foregroundColor: AppColors.ink,
                      padding: EdgeInsets.symmetric(vertical: AppSize.h2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    child: const Text(
                      'Update',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                SizedBox(height: AppSize.h3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
