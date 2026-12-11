import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:ignition_coworkingspace/core/constant/app_routes.dart';
import 'package:ignition_coworkingspace/core/utils/app_snackbar.dart';
import 'package:ignition_coworkingspace/core/utils/pref_utils.dart';

class AuthController extends GetxController {
  static const String storageKey = 'coworking_user';

  final Rxn<Map<String, dynamic>> user = Rxn<Map<String, dynamic>>();

  bool _loggingOut = false;

  bool get isLoggedIn {
    final u = user.value;
    if (u == null) return false;
    return (u['email']?.toString().trim().isNotEmpty ?? false);
  }

  String? get sessionToken => user.value?['token']?.toString().trim();

  @override
  void onInit() {
    super.onInit();
    final raw = GetStorage().read(storageKey);
    if (raw is Map) {
      user.value = Map<String, dynamic>.from(
        raw.map((k, v) => MapEntry(k.toString(), v)),
      );
    }
  }

  void setSession(Map<String, dynamic> data) {
    user.value = data;
    GetStorage().write(storageKey, data);

    final token = data['token']?.toString() ?? '';
    final role = data['role']?.toString() ?? '';
    final id = data['id']?.toString() ?? '';
    PrefUtil.setString(PrefUtil.token, token);
    PrefUtil.setString(PrefUtil.role, role);
    PrefUtil.setString(PrefUtil.userId, id);
  }

  void logout() {
    user.value = null;
    GetStorage().remove(storageKey);
    PrefUtil.remove(PrefUtil.userId);
    PrefUtil.remove(PrefUtil.role);
    PrefUtil.remove(PrefUtil.token);
  }

  /// Clears session and sends the user to login (e.g. expired / invalid token).
  void forceLogout({String? reason}) {
    if (_loggingOut) return;
    _loggingOut = true;
    try {
      logout();
      if (Get.currentRoute != AppRoutes.loginView) {
        Get.offAllNamed(AppRoutes.loginView);
      }
      final message = reason?.trim();
      if (message != null && message.isNotEmpty) {
        AppSnackbar.warning('Session', message);
      }
    } finally {
      _loggingOut = false;
    }
  }
}
