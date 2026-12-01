import 'dart:io';

import 'package:assignment_flutter/core/config/app_config.dart';
import 'package:assignment_flutter/core/errors/api_exception.dart';
import 'package:assignment_flutter/core/network/dio_client.dart';
import 'package:assignment_flutter/core/storage/token_storage_service.dart';
import 'package:assignment_flutter/data/datasources/auth_remote_data_source.dart';
import 'package:assignment_flutter/data/datasources/category_remote_data_source.dart';
import 'package:assignment_flutter/data/repositories/auth_repository_impl.dart';
import 'package:assignment_flutter/data/repositories/category_repository_impl.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const enabled = bool.fromEnvironment('RUN_API_INTEGRATION_TESTS');
  const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');
  final uri = Uri.tryParse(AppConfig.baseUrl);
  final isLoopbackApi =
      uri?.scheme == 'http' &&
      uri?.host == InternetAddress.loopbackIPv4.address;

  test(
    'registers, rotates refresh token and completes category CRUD against API',
    () async {
      await HttpOverrides.runWithHttpOverrides(() async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              pathProviderChannel,
              (_) async => Directory.systemTemp.path,
            );

        final containerName =
            'api-integration-${DateTime.now().microsecondsSinceEpoch}';
        final storage = GetStorage(containerName, Directory.systemTemp.path);
        await storage.initStorage;

        final tokenStorage = TokenStorageService(storage);
        final dio = DioClient(tokenStorage).dio;
        final authRepository = AuthRepositoryImpl(
          AuthRemoteDataSource(dio),
          tokenStorage,
        );
        final categoryRepository = CategoryRepositoryImpl(
          CategoryRemoteDataSource(dio),
        );

        final unique = DateTime.now().microsecondsSinceEpoch;
        final email = 'flutter-test-$unique@example.com';
        const password = 'Flutter-Test-123!';
        int? createdCategoryId;

        try {
          final registered = await authRepository.register(
            fullName: 'Flutter Integration Test',
            email: email,
            password: password,
          );
          expect(registered.email, email);
          expect(tokenStorage.accessToken, isNotEmpty);
          expect(tokenStorage.refreshToken, isNotEmpty);

          final oldRefreshToken = registered.refreshToken;
          final refreshed = await authRepository.refresh(oldRefreshToken);
          expect(refreshed.accessToken, isNotEmpty);
          expect(refreshed.refreshToken, isNot(oldRefreshToken));

          await expectLater(
            authRepository.refresh(oldRefreshToken),
            throwsA(isA<ApiException>()),
          );

          final initialCategories = await categoryRepository.getAll();
          final category = await categoryRepository.create(
            'Flutter test $unique',
          );
          createdCategoryId = category.id;
          expect(category.id, greaterThan(0));
          expect(category.name, 'Flutter test $unique');

          final fetched = await categoryRepository.getById(category.id);
          expect(fetched.name, category.name);
          expect(
            initialCategories.any((item) => item.id == category.id),
            isFalse,
          );

          await categoryRepository.update(
            category.id,
            'Flutter test updated $unique',
          );
          final updated = await categoryRepository.getById(category.id);
          expect(updated.name, 'Flutter test updated $unique');

          await categoryRepository.delete(category.id);
          createdCategoryId = null;
          await expectLater(
            categoryRepository.getById(category.id),
            throwsA(
              isA<ApiException>().having(
                (error) => error.statusCode,
                'statusCode',
                404,
              ),
            ),
          );
        } finally {
          final categoryId = createdCategoryId;
          if (categoryId != null) {
            await categoryRepository.delete(categoryId);
          }
          await tokenStorage.clear();
          dio.close(force: true);
        }
      }, _LocalHttpOverrides());
    },
    skip: !enabled || !isLoopbackApi,
  );
}

class _LocalHttpOverrides extends HttpOverrides {}
