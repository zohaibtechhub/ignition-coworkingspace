import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/auth/auth_controller.dart';
import 'package:ignition_coworkingspace/core/services/booking_service.dart';
import 'package:ignition_coworkingspace/core/services/user_auth_service.dart';
import 'package:ignition_coworkingspace/core/utils/app_snackbar.dart';
import 'package:ignition_coworkingspace/widgets/dialog/confirm_dialog_widget.dart';

class StaffBookingController extends GetxController {
  final BookingService _bookingService = Get.find<BookingService>();
  final AuthController _auth = Get.find<AuthController>();

  final selectedDate = DateTime.now().obs;

  // Branch Selection
  final branches = <Map<String, dynamic>>[].obs;
  final selectedBranchId = RxnInt();
  final branchesLoading = false.obs;

  // Slots Data
  final slots = <Map<String, dynamic>>[].obs;
  final slotsLoading = false.obs;
  final slotsMessage = ''.obs;

  // Staff Bookings Management List
  final bookingsList = <Map<String, dynamic>>[].obs;
  final page = 1.obs;
  final totalPages = 1.obs;
  final bookingsLoading = true.obs;
  final statusUpdating = false.obs;
  final statusFilter = 'all'.obs;
  final homeTab = 0.obs;
  final bookingCounts = <String, dynamic>{}.obs;
  final recentBookings = <Map<String, dynamic>>[].obs;
  final List<String> _statusStack = ['all'];
  DateTime? _exitPromptAt;

  // Role Checks
  String get staffRole => _auth.user.value?['role']?.toString() ?? 'manager';
  bool get isOfficeBoy => staffRole == 'office_boy';
  bool get isSuperAdmin => staffRole == 'super_admin';
  bool get isManager => staffRole == 'manager';
  bool get isBranchScoped => isManager || isOfficeBoy;

  /// Branch saved on this staff account. Super admin stays unscoped.
  String? get assignedBranchId {
    final id = _auth.user.value?['branchId']?.toString().trim() ?? '';
    if (id.isEmpty || id == 'null') return null;
    return id;
  }

  String get branchLabel {
    final name = _auth.user.value?['branchName']?.toString().trim() ?? '';
    if (name.isNotEmpty && name != 'null') return name;
    final id = assignedBranchId;
    return id == null ? '' : 'Branch #$id';
  }

