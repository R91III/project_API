import 'package:get/get.dart';

import '../../app/app_routes.dart';
import '../../core/errors/api_exception.dart';
import '../../core/storage/token_storage_service.dart';
import '../../domain/entities/category.dart';
import '../../domain/usecases/category_use_cases.dart';

class CategoryController extends GetxController {
  CategoryController(this._useCases, this._tokenStorage);

  final CategoryUseCases _useCases;
  final TokenStorageService _tokenStorage;

  final categories = <Category>[].obs;
  final isLoading = false.obs;
  final isSubmitting = false.obs;
  final errorMessage = ''.obs;
  final actionError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadCategories();
  }

  Future<void> loadCategories() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      categories.assignAll(await _useCases.getAll());
    } on ApiException catch (error) {
      errorMessage.value = error.message;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createCategory(String name) async {
    return _submit(() async {
      final category = await _useCases.create(name.trim());
      categories.add(category);
    });
  }

  Future<bool> updateCategory(int id, String name) async {
    return _submit(() async {
      await _useCases.update(id, name.trim());
      final index = categories.indexWhere((category) => category.id == id);
      if (index >= 0) {
        categories[index] = Category(
          id: id,
          name: name.trim(),
          createdAt: categories[index].createdAt,
        );
      }
    });
  }

  Future<bool> deleteCategory(int id) async {
    return _submit(() async {
      await _useCases.delete(id);
      categories.removeWhere((category) => category.id == id);
    });
  }

  Future<bool> _submit(Future<void> Function() action) async {
    isSubmitting.value = true;
    actionError.value = '';
    try {
      await action();
      return true;
    } on ApiException catch (error) {
      actionError.value = error.message;
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> logout() async {
    await _tokenStorage.clear();
    Get.offAllNamed(AppRoutes.login);
  }
}
