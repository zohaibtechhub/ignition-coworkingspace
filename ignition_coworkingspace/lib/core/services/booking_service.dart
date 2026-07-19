import 'package:get/get.dart';

import 'package:ignition_coworkingspace/controllers/auth/auth_controller.dart';
import 'package:ignition_coworkingspace/core/constant/staff_api_config.dart';
import 'package:ignition_coworkingspace/core/services/api_services.dart';

class BookingService {
  BookingService({ApiClient? client})
      : _client = client ?? ApiClient(StaffApiConfig.baseUrl);

  final ApiClient _client;

  String? get _bearerToken {
    if (!Get.isRegistered<AuthController>()) return null;
    final t = Get.find<AuthController>().user.value?['token']?.toString().trim();
    if (t == null || t.isEmpty) return null;
    return t;
  }

  /// Member app: `Authorization: Bearer`. Staff tools: `x-staff-key`.
  Map<String, String> get _authHeaders {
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
      throw Exception('Request failed');
    }
    final d = raw['data'];
    if (d is! Map) throw Exception('Invalid payload');
    return Map<String, dynamic>.from(d);
  }

  Future<List<Map<String, dynamic>>> fetchBranches({int page = 1, int limit = 50}) async {
    final raw = await _client.get(
      'branches?page=$page&limit=$limit',
      headers: _authHeaders,
    );
    final data = _requireDataMap(raw);
    final list = data['items'];
    if (list is! List) return [];
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  /// `month`: `YYYY-MM` for quota in that calendar month (defaults to current month on server).
  Future<Map<String, dynamic>> fetchBookingQuota({String? month}) async {
    final q = (month != null && month.length >= 7)
        ? '?month=${Uri.encodeQueryComponent(month.substring(0, 7))}'
        : '';
    final raw = await _client.get(
      'me/booking-quota$q',
      headers: _authHeaders,
    );
    return _requireDataMap(raw);
  }

  Future<({List<Map<String, dynamic>> items, bool isWorkingDay, String message})>
      fetchSlots({
    required int branchId,
    required String bookingDate,
  }) async {
    final q =
        'bookings/slots?branchId=$branchId&date=${Uri.encodeQueryComponent(bookingDate)}';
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
    if (_bearerToken == null) {
      body['visitorName'] = visitorName.trim();
      body['visitorEmail'] = visitorEmail.trim().toLowerCase();
    }

    final raw = await _client.post(
      'bookings',
      body,
      headers: _authHeaders,
    );
    return _requireDataMap(raw);
  }

  Future<({List<Map<String, dynamic>> items, Map<String, dynamic> pagination})>
      fetchBookingsPage({
    int page = 1,
    int limit = 20,
    String? visitorEmail,
  }) async {
    final useEmailFilter =
        _bearerToken == null &&
        visitorEmail != null &&
        visitorEmail.trim().isNotEmpty;
    final emailQ = useEmailFilter
        ? '&visitorEmail=${Uri.encodeQueryComponent(visitorEmail.trim().toLowerCase())}'
        : '';
    final raw = await _client.get(
      'bookings?page=$page&limit=$limit$emailQ',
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
    return (items: items, pagination: pagination);
  }

  static String _hhmm(String t) {
    final s = t.trim();
    if (s.length >= 5) return s.substring(0, 5);
    return s;
  }
}
