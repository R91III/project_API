import '../entities/category.dart';

abstract interface class CategoryRepository {
  Future<List<Category>> getAll();
  Future<Category> getById(int id);
  Future<Category> create(String name);
  Future<void> update(int id, String name);
  Future<void> delete(int id);
}
