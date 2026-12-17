import 'package:flutter/foundation.dart';
import 'package:mivaplenu/core/api_client.dart';
import 'package:mivaplenu/features/auth/auth_models.dart';
import 'package:mivaplenu/features/auth/auth_repository.dart';
import 'package:mivaplenu/features/auth/session_store.dart';

enum AuthPhase { restoring, anonymous, authenticated }

class AuthController extends ChangeNotifier {
  AuthController({
    required this.repository,
    required this.store,
  });

  final AuthRepository repository;
  final SessionStore store;

  AuthPhase phase = AuthPhase.restoring;
  AuthSession? session;
  bool busy = false;
  String? error;

  Future<void> restore() async {
    final saved = await store.read();
    session = saved;
    phase = saved == null ? AuthPhase.anonymous : AuthPhase.authenticated;
    notifyListeners();
  }

  Future<bool> login(String identifier, String password) {
    return _guard(() async {
      final next = await repository.login(identifier: identifier, password: password);
      await store.save(next);
      session = next;
      phase = AuthPhase.authenticated;
    });
  }

  Future<bool> register({
    required String firstName,
    required String lastName,
    required String phone,
    required String password,
    required String role,
    String? email,
  }) {
    return _guard(() async {
      final next = await repository.register(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        password: password,
        role: role,
        email: email,
      );
      await store.save(next);
      session = next;
      phase = AuthPhase.authenticated;
    });
  }

  Future<void> logout() async {
    final current = session;
    session = null;
    phase = AuthPhase.anonymous;
    error = null;
    notifyListeners();
    if (current != null) {
      await repository.logout(current.refreshToken);
      await store.clear();
    }
  }

  Future<bool> _guard(Future<void> Function() action) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on ApiException catch (exception) {
      error = exception.message;
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
