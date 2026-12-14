import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ignition_coworkingspace/core/constant/app_routes.dart';
import 'package:ignition_coworkingspace/core/services/booking_service.dart';
import 'package:ignition_coworkingspace/core/services/staff_users_service.dart';
import 'package:ignition_coworkingspace/core/utils/app_snackbar.dart';
import 'package:ignition_coworkingspace/widgets/dialog/confirm_dialog_widget.dart';
import 'package:ignition_coworkingspace/widgets/staff_users/change_user_password_dialog_widget.dart';

class StaffUsersController extends GetxController {
  StaffUsersController({
    StaffUsersService? usersService,
    BookingService? bookingService,
  }) : _usersService = usersService ?? Get.find<StaffUsersService>(),
       _bookingService = bookingService ?? Get.find<BookingService>();

  final StaffUsersService _usersService;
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
  final selectedBranchId = RxnString();
  final obscurePassword = true.obs;
  final obscureConfirm = true.obs;

  Map<String, dynamic>? editingUser;

  bool get isEditing => editingUser != null;

  String branchLabel(String? branchId) {
    if (branchId == null || branchId.isEmpty) return '—';
    for (final b in branches) {
      if ('${b['id']}' == branchId) {
        final name = '${b['name'] ?? ''}'.trim();
        if (name.isNotEmpty) return name;
      }
    }
    return '—';
  }

  @override
  void onInit() {
    super.onInit();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future.wait([loadBranches(), loadUsers(reset: true)]);
  }

  Future<void> loadBranches() async {
    try {
      final list = await _bookingService.fetchBranches(page: 1, limit: 100);
      branches.assignAll(list);
    } catch (e) {
      AppSnackbar.errorFrom(e, title: 'Branches');
    }
  }

  Future<void> loadUsers({bool reset = false}) async {
    if (reset) {
      page.value = 1;
      items.clear();
    }
    loading.value = true;
    try {
      final result = await _usersService.fetchUsers(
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
      AppSnackbar.errorFrom(e, title: 'Users');
    } finally {
      loading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (loading.value) return;
    if (page.value >= totalPages.value) return;
    page.value += 1;
    await loadUsers(reset: false);
  }

  void openCreate() {
    editingUser = null;
    nameController.clear();
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    selectedBranchId.value = branches.isEmpty
        ? null
        : '${branches.first['id']}';
    Get.toNamed(AppRoutes.staffUserFormView);
  }

  void openEdit(Map<String, dynamic> user) {
    editingUser = Map<String, dynamic>.from(user);
    nameController.text = '${user['name'] ?? ''}';
    emailController.text = '${user['email'] ?? ''}';
    passwordController.clear();
    confirmPasswordController.clear();
    selectedBranchId.value = user['branchId']?.toString();
    Get.toNamed(AppRoutes.staffUserFormView);
  }

  Future<void> saveUser() async {
    if (saving.value) return;
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final isEdit = isEditing;

    if (name.isEmpty || email.isEmpty || !email.contains('@')) {
      AppSnackbar.warning('User', 'Enter a name and valid email.');
      return;
    }
    if (!isEdit && password.length < 6) {
      AppSnackbar.warning('Password', 'Use at least 6 characters.');
      return;
    }

    saving.value = true;
    try {
      if (isEdit) {
        final id = '${editingUser!['id']}';
        final updated = await _usersService.updateUser(
          id: id,
          name: name,
          email: email,
          branchId: selectedBranchId.value,
        );
        final index = items.indexWhere((u) => '${u['id']}' == id);
        if (index >= 0) items[index] = updated;
        AppSnackbar.success('User updated');
      } else {
        final created = await _usersService.createUser(
          name: name,
          email: email,
          password: password,
          branchId: selectedBranchId.value,
        );
        items.insert(0, created);
        AppSnackbar.success('User added');
      }
      Get.back();
    } catch (e) {
      AppSnackbar.errorFrom(e, title: isEdit ? 'Update failed' : 'Add failed');
    } finally {
      saving.value = false;
    }
  }

  Future<void> changePassword(Map<String, dynamic> user) async {
    passwordController.clear();
    confirmPasswordController.clear();
    obscurePassword.value = true;
    obscureConfirm.value = true;

    final ok = await ChangeUserPasswordDialogWidget.show(
      userName: '${user['name'] ?? ''}',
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
      await _usersService.changePassword(
        id: '${user['id']}',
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

  Future<void> toggleBlock(Map<String, dynamic> user) async {
    final blocked = user['blocked'] == true;
    if (!blocked) {
      final confirmed = await AppConfirmDialog.show(
        title: 'Block user?',
        message: 'They will not be able to make new bookings until unblocked.',
        confirmLabel: 'Block',
        destructive: true,
      );
      if (!confirmed) return;
    }

    try {
      final updated = await _usersService.toggleBlock('${user['id']}');
      final index = items.indexWhere((u) => '${u['id']}' == '${user['id']}');
      if (index >= 0) items[index] = updated;
      AppSnackbar.success(blocked ? 'User unblocked' : 'User blocked');
    } catch (e) {
      AppSnackbar.errorFrom(e, title: 'User status');
    }
  }

  Future<void> deleteUser(Map<String, dynamic> user) async {
    final confirmed = await AppConfirmDialog.show(
      title: 'Delete user?',
      message: 'Remove this user from the system?',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed) return;

    try {
      final id = '${user['id']}';
      await _usersService.deleteUser(id);
      items.removeWhere((u) => '${u['id']}' == id);
      AppSnackbar.success('User removed');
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
