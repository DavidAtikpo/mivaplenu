import 'package:mivaplenu/core/api_client.dart';
import 'package:mivaplenu/features/auth/auth_models.dart';

class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  Future<AuthSession> register({
    required String firstName,
    required String lastName,
    required String phone,
    required String password,
    required String role,
    String? email,
  }) async {
    final body = <String, dynamic>{
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'password': password,
      'role': role,
    };
    if (email != null && email.trim().isNotEmpty) {
      body['email'] = email.trim();
    }
    final json = await _api.post('/api/v1/auth/register', body);
    return AuthSession.fromJson(json);
  }

  Future<AuthSession> login({
    required String identifier,
    required String password,
  }) async {
    final json = await _api.post('/api/v1/auth/login', {
      'identifier': identifier,
      'password': password,
    });
    return AuthSession.fromJson(json);
  }

  Future<void> logout(String refreshToken) async {
    try {
      await _api.post('/api/v1/auth/logout', {'refreshToken': refreshToken});
    } on ApiException {
      // La session locale est effacée même si le serveur ne répond plus.
    }
  }
}
