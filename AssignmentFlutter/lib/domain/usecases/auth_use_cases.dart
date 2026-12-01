import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class AuthUseCases {
  const AuthUseCases(this._repository);

  final AuthRepository _repository;

  Future<AuthSession> register({
    required String fullName,
    required String email,
    required String password,
  }) => _repository.register(
    fullName: fullName,
    email: email,
    password: password,
  );

  Future<AuthSession> login({
    required String email,
    required String password,
  }) => _repository.login(email: email, password: password);

  Future<AuthSession> refresh(String refreshToken) =>
      _repository.refresh(refreshToken);
}
