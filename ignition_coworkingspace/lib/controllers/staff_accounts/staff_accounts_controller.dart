import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/auth/auth_controller.dart';
import 'package:ignition_coworkingspace/core/constant/app_routes.dart';
import 'package:ignition_coworkingspace/core/services/booking_service.dart';
import 'package:ignition_coworkingspace/core/services/staff_accounts_service.dart';
import 'package:ignition_coworkingspace/core/utils/app_snackbar.dart';
import 'package:ignition_coworkingspace/widgets/dialog/confirm_dialog_widget.dart';
import 'package:ignition_coworkingspace/widgets/staff_users/change_user_password_dialog_widget.dart';

class StaffAccountsController extends GetxController {
  StaffAccountsController({
    StaffAccountsService? accountsService,
    BookingService? bookingService,
  }) : _accountsService = accountsService ?? Get.find<StaffAccountsService>(),
       _bookingService = bookingService ?? Get.find<BookingService>();

  final StaffAccountsService _accountsService;
  final BookingService _bookingService;

  final items = <Map<String, dynamic>>[].obs;
  final branches = <Map<String, dynamic>>[].obs;
  final page = 1.obs;
  final totalPages = 1.obs;
  final loading = false.obs;
  final saving = false.obs;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final selectedRole = 'manager'.obs;
  final selectedBranchId = RxnString();
  final obscurePassword = true.obs;
  final obscureConfirm = true.obs;

  Map<String, dynamic>? editingStaff;

  bool get isEditing => editingStaff != null;

  String roleLabel(String? role) {
    switch (role) {
      case 'super_admin':
        return 'Super Admin';
      case 'office_boy':
        return 'Office Boy';
      case 'manager':
        return 'Manager';
      default:
        return role == null || role.isEmpty ? 'Staff' : role;
    }
  }

  String branchLabel(Map<String, dynamic> staff) {
    final saved = '${staff['branchName'] ?? ''}'.trim();
    if (saved.isNotEmpty && saved != 'null') return saved;
    final id = staff['branchId']?.toString().trim() ?? '';
    if (id.isEmpty || id == 'null') {
      return staff['role'] == 'super_admin' ? 'All branches' : '—';
    }
    for (final b in branches) {
      if ('${b['id']}' == id) {
        final name = '${b['name'] ?? ''}'.trim();
        if (name.isNotEmpty) return name;
      }
    }
    return '—';
  }

  bool isCurrentAccount(Map<String, dynamic> staff) {
    final mine = Get.find<AuthController>().user.value?['id']?.toString();
    return mine != null && mine.isNotEmpty && mine == '${staff['id']}';
  }

  @override
  void onInit() {
    super.onInit();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future.wait([loadBranches(), loadStaff(reset: true)]);
  }

  Future<void> loadBranches() async {
    try {
      final list = await _bookingService.fetchBranches(page: 1, limit: 100);
      branches.assignAll(list);
    } catch (e) {
      AppSnackbar.errorFrom(e, title: 'Branches');
    }
  }

