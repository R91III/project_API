import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../app/app_routes.dart';
import '../../core/errors/api_exception.dart';
import '../../core/storage/token_storage_service.dart';
import '../../domain/usecases/auth_use_cases.dart';

class AuthController extends GetxController {
  AuthController(this._authUseCases, this._tokenStorage);

  final AuthUseCases _authUseCases;
  final TokenStorageService _tokenStorage;

  final isLoading = false.obs;
  final errorMessage = ''.obs;

  Future<void> login({required String email, required String password}) async {
    await _run(() async {
      await _authUseCases.login(email: email, password: password);
    });
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    await _run(() async {
      await _authUseCases.register(
        fullName: fullName,
        email: email,
        password: password,
      );
    });
  }

  Future<void> logout() async {
    await _tokenStorage.clear();
    Get.offAllNamed(AppRoutes.login);
  }

  Future<void> _run(Future<void> Function() action) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      await action();
      Get.offAllNamed(AppRoutes.categories);
    } on ApiException catch (error) {
      errorMessage.value = error.message;
    } catch (error, stackTrace) {
      debugPrint('Authentication request failed: $error\n$stackTrace');
      errorMessage.value = 'حدث خطأ غير متوقع. حاول مرة أخرى.';
    } finally {
      isLoading.value = false;
    }
  }
}
