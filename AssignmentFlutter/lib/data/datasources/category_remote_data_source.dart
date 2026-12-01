import 'package:dio/dio.dart';

import '../models/category_model.dart';

class CategoryRemoteDataSource {
  const CategoryRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<CategoryModel>> getAll() async {
    final response = await _dio.get<List<dynamic>>('/api/Categories');
    return (response.data ?? const [])
        .map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<CategoryModel> getById(int id) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/Categories/$id',
    );
    return CategoryModel.fromJson(response.data!);
  }

  Future<CategoryModel> create(String name) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/Categories',
      data: {'name': name},
    );
    return CategoryModel.fromJson(response.data!);
  }

  Future<void> update(int id, String name) async {
    await _dio.put<void>('/api/Categories/$id', data: {'name': name});
  }

  Future<void> delete(int id) async {
    await _dio.delete<void>('/api/Categories/$id');
  }
}
