import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:ignition_coworkingspace/controllers/auth/auth_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/constant/app_routes.dart';
import 'package:ignition_coworkingspace/core/services/api_services.dart';

import 'core/utils/pref_utils.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  await GetStorage.init();
  await PrefUtil.init();
  final auth = Get.put(AuthController(), permanent: true);
  ApiClient.onUnauthorized = (message) {
    final blocked = (message ?? '').toLowerCase().contains('blocked');
    auth.forceLogout(
      reason: blocked
          ? 'Your account has been blocked.'
          : 'Your session has expired. Please sign in again.',
    );
  };
  runApp(const MyApp());
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  print("Handling a background message: ${message.messageId}");
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Ignition Coworking Space',
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splashView,
      getPages: AppRoutes.routes,
      debugShowCheckedModeBanner: false,
    );
  }
}
