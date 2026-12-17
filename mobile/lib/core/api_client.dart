import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mivaplenu/features/auth/auth_models.dart';
import 'package:mivaplenu/features/auth/session_store.dart';

class ApiException implements Exception {
  ApiException(this.status, this.message);

  final int status;
  final String message;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({
    required this.baseUrl,
    required this.session,
    http.Client? httpClient,
  }) : _http = httpClient ?? http.Client();

  final String baseUrl;
  final SessionStore session;
  final http.Client _http;

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body, {
    bool auth = false,
  }) {
    return _send('POST', path, body: body, auth: auth);
  }

  Future<Map<String, dynamic>> get(String path, {bool auth = true}) {
    return _send('GET', path, auth: auth);
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    required bool auth,
  }) async {
    var response = await _once(method, path, body: body, auth: auth);
    if (response.statusCode == 401 && auth) {
      final refreshed = await tryRefresh();
      if (refreshed) {
        response = await _once(method, path, body: body, auth: true);
      }
    }
    return _decode(response);
  }

  Future<bool> tryRefresh() async {
    final current = await session.read();
    if (current == null) {
      return false;
    }
    final response = await _once(
      'POST',
      '/api/v1/auth/refresh',
      body: {'refreshToken': current.refreshToken},
      auth: false,
    );
    if (response.statusCode != 200) {
      await session.clear();
      return false;
    }
    final next = AuthSession.fromJson(_decode(response));
    await session.save(next);
    return true;
  }

  Future<http.Response> _once(
    String method,
    String path, {
    Map<String, dynamic>? body,
    required bool auth,
  }) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (auth) {
      final current = await session.read();
      if (current != null) {
        headers['Authorization'] = 'Bearer ${current.accessToken}';
      }
    }
    final uri = Uri.parse('$baseUrl$path');
    try {
      return switch (method) {
        'POST' => await _http
            .post(uri, headers: headers, body: jsonEncode(body))
            .timeout(const Duration(seconds: 20)),
        _ => await _http.get(uri, headers: headers).timeout(const Duration(seconds: 20)),
      };
    } catch (_) {
      throw ApiException(0, 'Impossible de joindre le serveur.');
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> payload = {};
    if (response.body.isNotEmpty) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        payload = decoded;
      }
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return payload;
    }
    final message = payload['message'] as String? ?? 'La requête a échoué.';
    throw ApiException(response.statusCode, message);
  }
}
