import '../../domain/entities/auth_session.dart';

class AuthSessionModel extends AuthSession {
  const AuthSessionModel({
    required super.accessToken,
    required super.refreshToken,
    required super.email,
    required super.expiresAt,
    required super.refreshTokenExpiresAt,
  });

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) =>
      AuthSessionModel(
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String,
        email: json['email'] as String,
        expiresAt: DateTime.parse(json['expiresAt'] as String),
        refreshTokenExpiresAt: DateTime.parse(
          json['refreshTokenExpiresAt'] as String,
        ),
      );
}