  final missingBranch = false.obs;

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static String formatYmd(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static String _hm(String? t) {
    if (t == null || t.isEmpty) return '00:00';
    final s = t.toString();
    return s.length >= 5 ? s.substring(0, 5) : s;
  }

  @override
  void onInit() {
    super.onInit();
    selectedDate.value = _dateOnly(DateTime.now());
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await _refreshAssignedBranch();
    await loadBookings(reset: true);
  }

  Future<void> _refreshAssignedBranch() async {
    if (!isBranchScoped) {
      missingBranch.value = false;
      return;
    }

    final staffId = _auth.user.value?['id']?.toString().trim() ?? '';
    if (staffId.isEmpty) {
      missingBranch.value = assignedBranchId == null;
      return;
    }

    try {
      final profile = await StaffAuthService().getProfile(staffId: staffId);
      final current = Map<String, dynamic>.from(_auth.user.value ?? {});
      current['branchId'] = profile['branchId'];
      current['branchName'] = profile['branchName'];
      if (profile['role'] != null) current['role'] = profile['role'];
      _auth.setSession(current);
    } catch (_) {
      // Keep the branch stored at login if the profile call fails.
    }

    final branchId = int.tryParse(assignedBranchId ?? '');
    selectedBranchId.value = branchId;
    missingBranch.value = branchId == null;
  }

  List<Map<String, dynamic>> _forAssignedBranch(
    List<Map<String, dynamic>> items,
  ) {
    if (!isBranchScoped) return items;
    final branchId = assignedBranchId;
    if (branchId == null) return [];
    return items.where((b) => '${b['branchId']}' == branchId).toList();
  }

  Future<void> refreshAll() async {
    await loadBookings(reset: true);
  }

  Future<void> refreshDashboard() async {
    if (statusFilter.value == 'all') {
      await loadBookings(reset: true);
      return;
    }
    try {
      final result = await _bookingService.fetchBookingsPage(
        page: 1,
        limit: 5,
        branchId: isBranchScoped ? assignedBranchId : null,
      );
      if (result.counts.isNotEmpty) bookingCounts.assignAll(result.counts);
      recentBookings.assignAll(_forAssignedBranch(result.items).take(5).toList());
    } catch (e) {
      AppSnackbar.errorFrom(e, title: 'Dashboard');
    }
  }

  // Load all coworking space branches
  Future<void> loadBranches() async {
    branchesLoading.value = true;
    try {
      final list = await _bookingService.fetchBranches();
      if (isBranchScoped) {
        final branchId = assignedBranchId;
        branches.assignAll(
          branchId == null
              ? []
              : list.where((b) => '${b['id']}' == branchId).toList(),
        );
        selectedBranchId.value = int.tryParse(branchId ?? '');
      } else {
        branches.assignAll(list);
        if (branches.isNotEmpty && selectedBranchId.value == null) {
          selectedBranchId.value = int.tryParse('${branches.first['id']}');
        }
      }
    } catch (e) {
      AppSnackbar.errorFrom(e, title: 'Branches');
    } finally {
      branchesLoading.value = false;
    }
  }

  // Change active branch selection
  void selectBranch(int? branchId) {
    if (isBranchScoped && '${branchId ?? ''}' != (assignedBranchId ?? '')) {
      return;
    }
    if (selectedBranchId.value == branchId) return;
    selectedBranchId.value = branchId;
    loadSlots();
  }

  // Pick Date for Slots Overview
  Future<void> pickDate() async {
    final ctx = Get.context;
    if (ctx == null) return;
    final first = DateTime.now().subtract(const Duration(days: 30));
    final picked = await showDatePicker(
      context: ctx,
      initialDate: _dateOnly(selectedDate.value),
      firstDate: first,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      selectedDate.value = _dateOnly(picked);
      await loadSlots();
    }
  }

  // Load Slots for Selected Branch and Date
  Future<void> loadSlots() async {
    final branchId = selectedBranchId.value;
    if (branchId == null) {
      slots.clear();
      slotsMessage.value = 'Please select a branch';
      return;
    }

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

  // Fetch All Bookings List for Staff Management
  int countFor(String key) {
    final value = bookingCounts[key];
    if (value is num) return value.toInt();
    return int.tryParse('$value') ?? 0;
  }

  void showBookings([String status = 'all']) {
    homeTab.value = 1;
    selectStatus(status);
  }

  /// Phone back: previous status tab, then the dashboard. False means exit.
  bool onSystemBack() {
    if (homeTab.value == 1) {
      if (bookingsLoading.value) return true;
      if (_statusStack.length > 1) {
        _statusStack.removeLast();
        selectStatus(_statusStack.last, remember: false);
        return true;
      }
      homeTab.value = 0;
      return true;
    }
    final now = DateTime.now();
    if (_exitPromptAt != null &&
        now.difference(_exitPromptAt!) < const Duration(seconds: 2)) {
      return false;
    }
    _exitPromptAt = now;
    AppSnackbar.info('Exit', 'Press back again to exit');
    return true;
  }

  Future<void> selectStatus(String status, {bool remember = true}) async {
    if (statusFilter.value == status || bookingsLoading.value) return;
    if (remember) _statusStack.add(status);
    bookingsLoading.value = true;
    bookingsList.clear();
    page.value = 1;
    statusFilter.value = status;
    await loadBookings(reset: true);
  }

  Future<void> loadBookings({bool reset = false}) async {
    bookingsLoading.value = true;
    if (reset) {
      page.value = 1;
      bookingsList.clear();
    }

    try {
      if (isBranchScoped && assignedBranchId == null) {
        bookingsList.clear();
        totalPages.value = 1;
        missingBranch.value = true;
        return;
      }

      final status = statusFilter.value;
      final result = await _bookingService.fetchBookingsPage(
        page: page.value,
        limit: 20,
        branchId: isBranchScoped ? assignedBranchId : null,
        status: status == 'all' ? null : status,
      );
      final visible = _forAssignedBranch(result.items);

      if (reset) {
        bookingsList.assignAll(visible);
      } else {
        bookingsList.addAll(visible);
      }

      final tp = result.pagination['totalPages'];
      totalPages.value = tp is num ? tp.toInt() : int.tryParse('$tp') ?? 1;
      if (result.counts.isNotEmpty) bookingCounts.assignAll(result.counts);
      if (reset && status == 'all') {
        recentBookings.assignAll(visible.take(5).toList());
      }
    } catch (e) {
      AppSnackbar.errorFrom(e, title: 'Staff Bookings');
    } finally {
      bookingsLoading.value = false;
    }
  }

  Future<void> loadMoreBookings() async {
    if (bookingsLoading.value) return;
    if (page.value >= totalPages.value) return;
    page.value += 1;
    await loadBookings(reset: false);
  }

  // Staff Action: Approve, Reject, or Cancel Booking Status
  Future<void> updateStatus(String bookingId, String newStatus) async {
    final reject = newStatus == 'rejected';
    final confirm = await AppConfirmDialog.show(
      title: reject ? 'Reject booking' : 'Approve booking',
      message: reject
          ? 'This request will be declined.'
          : 'This request will be approved.',
      confirmLabel: reject ? 'Reject' : 'Approve',
      destructive: reject,
    );

    if (confirm != true) return;

    statusUpdating.value = true;
    try {
      await _bookingService.updateBookingStatus(
        bookingId: bookingId,
        status: newStatus,
      );

      AppSnackbar.success(
        'Status Updated',
        'Booking #$bookingId set to $newStatus.',
      );

      await refreshAll();
      if (statusFilter.value != 'all') await refreshDashboard();
    } catch (e) {
      AppSnackbar.errorFrom(e, title: 'Update Status');
    } finally {
      statusUpdating.value = false;
    }
  }

  // Manual Staff Walk-in Booking Creation
  Future<void> createWalkInBooking({
    required String visitorName,
    required String visitorEmail,
    required String startTime,
    required String endTime,
  }) async {
    final branchId = selectedBranchId.value;
    if (branchId == null) {
      AppSnackbar.warning('Branch', 'Please select a branch first.');
      return;
    }

    final ymd = formatYmd(selectedDate.value);

    statusUpdating.value = true;
    try {
      await _bookingService.createBooking(
        branchId: branchId,
        bookingDate: ymd,
        startTime: _hm(startTime),
        endTime: _hm(endTime),
        visitorName: visitorName,
        visitorEmail: visitorEmail,
      );

      AppSnackbar.success(
        'Walk-in Reserved',
        'Booking created successfully for $visitorName.',
      );

      await refreshAll();
    } catch (e) {
      AppSnackbar.errorFrom(e, title: 'Create Walk-in');
    } finally {
      statusUpdating.value = false;
    }
  }
}
