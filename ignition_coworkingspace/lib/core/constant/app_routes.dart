import 'package:get/get.dart';

import 'package:ignition_coworkingspace/controllers/home/home_binding.dart';
import 'package:ignition_coworkingspace/controllers/login/login_binding.dart';
import 'package:ignition_coworkingspace/controllers/splash/splash_binding.dart';
import 'package:ignition_coworkingspace/views/home/home_view.dart';
import 'package:ignition_coworkingspace/views/login/login_view.dart';
import 'package:ignition_coworkingspace/views/splash/splash_view.dart';

class AppRoutes {
  static const String loginView = '/login_view';
  static const String splashView = '/splash_view';
  static const String homeView = '/home_view';

  static final routes = <GetPage<dynamic>>[
    GetPage(
      name: splashView,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: loginView,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: homeView,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
  ];
}
