import 'package:get/get.dart';
import 'package:ignition_coworkingspace/controllers/auth/auth_controller.dart';
import 'package:ignition_coworkingspace/core/constant/master_data.dart';
import 'package:ignition_coworkingspace/core/constant/staff_api_config.dart';
import 'package:ignition_coworkingspace/core/services/api_services.dart';

class BookingService {
  BookingService({ApiClient? client})
    : _client = client ?? ApiClient(StaffApiConfig.baseUrl);

  final ApiClient _client;

  AuthController? get _auth {
    if (!Get.isRegistered<AuthController>()) return null;
    return Get.find<AuthController>();
  }

  String? get _bearerToken {
    final t = _auth?.user.value?['token']?.toString().trim();
    if (t == null || t.isEmpty) return null;
    return t;
  }

  bool get _isStaffSession {
    final role = _auth?.user.value?['role']?.toString().trim() ?? '';
    if (role.isEmpty || role == MasterData.user) return false;
    return role == MasterData.officeBoy ||
        role == MasterData.manager ||
        role == MasterData.superAdmin;
  }

  /// Member app: `Authorization: Bearer`. Staff tools: `x-staff-key` (+ id).
  Map<String, String> get _authHeaders {
    if (_isStaffSession) {
      final k = StaffApiConfig.apiKey.trim();
      if (k.isEmpty) {
        throw Exception('Staff API key is not configured.');
      }
      final headers = <String, String>{'x-staff-key': k};
      final staffId = _auth?.user.value?['id']?.toString().trim();
      if (staffId != null && staffId.isNotEmpty) {
        headers['x-staff-id'] = staffId;
      }
      return headers;
    }

    final token = _bearerToken;
    if (token != null) {
      return {'Authorization': 'Bearer $token'};
    }
    final k = StaffApiConfig.apiKey.trim();
    if (k.isEmpty) {
      throw Exception(
        'Sign in required. For staff-only scripts, set STAFF_API_KEY.',
      );
    }
    return {'x-staff-key': k};
  }

  Map<String, dynamic> _requireDataMap(dynamic raw) {
    if (raw is! Map<String, dynamic>) throw Exception('Invalid response');
    if (raw['success'] != true || raw['data'] == null) {
      throw Exception(raw['error']?.toString() ?? 'Request failed');
    }
    final d = raw['data'];
    if (d is! Map) throw Exception('Invalid payload');
    return Map<String, dynamic>.from(d);
  }

  Future<List<Map<String, dynamic>>> fetchBranches({
    int page = 1,
    int limit = 50,
  }) async {
    final raw = await _client.get(
      'branches?page=$page&limit=$limit',
      headers: _authHeaders,
    );
    final data = _requireDataMap(raw);
    final list = data['items'];
    if (list is! List) return [];
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  /// `month`: `YYYY-MM`. `date`: `YYYY-MM-DD` for same-day booking usage.
  Future<Map<String, dynamic>> fetchBookingQuota({
    String? month,
    String? date,
  }) async {
    final params = <String>[];
    if (month != null && month.length >= 7) {
      params.add('month=${Uri.encodeQueryComponent(month.substring(0, 7))}');
    }
    if (date != null && date.length >= 10) {
      params.add('date=${Uri.encodeQueryComponent(date.substring(0, 10))}');
    }
    final q = params.isEmpty ? '' : '?${params.join('&')}';
    final raw = await _client.get(
      '${ApiEndPoints.bookingQuota}$q',
      headers: _authHeaders,
    );
    return _requireDataMap(raw);
  }

  Future<
    ({List<Map<String, dynamic>> items, bool isWorkingDay, String message})
  >
  fetchSlots({required int branchId, required String bookingDate}) async {
    final q =
        '${ApiEndPoints.bookingSlots}?branchId=$branchId&date=${Uri.encodeQueryComponent(bookingDate)}';
    final raw = await _client.get(q, headers: _authHeaders);
    final data = _requireDataMap(raw);
    final list = data['items'];
    final items = list is List
        ? list.map((e) => Map<String, dynamic>.from(e as Map)).toList()
        : <Map<String, dynamic>>[];
    final isWorkingDay = data['isWorkingDay'] == false ? false : true;
    final message = '${data['message'] ?? ''}'.trim();
    return (items: items, isWorkingDay: isWorkingDay, message: message);
  }

  Future<Map<String, dynamic>> createBooking({
    required int branchId,
    required String bookingDate,
    required String startTime,
    required String endTime,
    String visitorName = '',
    String visitorEmail = '',
  }) async {
    final body = <String, dynamic>{
      'branchId': branchId,
      'bookingDate': bookingDate,
      'startTime': _hhmm(startTime),
      'endTime': _hhmm(endTime),
    };
    if (_bearerToken == null || _isStaffSession) {
      body['visitorName'] = visitorName.trim();
      body['visitorEmail'] = visitorEmail.trim().toLowerCase();
    }

    final raw = await _client.post(
      ApiEndPoints.bookings,
      body,
      headers: _authHeaders,
    );
    return _requireDataMap(raw);
  }

  Future<
    ({
      List<Map<String, dynamic>> items,
      Map<String, dynamic> pagination,
      Map<String, dynamic> counts,
    })
  >
  fetchBookingsPage({
    int page = 1,
    int limit = 20,
    String? visitorEmail,
    String? branchId,
    String? status,
  }) async {
    final useEmailFilter =
        (_bearerToken == null || _isStaffSession) &&
        visitorEmail != null &&
        visitorEmail.trim().isNotEmpty;
    final emailQ = useEmailFilter
        ? '&visitorEmail=${Uri.encodeQueryComponent(visitorEmail.trim().toLowerCase())}'
        : '';
    final branchQ = branchId != null && branchId.trim().isNotEmpty
        ? '&branchId=${Uri.encodeQueryComponent(branchId.trim())}'
        : '';
    final statusQ = status != null && status.trim().isNotEmpty && status != 'all'
        ? '&status=${Uri.encodeQueryComponent(status.trim())}'
        : '';
    final raw = await _client.get(
      '${ApiEndPoints.bookings}?page=$page&limit=$limit$emailQ$branchQ$statusQ',
      headers: _authHeaders,
    );
    final data = _requireDataMap(raw);
    final list = data['items'];
    final items = list is List
        ? list.map((e) => Map<String, dynamic>.from(e as Map)).toList()
        : <Map<String, dynamic>>[];
    final pag = data['pagination'];
    final pagination = pag is Map
        ? Map<String, dynamic>.from(pag)
        : <String, dynamic>{};
    final rawCounts = data['counts'];
    final counts = rawCounts is Map
        ? Map<String, dynamic>.from(rawCounts)
        : <String, dynamic>{};
    return (items: items, pagination: pagination, counts: counts);
  }

  /// Staff/Manager action to approve, reject, cancel, or modify a booking status
  Future<Map<String, dynamic>> updateBookingStatus({
    required String bookingId,
    required String status,
  }) async {
    final endpoint = ApiEndPoints.updateBookingStatus(bookingId);
    final raw = await _client.patch(endpoint, {
      'status': status.trim(),
    }, headers: _authHeaders);
    return _requireDataMap(raw);
  }

  static String _hhmm(String t) {
    final s = t.trim();
    if (s.length >= 5) return s.substring(0, 5);
    return s;
  }
}
