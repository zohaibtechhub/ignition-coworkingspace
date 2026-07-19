import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ignition_coworkingspace/controllers/auth/auth_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';
import 'package:ignition_coworkingspace/core/services/booking_service.dart';
import 'package:ignition_coworkingspace/core/utils/app_snackbar.dart';
import 'package:ignition_coworkingspace/widgets/text/text_widget.dart';

class HomeController extends GetxController {
  final BookingService _bookingService = Get.find<BookingService>();
  final AuthController _auth = Get.find<AuthController>();

  final selectedDate = DateTime.now().obs;

  final slots = <Map<String, dynamic>>[].obs;
  final slotsLoading = false.obs;
  final slotsMessage = ''.obs;

  final historyItems = <Map<String, dynamic>>[].obs;
  final historyPage = 1.obs;
  final historyTotalPages = 1.obs;
  final historyLoading = false.obs;

  final bookingSubmitting = false.obs;

  final quotaMax = 0.obs;
  final quotaUsed = 0.obs;
  final quotaRemaining = 0.obs;
  final quotaMonthLabel = ''.obs;
  final quotaLoading = false.obs;

  String? get userBranchId => _auth.user.value?['branchId']?.toString().trim();
  String? get userBranchName => _auth.user.value?['branchName']?.toString().trim();

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static String formatYmd(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static DateTime? slotStartAt(String ymd, String hmRaw) {
    final hm = _hm(hmRaw);
    final dp = ymd.split('-');
    final tp = hm.split(':');
    if (dp.length != 3 || tp.length < 2) return null;
    try {
      return DateTime(
        int.parse(dp[0]),
        int.parse(dp[1]),
        int.parse(dp[2]),
        int.parse(tp[0]),
        int.parse(tp[1]),
      );
    } catch (_) {
      return null;
    }
  }

  static String _hm(String? t) {
    if (t == null || t.isEmpty) return '00:00';
    final s = t.toString();
    return s.length >= 5 ? s.substring(0, 5) : s;
  }

  static bool isSlotStartPast(String ymd, String startTime) {
    final at = slotStartAt(ymd, startTime);
    if (at == null) return false;
    return at.isBefore(DateTime.now());
  }

  List<Map<String, dynamic>> get visibleSlots {
    final ymd = formatYmd(selectedDate.value);
    return slots
        .where((s) => !isSlotStartPast(ymd, '${s['startTime'] ?? ''}'))
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    selectedDate.value = _dateOnly(DateTime.now());
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    if (userBranchId == null || userBranchId!.isEmpty) {
      AppSnackbar.warning(
        'Branch',
        'Your account has no branch assigned. Contact support.',
      );
      return;
    }
    await Future.wait([loadQuota(), loadSlots(), loadHistory(reset: true)]);
  }

  Future<void> refreshAll() async {
    await Future.wait([loadQuota(), loadSlots(), loadHistory(reset: true)]);
  }

  Future<void> loadQuota() async {
    if (userBranchId == null || userBranchId!.isEmpty) return;
    quotaLoading.value = true;
    try {
      final month = formatYmd(selectedDate.value).substring(0, 7);
      final data = await _bookingService.fetchBookingQuota(month: month);
      quotaMax.value = _intFrom(data['maxPerMonth']);
      quotaUsed.value = _intFrom(data['usedThisMonth']);
      quotaRemaining.value = _intFrom(data['remainingThisMonth']);
      quotaMonthLabel.value = '${data['monthLabel'] ?? month}';
    } catch (e) {
      AppSnackbar.errorFrom(e, title: 'Booking limit');
    } finally {
      quotaLoading.value = false;
    }
  }

  static int _intFrom(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse('$v') ?? 0;
  }

  static bool _isSlotConflictError(Object e) {
    final msg = e.toString().toLowerCase();
    return msg.contains('slot already reserved') ||
        msg.contains('duplicate entry');
  }

  Future<void> loadSlots() async {
    final idStr = userBranchId;
    if (idStr == null || idStr.isEmpty) {
      slots.clear();
      slotsMessage.value = '';
      return;
    }
    final branchId = int.tryParse(idStr);
    if (branchId == null) return;

    slotsLoading.value = true;
    try {
      final result = await _bookingService.fetchSlots(
        branchId: branchId,
        bookingDate: formatYmd(selectedDate.value),
      );
      slots.assignAll(result.items);
      slotsMessage.value = result.isWorkingDay
          ? ''
          : (result.message.isNotEmpty
                ? result.message
                : 'Selected date is not a working day.');
    } catch (e) {
      slots.clear();
      slotsMessage.value = '';
      AppSnackbar.errorFrom(e, title: 'Slots');
    } finally {
      slotsLoading.value = false;
    }
  }

  Future<void> loadHistory({bool reset = false}) async {
    if (reset) {
      historyPage.value = 1;
      historyItems.clear();
    }

    final email = _auth.user.value?['email']?.toString().trim();
    if (email == null || email.isEmpty) return;

    historyLoading.value = true;
    try {
      final result = await _bookingService.fetchBookingsPage(
        page: historyPage.value,
        limit: 15,
        visitorEmail: email,
      );
      if (reset) {
        historyItems.assignAll(result.items);
      } else {
        historyItems.addAll(result.items);
      }
      final tp = result.pagination['totalPages'];
      historyTotalPages.value =
          tp is num ? tp.toInt() : int.tryParse('$tp') ?? 1;
    } catch (e) {
      AppSnackbar.errorFrom(e, title: 'History');
    } finally {
      historyLoading.value = false;
    }
  }

  Future<void> loadMoreHistory() async {
    if (historyLoading.value) return;
    if (historyPage.value >= historyTotalPages.value) return;
    historyPage.value += 1;
    await loadHistory(reset: false);
  }

  Future<void> pickDate() async {
    final ctx = Get.context;
    if (ctx == null) return;
    final first = _dateOnly(DateTime.now());
    final initial = selectedDate.value.isBefore(first) ? first : selectedDate.value;
    final picked = await showDatePicker(
      context: ctx,
      initialDate: _dateOnly(initial),
      firstDate: first,
      lastDate: first.add(const Duration(days: 365)),
    );
    if (picked != null) {
      selectedDate.value = _dateOnly(picked);
      await Future.wait([loadQuota(), loadSlots()]);
    }
  }

  Future<void> confirmAndBook(Map<String, dynamic> slot) async {
    final status = '${slot['status'] ?? ''}';
    if (status != 'available') return;

    final idStr = userBranchId;
    final branchId = int.tryParse(idStr ?? '');
    if (branchId == null) {
      AppSnackbar.warning('Branch', 'No branch on your account.');
      return;
    }

    if (quotaRemaining.value <= 0) {
      AppSnackbar.warning(
        'Monthly limit',
        'You have no bookings left for this month.',
      );
      return;
    }

    final name = _auth.user.value?['name']?.toString().trim() ?? '';
    final email = _auth.user.value?['email']?.toString().trim() ?? '';
    if (name.isEmpty || email.isEmpty) {
      AppSnackbar.warning(
        'Profile',
        'Missing name or email in your account.',
      );
      return;
    }

    final ymd = formatYmd(selectedDate.value);
    final start = _hm('${slot['startTime'] ?? ''}');
    final end = _hm('${slot['endTime'] ?? ''}');
    final label = '${slot['label'] ?? '$start–$end'}';

    final ctx = Get.context;
    if (ctx == null) return;
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (c) => AlertDialog(
        title: const TextWidget(
          title: 'Request booking',
          textAlign: TextAlign.start,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          textColor: AppColors.textPrimary,
        ),
        content: TextWidget(
          title: 'Book $label on $ymd?',
          textAlign: TextAlign.start,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          textColor: AppColors.textSecondary,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const TextWidget(
              title: 'Cancel',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              textColor: AppColors.textSecondary,
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const TextWidget(
              title: 'Request',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              textColor: Colors.white,
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;

    bookingSubmitting.value = true;
    try {
      await _bookingService.createBooking(
        branchId: branchId,
        bookingDate: ymd,
        startTime: start,
        endTime: end,
        visitorName: name,
        visitorEmail: email,
      );
      AppSnackbar.success(
        'Booking requested',
        'Your request is pending approval.',
      );
      await Future.wait([loadQuota(), loadSlots(), loadHistory(reset: true)]);
    } catch (e) {
      if (_isSlotConflictError(e)) {
        AppSnackbar.warning(
          'Slot already booked',
          'This slot was just taken. We refreshed the list for you.',
        );
        await loadSlots();
      } else {
        AppSnackbar.errorFrom(e, title: 'Booking');
      }
    } finally {
      bookingSubmitting.value = false;
    }
  }
}
