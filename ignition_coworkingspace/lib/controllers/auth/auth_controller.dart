import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class AuthController extends GetxController {
  static const String storageKey = 'coworking_user';

  final Rxn<Map<String, dynamic>> user = Rxn<Map<String, dynamic>>();

  bool get isLoggedIn {
    final u = user.value;
    if (u == null) return false;
    return (u['email']?.toString().trim().isNotEmpty ?? false);
  }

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
  }

  void logout() {
    user.value = null;
    GetStorage().remove(storageKey);
  }
}
