import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/datasources/category_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/usecases/auth_use_cases.dart';
import '../../domain/usecases/category_use_cases.dart';
import '../network/dio_client.dart';
import '../storage/token_storage_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(DioClient(Get.find<TokenStorageService>()), permanent: true);
    Get.lazyPut<Dio>(() => Get.find<DioClient>().dio, fenix: true);

    Get.lazyPut<AuthRemoteDataSource>(
      () => AuthRemoteDataSource(Get.find<Dio>()),
      fenix: true,
    );
    Get.lazyPut<CategoryRemoteDataSource>(
      () => CategoryRemoteDataSource(Get.find<Dio>()),
      fenix: true,
    );

    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(
        Get.find<AuthRemoteDataSource>(),
        Get.find<TokenStorageService>(),
      ),
      fenix: true,
    );
    Get.lazyPut<CategoryRepository>(
      () => CategoryRepositoryImpl(Get.find<CategoryRemoteDataSource>()),
      fenix: true,
    );

    Get.lazyPut<AuthUseCases>(
      () => AuthUseCases(Get.find<AuthRepository>()),
      fenix: true,
    );
    Get.lazyPut<CategoryUseCases>(
      () => CategoryUseCases(Get.find<CategoryRepository>()),
      fenix: true,
    );
  }
}
