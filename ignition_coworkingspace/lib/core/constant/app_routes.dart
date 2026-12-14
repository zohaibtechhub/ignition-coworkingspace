import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/home/home_binding.dart';
import 'package:ignition_coworkingspace/controllers/login/forgot_password_binding.dart';
import 'package:ignition_coworkingspace/controllers/login/login_binding.dart';
import 'package:ignition_coworkingspace/controllers/splash/splash_binding.dart';
import 'package:ignition_coworkingspace/controllers/staff_accounts/staff_accounts_binding.dart';
import 'package:ignition_coworkingspace/controllers/staff_remaining/staff_remaining_binding.dart';
import 'package:ignition_coworkingspace/controllers/staff_users/staff_users_binding.dart';
import 'package:ignition_coworkingspace/views/home/home_view.dart';
import 'package:ignition_coworkingspace/views/staff_accounts/staff_account_form_view.dart';
import 'package:ignition_coworkingspace/views/staff_accounts/staff_accounts_view.dart';
import 'package:ignition_coworkingspace/views/staff_remaining/staff_remaining_view.dart';
import 'package:ignition_coworkingspace/views/login/forgot_password_view.dart';
import 'package:ignition_coworkingspace/views/login/login_view.dart';
import 'package:ignition_coworkingspace/views/login/pin_code_view.dart';
import 'package:ignition_coworkingspace/views/login/reset_password_view.dart';
import 'package:ignition_coworkingspace/views/splash/splash_view.dart';
import 'package:ignition_coworkingspace/views/staff_users/staff_user_form_view.dart';
import 'package:ignition_coworkingspace/views/staff_users/staff_users_view.dart';

import '../../views/staff_booking/staff_booking.dart';

class AppRoutes {
  static const String loginView = '/login_view';
  static const String forgotPasswordView = '/forgot_password_view';
  static const String pinCodeView = '/pin_code_view';
  static const String resetPasswordView = '/reset_password_view';
  static const String splashView = '/splash_view';
  static const String homeView = '/home_view';
  static const String usersBookings = '/users_bookings';
  static const String staffUsersView = '/staff_users_view';
  static const String staffUserFormView = '/staff_user_form_view';
  static const String staffAccountsView = '/staff_accounts_view';
  static const String staffAccountFormView = '/staff_account_form_view';
  static const String staffRemainingView = '/staff_remaining_view';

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
    GetPage(
      name: staffUsersView,
      page: () => const StaffUsersView(),
      binding: StaffUsersBinding(),
    ),
    GetPage(
      name: staffUserFormView,
      page: () => const StaffUserFormView(),
      binding: StaffUsersBinding(),
    ),
    GetPage(
      name: staffAccountsView,
      page: () => const StaffAccountsView(),
      binding: StaffAccountsBinding(),
    ),
    GetPage(
      name: staffAccountFormView,
      page: () => const StaffAccountFormView(),
      binding: StaffAccountsBinding(),
    ),
    GetPage(
      name: staffRemainingView,
      page: () => const StaffRemainingView(),
      binding: StaffRemainingBinding(),
    ),
  ];
}
