import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../config/app_config.dart';
import '../../app/app_routes.dart';
import '../storage/token_storage_service.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this._tokenStorage, required this._dio})
    : _refreshDio = Dio(
        BaseOptions(
          baseUrl: AppConfig.baseUrl,
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 20),
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
        ),
      );

  final TokenStorageService _tokenStorage;
  final Dio _dio;
  final Dio _refreshDio;
  Future<String?>? _refreshInProgress;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final accessToken = _tokenStorage.accessToken;
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    final statusCode = err.response?.statusCode;
    final isAuthEndpoint =
        request.path.endsWith('/api/auth/login') ||
        request.path.endsWith('/api/auth/register') ||
        request.path.endsWith('/api/auth/refresh');

    if (statusCode != 401 ||
        isAuthEndpoint ||
        request.extra['retriedAfterRefresh'] == true) {
      handler.next(err);
      return;
    }

    final accessToken = await _getFreshAccessToken();
    if (accessToken == null) {
      await _tokenStorage.clear();
      if (Get.currentRoute != AppRoutes.login &&
          Get.currentRoute != AppRoutes.register) {
        Get.offAllNamed(AppRoutes.login);
      }
      handler.next(err);
      return;
    }

    request
      ..headers['Authorization'] = 'Bearer $accessToken'
      ..extra['retriedAfterRefresh'] = true;

    try {
      handler.resolve(await _dio.fetch<dynamic>(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<String?> _getFreshAccessToken() {
    final currentRefresh = _refreshInProgress;
    if (currentRefresh != null) {
      return currentRefresh;
    }

    final completer = Completer<String?>();
    _refreshInProgress = completer.future;
    _rotateToken(completer);
    return completer.future;
  }

  Future<void> _rotateToken(Completer<String?> completer) async {
    try {
      final refreshToken = _tokenStorage.refreshToken;
      if (refreshToken == null || refreshToken.isEmpty) {
        completer.complete(null);
        return;
      }

      final response = await _refreshDio.post<Map<String, dynamic>>(
        '/api/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final data = response.data;
      final accessToken = data?['accessToken'];
      final newRefreshToken = data?['refreshToken'];
      final email = data?['email'];

      if (accessToken is! String ||
          accessToken.isEmpty ||
          newRefreshToken is! String ||
          newRefreshToken.isEmpty ||
          email is! String) {
        throw const FormatException('Invalid token refresh response.');
      }

      await _tokenStorage.saveSession(
        accessToken: accessToken,
        refreshToken: newRefreshToken,
        userEmail: email,
      );
      completer.complete(accessToken);
    } on DioException catch (error, stackTrace) {
      debugPrint('Token refresh failed: ${error.message}\n$stackTrace');
      completer.complete(null);
    } on FormatException catch (error, stackTrace) {
      debugPrint('Token refresh response invalid: $error\n$stackTrace');
      completer.complete(null);
    } catch (error, stackTrace) {
      debugPrint('Could not persist refreshed token: $error\n$stackTrace');
      completer.complete(null);
    } finally {
      _refreshInProgress = null;
    }
  }
}
