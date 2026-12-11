import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/home/home_binding.dart';
import 'package:ignition_coworkingspace/controllers/login/forgot_password_binding.dart';
import 'package:ignition_coworkingspace/controllers/login/login_binding.dart';
import 'package:ignition_coworkingspace/controllers/splash/splash_binding.dart';
import 'package:ignition_coworkingspace/views/home/home_view.dart';
import 'package:ignition_coworkingspace/views/login/forgot_password_view.dart';
import 'package:ignition_coworkingspace/views/login/login_view.dart';
import 'package:ignition_coworkingspace/views/login/pin_code_view.dart';
import 'package:ignition_coworkingspace/views/login/reset_password_view.dart';
import 'package:ignition_coworkingspace/views/splash/splash_view.dart';

import '../../views/staff_booking/staff_booking.dart';

class AppRoutes {
  static const String loginView = '/login_view';
  static const String forgotPasswordView = '/forgot_password_view';
  static const String pinCodeView = '/pin_code_view';
  static const String resetPasswordView = '/reset_password_view';
  static const String splashView = '/splash_view';
  static const String homeView = '/home_view';
  static const String usersBookings = '/users_bookings';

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
      name: forgotPasswordView,
      page: () => const ForgotPasswordView(),
      binding: ForgotPasswordBinding(),
    ),
    GetPage(
      name: pinCodeView,
      page: () => const PinCodeView(),
      binding: ForgotPasswordBinding(),
    ),
    GetPage(
      name: resetPasswordView,
      page: () => const ResetPasswordView(),
      binding: ForgotPasswordBinding(),
    ),
    GetPage(
      name: homeView,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: usersBookings,
      page: () => const StaffBooking(),
      binding: HomeBinding(),
    ),
  ];
}
