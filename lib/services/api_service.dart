import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// An error answer from the backend (or "server not reachable").
class ApiException implements Exception {
  final String message;
  final int status;

  ApiException(this.message, [this.status = 0]);

  @override
  String toString() => message;
}

/// ALL HTTP CALLS OF THE ADMIN PANEL GO THROUGH THIS CLASS.
///
/// Every request carries the admin's Firebase ID token:
///     Authorization: Bearer (token)
/// The backend checks the token AND that the account has the ADMIN role, on every call.
/// Hiding a button in this panel is never the protection; the server is.
///
/// The backend always answers {success, message, data}. The methods return `data`.
class ApiService {
  // Set when building:  flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8080
  static const String _buildTimeUrl = String.fromEnvironment('API_BASE_URL');
  static const String _prefsKey = 'server_address';
  static String? _savedUrl;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _savedUrl = prefs.getString(_prefsKey);
  }

  /// e.g. http://localhost:8080
  static String get serverUrl {
    if (_savedUrl != null && _savedUrl!.isNotEmpty) return _savedUrl!;
    if (_buildTimeUrl.isNotEmpty) return _buildTimeUrl;
    return 'http://localhost:8080';
  }

  static Future<void> setServerUrl(String url) async {
    var clean = url.trim();
    while (clean.endsWith('/')) {
      clean = clean.substring(0, clean.length - 1);
    }
    final prefs = await SharedPreferences.getInstance();
    if (clean.isEmpty) {
      await prefs.remove(_prefsKey);
      _savedUrl = null;
    } else {
      await prefs.setString(_prefsKey, clean);
      _savedUrl = clean;
    }
  }

  static Future<Map<String, String>> _headers() async {
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Uri _uri(String endpoint) => Uri.parse('$serverUrl/api/$endpoint');

  static Future<dynamic> get(String endpoint) async =>
      _send(() async => http.get(_uri(endpoint), headers: await _headers()));

  static Future<dynamic> post(String endpoint, [Map<String, dynamic>? body]) async =>
      _send(() async => http.post(_uri(endpoint), headers: await _headers(), body: jsonEncode(body ?? {})));

  static Future<dynamic> put(String endpoint, [Map<String, dynamic>? body]) async =>
      _send(() async => http.put(_uri(endpoint), headers: await _headers(), body: jsonEncode(body ?? {})));

  static Future<dynamic> delete(String endpoint) async =>
      _send(() async => http.delete(_uri(endpoint), headers: await _headers()));

  /// Downloads an uploaded file (doctor photo or document). [path] looks like "/api/files/abc.png".
  /// These files need the login token, so a plain image URL would not work.
  static Future<Uint8List> fileBytes(String path) async {
    final uri = path.startsWith('http') ? Uri.parse(path) : Uri.parse('$serverUrl$path');
    http.Response response;
    try {
      response = await http.get(uri, headers: await _headers()).timeout(const Duration(seconds: 30));
    } catch (_) {
      throw ApiException('Cannot reach the server.');
    }
    if (response.statusCode != 200) throw ApiException('File could not be loaded', response.statusCode);
    return response.bodyBytes;
  }

  static Future<dynamic> _send(Future<http.Response> Function() request) async {
    http.Response response;
    try {
      response = await request().timeout(const Duration(seconds: 20));
    } catch (_) {
      throw ApiException('Cannot reach the server at $serverUrl. Is the backend running?');
    }

    dynamic body;
    try {
      body = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      body = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body is Map ? body['data'] : null;
    }

    // Error: prefer the first field error ("name: must not be blank"), else the message
    String message = 'Something went wrong (${response.statusCode})';
    if (body is Map) {
      final errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        message = errors.values.first.toString();
      } else if (body['message'] != null) {
        message = body['message'].toString();
      }
    }
    throw ApiException(message, response.statusCode);
  }
}
