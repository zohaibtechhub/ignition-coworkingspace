import 'dart:developer';

import 'package:ignition_coworkingspace/core/constant/staff_api_config.dart';
import 'package:ignition_coworkingspace/core/services/api_services.dart';

import '../utils/notification_utils.dart';

/// Coworking member auth & profile operations: `POST /users/login`, `PUT /users/fcm-token`, etc.
class UserAuthService {
  UserAuthService({ApiClient? client})
    : _client = client ?? ApiClient(StaffApiConfig.baseUrl);

  final ApiClient _client;

  /// User login with automatic FCM token attachment
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final fcmToken = await NotificationUtil().getToken();
    log("User FCM token is $fcmToken");

    final payload = <String, dynamic>{
      'email': email.trim(),
      'password': password,
    };

    if (fcmToken != null && fcmToken.isNotEmpty) {
      payload['fcmToken'] = fcmToken;
    }

    final raw = await _client.post(ApiEndPoints.userLogin, payload);

    if (raw is! Map<String, dynamic>) {
      throw Exception('Unexpected login response');
    }
    if (raw['success'] != true || raw['data'] == null) {
      throw Exception(raw['error']?.toString() ?? 'Login failed');
    }

    final data = raw['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid login payload');
    }

    final map = Map<String, dynamic>.from(data);
    final token = map['token']?.toString().trim();
    if (token == null || token.isEmpty) {
      throw Exception('Server did not return a session token');
    }

    return map;
  }

  /// Update or refresh user FCM token while logged in
  Future<void> updateFcmToken({
    required String bearerToken,
    String? fcmToken,
  }) async {
    final tokenToSave = fcmToken ?? await NotificationUtil().getToken();
    log("Updating User FCM Token: $tokenToSave");

    final raw = await _client.put(
      ApiEndPoints.updateFcmToken,
      {'fcmToken': tokenToSave},
      headers: {'Authorization': 'Bearer $bearerToken'},
    );

    if (raw is! Map<String, dynamic> || raw['success'] != true) {
      throw Exception(
        raw['error']?.toString() ?? 'Failed to update user FCM token',
      );
    }
  }

  /// Fetch logged-in user profile
  Future<Map<String, dynamic>> getProfile({required String bearerToken}) async {
    final raw = await _client.get(
      ApiEndPoints.userProfile,
      headers: {'Authorization': 'Bearer $bearerToken'},
    );

    if (raw is! Map<String, dynamic> ||
        raw['success'] != true ||
        raw['data'] == null) {
      throw Exception(
        raw['error']?.toString() ?? 'Failed to fetch user profile',
      );
    }

    return Map<String, dynamic>.from(raw['data'] as Map);
  }

  Future<void> changePassword({
    required String bearerToken,
    required String currentPassword,
    required String newPassword,
  }) async {
    final raw = await _client.patch(
      ApiEndPoints.changeOwnPassword,
      {
        'currentPassword': currentPassword,
        'password': newPassword,
      },
      headers: {'Authorization': 'Bearer $bearerToken'},
    );
    if (raw is! Map<String, dynamic> || raw['success'] != true) {
      throw Exception('Could not update the password');
    }
  }

  Future<void> requestPasswordPin({required String email}) async {
    final raw = await _client.post(ApiEndPoints.forgotPassword, {
      'email': email.trim(),
    });
    if (raw is! Map<String, dynamic> || raw['success'] != true) {
      throw Exception('Could not send the PIN');
    }
  }

  Future<String> verifyPasswordPin({
    required String email,
    required String pin,
  }) async {
    final raw = await _client.post(ApiEndPoints.verifyPasswordPin, {
      'email': email.trim(),
      'pin': pin,
    });
    if (raw is! Map<String, dynamic> || raw['success'] != true) {
      throw Exception('That PIN is not valid');
    }
    final data = raw['data'];
    final token = data is Map ? data['resetToken']?.toString().trim() : null;
    if (token == null || token.isEmpty) {
      throw Exception('Server did not return a reset session');
    }
    return token;
  }

  Future<void> resetPassword({
    required String resetToken,
    required String password,
  }) async {
    final raw = await _client.post(ApiEndPoints.resetPassword, {
      'resetToken': resetToken,
      'password': password,
    });
    if (raw is! Map<String, dynamic> || raw['success'] != true) {
      throw Exception('Could not update the password');
    }
  }
}

/// Coworking staff auth & profile operations: `POST /staff/login`, `PUT /staff/fcm-token`, `GET /staff/me`.
class StaffAuthService {
  StaffAuthService({ApiClient? client, String? staffApiKey})
    : _client = client ?? ApiClient(StaffApiConfig.baseUrl),
      _staffApiKey = staffApiKey ?? StaffApiConfig.apiKey;

  final ApiClient _client;
  final String _staffApiKey;

  Map<String, String> get _baseHeaders => {'X-Staff-Key': _staffApiKey};

  /// Staff login (Supports super_admin, manager, office_boy) with automatic FCM token attachment
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final fcmToken = await NotificationUtil().getToken();
    log("Staff FCM token is $fcmToken");

    final payload = <String, dynamic>{
      'email': email.trim(),
      'password': password,
    };

    if (fcmToken != null && fcmToken.isNotEmpty) {
      payload['fcmToken'] = fcmToken;
    }

    final raw = await _client.post(
      ApiEndPoints.staffLogin,
      payload,
      headers: _baseHeaders,
    );

    if (raw is! Map<String, dynamic>) {
      throw Exception('Unexpected staff login response');
    }
    if (raw['success'] != true || raw['data'] == null) {
      throw Exception(raw['error']?.toString() ?? 'Staff login failed');
    }

    final data = raw['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid staff login payload');
    }

    final map = Map<String, dynamic>.from(data);
    final token = map['token']?.toString().trim();
    if (token == null || token.isEmpty) {
      throw Exception('Server did not return a session token');
    }

    return map;
  }

  /// Update or refresh staff member FCM token
  Future<void> updateFcmToken({
    required String staffId,
    String? fcmToken,
  }) async {
    final tokenToSave = fcmToken ?? await NotificationUtil().getToken();
    log("Updating Staff FCM Token for staffId [$staffId]: $tokenToSave");

    final raw = await _client.put(
      ApiEndPoints.updateStaffFcmToken,
      {'fcmToken': tokenToSave},
      headers: {..._baseHeaders, 'X-Staff-Id': staffId},
    );

    if (raw is! Map<String, dynamic> || raw['success'] != true) {
      throw Exception(
        raw['error']?.toString() ?? 'Failed to update staff FCM token',
      );
    }
  }

  /// Fetch logged-in staff profile
  Future<Map<String, dynamic>> getProfile({required String staffId}) async {
    final raw = await _client.get(
      ApiEndPoints.staffProfile,
      headers: {..._baseHeaders, 'X-Staff-Id': staffId},
    );

    if (raw is! Map<String, dynamic> ||
        raw['success'] != true ||
        raw['data'] == null) {
      throw Exception(
        raw['error']?.toString() ?? 'Failed to fetch staff profile',
      );
    }

    return Map<String, dynamic>.from(raw['data'] as Map);
  }
}
