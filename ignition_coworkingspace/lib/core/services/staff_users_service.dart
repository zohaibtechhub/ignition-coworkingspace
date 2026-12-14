import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/auth/auth_controller.dart';
import 'package:ignition_coworkingspace/core/constant/staff_api_config.dart';
import 'package:ignition_coworkingspace/core/services/api_services.dart';

/// Staff admin APIs for coworking members: list / create / update / password / block / delete.
class StaffUsersService {
  StaffUsersService({ApiClient? client, String? staffApiKey})
    : _client = client ?? ApiClient(StaffApiConfig.baseUrl),
      _staffApiKey = staffApiKey ?? StaffApiConfig.apiKey;

  final ApiClient _client;
  final String _staffApiKey;

  Map<String, String> get _headers {
    final key = _staffApiKey.trim();
    if (key.isEmpty) {
      throw Exception('Staff API key is not configured.');
    }
    final headers = <String, String>{'X-Staff-Key': key};
    if (Get.isRegistered<AuthController>()) {
      final staffId = Get.find<AuthController>().user.value?['id']
          ?.toString()
          .trim();
      if (staffId != null && staffId.isNotEmpty) {
        headers['X-Staff-Id'] = staffId;
      }
    }
    return headers;
  }

  Map<String, dynamic> _data(dynamic raw) {
    if (raw is! Map<String, dynamic>) throw Exception('Invalid response');
    if (raw['success'] != true || raw['data'] == null) {
      throw Exception('Request failed');
    }
    final data = raw['data'];
    if (data is! Map) throw Exception('Invalid payload');
    return Map<String, dynamic>.from(data);
  }

  Future<({List<Map<String, dynamic>> items, Map<String, dynamic> pagination})>
  fetchUsers({int page = 1, int limit = 20}) async {
    final raw = await _client.get(
      '${ApiEndPoints.staffUsers}?page=$page&limit=$limit',
      headers: _headers,
    );
    final data = _data(raw);
    final list = data['items'];
    final items = list is List
        ? list.map((e) => Map<String, dynamic>.from(e as Map)).toList()
        : <Map<String, dynamic>>[];
    final pagination = data['pagination'] is Map
        ? Map<String, dynamic>.from(data['pagination'] as Map)
        : <String, dynamic>{'page': page, 'limit': limit, 'total': 0, 'totalPages': 1};
    return (items: items, pagination: pagination);
  }

  Future<
    ({
      List<Map<String, dynamic>> items,
      Map<String, dynamic> pagination,
      String monthLabel,
      int maxPerMonth,
    })
  >
  fetchBookingRemaining({int page = 1, int limit = 20, String? month}) async {
    final monthQuery = month == null || month.trim().isEmpty
        ? ''
        : '&month=${Uri.encodeQueryComponent(month.trim())}';
    final raw = await _client.get(
      '${ApiEndPoints.staffBookingRemaining}?page=$page&limit=$limit$monthQuery',
      headers: _headers,
    );
    final data = _data(raw);
    final list = data['items'];
    final items = list is List
        ? list.map((e) => Map<String, dynamic>.from(e as Map)).toList()
        : <Map<String, dynamic>>[];
    final pagination = data['pagination'] is Map
        ? Map<String, dynamic>.from(data['pagination'] as Map)
        : <String, dynamic>{
            'page': page,
            'limit': limit,
            'total': 0,
            'totalPages': 1,
          };
    final maxRaw = data['maxPerMonth'];
    final maxPerMonth = maxRaw is num
        ? maxRaw.toInt()
        : int.tryParse('$maxRaw') ?? 0;
    return (
      items: items,
      pagination: pagination,
      monthLabel: '${data['monthLabel'] ?? ''}',
      maxPerMonth: maxPerMonth,
    );
  }

  Future<Map<String, dynamic>> createUser({
    required String name,
    required String email,
    required String password,
    String? branchId,
  }) async {
    final body = <String, dynamic>{
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
    };
    if (branchId != null && branchId.trim().isNotEmpty) {
      body['branchId'] = branchId.trim();
    }
    final raw = await _client.post(
      ApiEndPoints.staffUsers,
      body,
      headers: _headers,
    );
    return _data(raw);
  }

  Future<Map<String, dynamic>> updateUser({
    required String id,
    required String name,
    required String email,
    String? branchId,
  }) async {
    final body = <String, dynamic>{
      'name': name.trim(),
      'email': email.trim(),
      'branchId': (branchId == null || branchId.trim().isEmpty)
          ? null
          : branchId.trim(),
    };
    final raw = await _client.patch(
      ApiEndPoints.staffUser(id),
      body,
      headers: _headers,
    );
    return _data(raw);
  }

  Future<void> changePassword({
    required String id,
    required String password,
  }) async {
    final raw = await _client.patch(
      ApiEndPoints.staffUserPassword(id),
      {'password': password},
      headers: _headers,
    );
    _data(raw);
  }

  Future<Map<String, dynamic>> toggleBlock(String id) async {
    final raw = await _client.patch(
      ApiEndPoints.staffUserToggleBlock(id),
      const {},
      headers: _headers,
    );
    return _data(raw);
  }

  Future<void> deleteUser(String id) async {
    final raw = await _client.delete(
      ApiEndPoints.staffUser(id),
      headers: _headers,
    );
    _data(raw);
  }
}
