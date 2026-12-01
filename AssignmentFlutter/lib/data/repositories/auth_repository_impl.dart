import 'package:dio/dio.dart';

import '../../core/errors/api_error_handler.dart';
import '../../core/storage/token_storage_service.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_session_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote, this._tokenStorage);

  final AuthRemoteDataSource _remote;
  final TokenStorageService _tokenStorage;

  @override
  Future<AuthSession> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final session = await _remote.register(
        fullName: fullName,
        email: email,
        password: password,
      );
      await _saveSession(session);
      return session;
    } on DioException catch (error) {
      throw ApiErrorHandler.fromDio(error);
    }
  }

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final session = await _remote.login(email: email, password: password);
      await _saveSession(session);
      return session;
    } on DioException catch (error) {
      throw ApiErrorHandler.fromDio(error);
    }
  }

  @override
  Future<AuthSession> refresh(String refreshToken) async {
    try {
      final session = await _remote.refresh(refreshToken);
      await _saveSession(session);
      return session;
    } on DioException catch (error) {
      throw ApiErrorHandler.fromDio(error);
    }
  }

  Future<void> _saveSession(AuthSessionModel session) =>
      _tokenStorage.saveSession(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
        userEmail: session.email,
      );
}
