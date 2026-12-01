import '../entities/auth_session.dart';

abstract interface class AuthRepository {
  Future<AuthSession> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<AuthSession> login({required String email, required String password});

  Future<AuthSession> refresh(String refreshToken);
}
