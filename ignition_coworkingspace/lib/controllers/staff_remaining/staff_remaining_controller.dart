import 'package:get/get.dart';
import 'package:ignition_coworkingspace/core/services/staff_users_service.dart';
import 'package:ignition_coworkingspace/core/utils/app_snackbar.dart';

class StaffRemainingController extends GetxController {
  StaffRemainingController({StaffUsersService? usersService})
    : _usersService = usersService ?? Get.find<StaffUsersService>();

  final StaffUsersService _usersService;

  final items = <Map<String, dynamic>>[].obs;
  final page = 1.obs;
  final totalPages = 1.obs;
  final loading = false.obs;
  final monthLabel = ''.obs;
  final maxPerMonth = 0.obs;

  @override
  void onInit() {
    super.onInit();
    load(reset: true);
  }

  Future<void> load({bool reset = false}) async {
    if (reset) {
      page.value = 1;
      items.clear();
    }
    loading.value = true;
    try {
      final result = await _usersService.fetchBookingRemaining(
        page: page.value,
        limit: 20,
      );
      if (reset) {
        items.assignAll(result.items);
      } else {
        items.addAll(result.items);
      }
      monthLabel.value = result.monthLabel;
      maxPerMonth.value = result.maxPerMonth;
      final tp = result.pagination['totalPages'];
      totalPages.value = tp is num ? tp.toInt() : int.tryParse('$tp') ?? 1;
    } catch (e) {
      AppSnackbar.errorFrom(e, title: 'Booking remaining');
    } finally {
      loading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (loading.value) return;
    if (page.value >= totalPages.value) return;
    page.value += 1;
    await load(reset: false);
  }
}
