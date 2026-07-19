import 'package:ignition_coworkingspace/core/constant/staff_api_config.dart';
import 'package:ignition_coworkingspace/core/services/api_services.dart';

/// Coworking member login: `POST /api/users/login` (no API key header).
class UserAuthService {
  UserAuthService({ApiClient? client})
      : _client = client ?? ApiClient(StaffApiConfig.baseUrl);

  final ApiClient _client;

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final raw = await _client.post(
      ApiEndPoints.userLogin,
      {'email': email.trim(), 'password': password},
    );

    if (raw is! Map<String, dynamic>) {
      throw Exception('Unexpected login response');
    }
    if (raw['success'] != true || raw['data'] == null) {
      throw Exception('Login failed');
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
}
