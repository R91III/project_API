import 'package:get_storage/get_storage.dart';

class TokenStorageService {
  TokenStorageService(this._storage);

  static const _accessTokenKey = 'accessToken';
  static const _refreshTokenKey = 'refreshToken';
  static const _userEmailKey = 'userEmail';

  final GetStorage _storage;

  String? get accessToken => _storage.read<String>(_accessTokenKey);
  String? get refreshToken => _storage.read<String>(_refreshTokenKey);
  String? get userEmail => _storage.read<String>(_userEmailKey);
  bool get hasSession =>
      (accessToken?.isNotEmpty ?? false) || (refreshToken?.isNotEmpty ?? false);

  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    required String userEmail,
  }) async {
    await _storage.write(_accessTokenKey, accessToken);
    await _storage.write(_refreshTokenKey, refreshToken);
    await _storage.write(_userEmailKey, userEmail);
  }

  Future<void> clear() async {
    await _storage.remove(_accessTokenKey);
    await _storage.remove(_refreshTokenKey);
    await _storage.remove(_userEmailKey);
  }
}