  Future<void> loadStaff({bool reset = false}) async {
    if (reset) {
      page.value = 1;
      items.clear();
    }
    loading.value = true;
    try {
      final result = await _accountsService.fetchStaff(
        page: page.value,
        limit: 20,
      );
      if (reset) {
        items.assignAll(result.items);
      } else {
        items.addAll(result.items);
      }
      final tp = result.pagination['totalPages'];
      totalPages.value = tp is num ? tp.toInt() : int.tryParse('$tp') ?? 1;
    } catch (e) {
      AppSnackbar.errorFrom(e, title: 'Staff');
    } finally {
      loading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (loading.value) return;
    if (page.value >= totalPages.value) return;
    page.value += 1;
    await loadStaff(reset: false);
  }

  void _resetForm() {
    nameController.clear();
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    obscurePassword.value = true;
    obscureConfirm.value = true;
  }

  void openCreate() {
    editingStaff = null;
    _resetForm();
    selectedRole.value = 'manager';
    selectedBranchId.value = branches.isEmpty ? null : '${branches.first['id']}';
    Get.toNamed(AppRoutes.staffAccountFormView);
  }

  void openEdit(Map<String, dynamic> staff) {
    editingStaff = Map<String, dynamic>.from(staff);
    _resetForm();
    nameController.text = '${staff['name'] ?? ''}';
    emailController.text = '${staff['email'] ?? ''}';
    selectedRole.value = '${staff['role'] ?? 'manager'}';
    final branchId = staff['branchId']?.toString().trim() ?? '';
    selectedBranchId.value = branchId.isEmpty || branchId == 'null'
        ? ''
        : branchId;
    Get.toNamed(AppRoutes.staffAccountFormView);
  }

  void onRoleChanged(String? role) {
    if (role == null || role.isEmpty) return;
    selectedRole.value = role;
    final branch = selectedBranchId.value?.trim() ?? '';
    if (role != 'super_admin' && branch.isEmpty && branches.isNotEmpty) {
      selectedBranchId.value = '${branches.first['id']}';
    }
  }

  Future<void> saveStaff() async {
    if (saving.value) return;
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final role = selectedRole.value;
    final isEdit = isEditing;
    final branchId = selectedBranchId.value?.trim() ?? '';

    if (name.isEmpty || email.isEmpty || !email.contains('@')) {
      AppSnackbar.warning('Staff', 'Enter a name and valid email.');
      return;
    }
    if (!isEdit && password.length < 6) {
      AppSnackbar.warning('Password', 'Use at least 6 characters.');
      return;
    }
    if (role != 'super_admin' && branchId.isEmpty) {
      AppSnackbar.warning('Branch', 'Choose a branch for this role.');
      return;
    }

    saving.value = true;
    try {
      if (isEdit) {
        final id = '${editingStaff!['id']}';
        final updated = await _accountsService.updateStaff(
          id: id,
          name: name,
          email: email,
          role: role,
          branchId: branchId,
        );
        final index = items.indexWhere((s) => '${s['id']}' == id);
        if (index >= 0) items[index] = updated;
        AppSnackbar.success('Staff updated');
      } else {
        final created = await _accountsService.createStaff(
          name: name,
          email: email,
          password: password,
          role: role,
          branchId: branchId,
        );
        items.insert(0, created);
        AppSnackbar.success('Staff added');
      }
      Get.back();
    } catch (e) {
      AppSnackbar.errorFrom(e, title: isEdit ? 'Update failed' : 'Add failed');
    } finally {
      saving.value = false;
    }
  }

  Future<void> changePassword(Map<String, dynamic> staff) async {
    passwordController.clear();
    confirmPasswordController.clear();
    obscurePassword.value = true;
    obscureConfirm.value = true;

    final ok = await ChangeUserPasswordDialogWidget.show(
      userName: '${staff['name'] ?? ''}',
      passwordController: passwordController,
      confirmPasswordController: confirmPasswordController,
      obscurePassword: obscurePassword,
      obscureConfirm: obscureConfirm,
    );
    if (!ok) return;

    final password = passwordController.text;
    if (password.length < 6) {
      AppSnackbar.warning('Password', 'Use at least 6 characters.');
      return;
    }
    if (password != confirmPasswordController.text) {
      AppSnackbar.warning('Password', 'Those passwords do not match.');
      return;
    }

    saving.value = true;
    try {
      await _accountsService.changePassword(
        id: '${staff['id']}',
        password: password,
      );
      AppSnackbar.success('Password updated');
    } catch (e) {
      AppSnackbar.errorFrom(e, title: 'Password');
    } finally {
      saving.value = false;
      passwordController.clear();
      confirmPasswordController.clear();
    }
  }

  Future<void> toggleStatus(Map<String, dynamic> staff) async {
    if (isCurrentAccount(staff)) {
      AppSnackbar.warning('Staff', 'You cannot disable the account you are using.');
      return;
    }
    final disabled = staff['disabled'] == true;
    if (!disabled) {
      final confirmed = await AppConfirmDialog.show(
        title: 'Disable staff?',
        message: 'They will lose access until re-enabled.',
        confirmLabel: 'Disable',
        destructive: true,
      );
      if (!confirmed) return;
    }

    try {
      final updated = await _accountsService.toggleStatus('${staff['id']}');
      final index = items.indexWhere((s) => '${s['id']}' == '${staff['id']}');
      if (index >= 0) items[index] = updated;
      AppSnackbar.success(disabled ? 'Staff enabled' : 'Staff disabled');
    } catch (e) {
      AppSnackbar.errorFrom(e, title: 'Staff status');
    }
  }

  Future<void> deleteStaff(Map<String, dynamic> staff) async {
    if (isCurrentAccount(staff)) {
      AppSnackbar.warning('Staff', 'You cannot remove the account you are using.');
      return;
    }
    final confirmed = await AppConfirmDialog.show(
      title: 'Remove staff?',
      message: 'They will lose access to this branch dashboard.',
      confirmLabel: 'Remove',
      destructive: true,
    );
    if (!confirmed) return;

    try {
      final id = '${staff['id']}';
      await _accountsService.deleteStaff(id);
      items.removeWhere((s) => '${s['id']}' == id);
      AppSnackbar.success('Staff removed');
    } catch (e) {
      AppSnackbar.errorFrom(e, title: 'Delete failed');
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
