import 'package:dio/dio.dart';

import '../../core/errors/api_error_handler.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_remote_data_source.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  const CategoryRepositoryImpl(this._remote);

  final CategoryRemoteDataSource _remote;

  @override
  Future<List<Category>> getAll() async {
    try {
      return await _remote.getAll();
    } on DioException catch (error) {
      throw ApiErrorHandler.fromDio(error);
    }
  }

  @override
  Future<Category> getById(int id) async {
    try {
      return await _remote.getById(id);
    } on DioException catch (error) {
      throw ApiErrorHandler.fromDio(error);
    }
  }

  @override
  Future<Category> create(String name) async {
    try {
      return await _remote.create(name);
    } on DioException catch (error) {
      throw ApiErrorHandler.fromDio(error);
    }
  }

  @override
  Future<void> update(int id, String name) async {
    try {
      await _remote.update(id, name);
    } on DioException catch (error) {
      throw ApiErrorHandler.fromDio(error);
    }
  }

  @override
  Future<void> delete(int id) async {
    try {
      await _remote.delete(id);
    } on DioException catch (error) {
      throw ApiErrorHandler.fromDio(error);
    }
  }
}
