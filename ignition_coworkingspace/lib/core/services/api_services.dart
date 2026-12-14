import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart';

class ApiEndPoints {
  // User Auth & Profile
  static const String userLogin = 'users/login';
  static const String userProfile = 'users/me';
  static const String changeOwnPassword = 'users/me/password';
  static const String forgotPassword = 'users/forgot-password';
  static const String verifyPasswordPin = 'users/verify-pin';
  static const String resetPassword = 'users/reset-password';

  // Staff Auth & Profile
  static const String staffLogin = 'staff/login';
  static const String staffProfile = 'staff/me';

  // Staff member-user management
  static const String staffUsers = 'users';
  static String staffUser(String id) => 'users/$id';
  static String staffUserPassword(String id) => 'users/$id/password';
  static String staffUserToggleBlock(String id) => 'users/$id/toggle-block';
  static const String staffBookingRemaining = 'users/booking-remaining';

  // Staff account management
  static const String staffAccounts = 'staff';
  static String staffAccount(String id) => 'staff/$id';
  static String staffAccountPassword(String id) => 'staff/$id/password';
  static String staffAccountToggleStatus(String id) => 'staff/$id/toggle-status';

  // FCM Token Management
  static const String updateFcmToken = 'users/fcm-token';
  static const String updateStaffFcmToken = 'staff/fcm-token';

  // Booking & Slot Endpoints
  static const String bookings = 'bookings';
  static const String bookingSlots = 'bookings/slots';
  static const String bookingQuota = 'me/booking-quota';

  /// Staff status update helper: returns `bookings/{bookingId}/status`
  static String updateBookingStatus(String bookingId) =>
      'bookings/$bookingId/status';
}

/// Thrown after [ApiClient.onUnauthorized] so UI catch blocks can skip error toasts.
class UnauthorizedException implements Exception {
  @override
  String toString() => 'Unauthorized';
}

class ApiClient {
  final String _baseUrl;
  final Map<String, String> _headers = {'Content-Type': 'application/json'};

  /// Invoked when an authenticated request fails with an expired/invalid session.
  /// [message] is the server error text, when one was returned.
  static void Function(String? message)? onUnauthorized;

  ApiClient(this._baseUrl);

  String _url(String endpoint) {
    final base = _baseUrl.endsWith('/') ? _baseUrl : '$_baseUrl/';
    final path = endpoint.startsWith('/') ? endpoint.substring(1) : endpoint;
    return '$base$path';
  }

  String? _errorMessage(dynamic decoded) {
    if (decoded is! Map<String, dynamic>) return null;
    final err = decoded['error'];
    if (err is Map<String, dynamic>) {
      return err['message']?.toString();
    }
    return decoded['message']?.toString() ?? decoded['msg']?.toString();
  }

  bool _headerPresent(Map<String, String> headers, String name) {
    final target = name.toLowerCase();
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == target && entry.value.trim().isNotEmpty) {
        return true;
      }
    }
    return false;
  }

  /// Session requests send a user bearer and/or staff id.
  bool _isAuthenticatedRequest(Map<String, String> headers) {
    return _headerPresent(headers, 'authorization') ||
        _headerPresent(headers, 'x-staff-id');
  }

  Future<dynamic> _processResponse(
    http.Response response, {
    Map<String, String> headers = const {},
  }) async {
    log('API ${response.statusCode} ${response.body}');
    dynamic decoded;
    try {
      decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    } catch (_) {
      throw Exception('Invalid response from server');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final msg = _errorMessage(decoded) ?? 'Request failed';
    if (response.statusCode == 401 && _isAuthenticatedRequest(headers)) {
      onUnauthorized?.call(msg);
      throw UnauthorizedException();
    }
    throw Exception(msg);
  }

  Future<dynamic> get(String endpoint, {Map<String, String>? headers}) async {
    final h = {..._headers, ...?headers};
    final response = await http.get(Uri.parse(_url(endpoint)), headers: h);
    return _processResponse(response, headers: h);
  }

  Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data, {
    Map<String, String>? headers,
  }) async {
    final h = {..._headers, ...?headers};
    log('API POST ${jsonEncode(data)}');
    log("Url is ${_url(endpoint)}");
    final response = await http.post(
      Uri.parse(_url(endpoint)),
      headers: h,
      body: jsonEncode(data),
    );
    return _processResponse(response, headers: h);
  }

  Future<dynamic> postFormData(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    var request = http.MultipartRequest('POST', Uri.parse(_url(endpoint)));

    for (var key in data.keys) {
      var value = data[key];
      if (value is List<File>) {
        for (var file in value) {
          var fileStream = http.ByteStream(file.openRead());
          var length = await file.length();
          var multipartFile = http.MultipartFile(
            key,
            fileStream,
            length,
            filename: basename(file.path),
          );
          request.files.add(multipartFile);
        }
      } else {
        request.fields[key] = value.toString();
      }
    }

    var response = await request.send();
    final responseBody = await http.Response.fromStream(response);
    return _processResponse(
      responseBody,
      headers: Map<String, String>.from(request.headers),
    );
  }

  Future<dynamic> put(
    String endpoint,
    Map<String, dynamic> data, {
    Map<String, String>? headers,
  }) async {
    final h = {..._headers, ...?headers};
    final response = await http.put(
      Uri.parse(_url(endpoint)),
      headers: h,
      body: jsonEncode(data),
    );
    return _processResponse(response, headers: h);
  }

  Future<dynamic> patch(
    String endpoint,
    Map<String, dynamic> data, {
    Map<String, String>? headers,
  }) async {
    final h = {..._headers, ...?headers};
    final response = await http.patch(
      Uri.parse(_url(endpoint)),
      headers: h,
      body: jsonEncode(data),
    );
    return _processResponse(response, headers: h);
  }

  Future<dynamic> delete(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    final h = {..._headers, ...?headers};
    final response = await http.delete(Uri.parse(_url(endpoint)), headers: h);
    return _processResponse(response, headers: h);
  }
}
