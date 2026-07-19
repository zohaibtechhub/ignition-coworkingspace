import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart';

class ApiEndPoints {
  static const String userLogin = 'users/login';
}

class ApiClient {
  final String _baseUrl;
  final Map<String, String> _headers = {'Content-Type': 'application/json'};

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

  Future<dynamic> _processResponse(http.Response response) async {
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
    throw Exception(msg);
  }

  Future<dynamic> get(String endpoint, {Map<String, String>? headers}) async {
    final h = {..._headers, ...?headers};
    final response = await http.get(Uri.parse(_url(endpoint)), headers: h);
    return _processResponse(response);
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
    return _processResponse(response);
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
    return _processResponse(responseBody);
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
    return _processResponse(response);
  }

  Future<dynamic> delete(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    final h = {..._headers, ...?headers};
    final response = await http.delete(Uri.parse(_url(endpoint)), headers: h);
    return _processResponse(response);
  }
}
