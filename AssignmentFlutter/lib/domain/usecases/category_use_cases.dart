import '../entities/category.dart';
import '../repositories/category_repository.dart';

class CategoryUseCases {
  const CategoryUseCases(this._repository);

  final CategoryRepository _repository;

  Future<List<Category>> getAll() => _repository.getAll();

  Future<Category> getById(int id) => _repository.getById(id);

  Future<Category> create(String name) => _repository.create(name);

  Future<void> update(int id, String name) => _repository.update(id, name);

  Future<void> delete(int id) => _repository.delete(id);
}
