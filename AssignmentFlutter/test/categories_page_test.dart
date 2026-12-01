import 'dart:io';

import 'package:assignment_flutter/domain/entities/category.dart';
import 'package:assignment_flutter/domain/repositories/category_repository.dart';
import 'package:assignment_flutter/domain/usecases/category_use_cases.dart';
import 'package:assignment_flutter/core/storage/token_storage_service.dart';
import 'package:assignment_flutter/presentation/controllers/category_controller.dart';
import 'package:assignment_flutter/presentation/pages/categories_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');
  const storageName = 'categories-page-widget-test';
  late GetStorage storage;
  late _FakeCategoryRepository repository;

  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          pathProviderChannel,
          (_) async => Directory.systemTemp.path,
        );

    storage = GetStorage(storageName, Directory.systemTemp.path);
    await storage.initStorage;
    repository = _FakeCategoryRepository();
    Get.put(
      CategoryController(
        CategoryUseCases(repository),
        TokenStorageService(storage),
      ),
    );
  });

  tearDown(() async {
    Get.reset();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, null);
    await storage.erase();
  });

  testWidgets('opens and saves a category form without lifecycle errors', (
    tester,
  ) async {
    await tester.pumpWidget(GetMaterialApp(home: const CategoriesPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Stationery');
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();

    expect(repository.categories, hasLength(1));
    expect(repository.categories.single.name, 'Stationery');
    expect(find.text('Stationery'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FakeCategoryRepository implements CategoryRepository {
  final categories = <Category>[];
  var _nextId = 1;

  @override
  Future<List<Category>> getAll() async => List.of(categories);

  @override
  Future<Category> getById(int id) async =>
      categories.firstWhere((category) => category.id == id);

  @override
  Future<Category> create(String name) async {
    final category = Category(
      id: _nextId++,
      name: name,
      createdAt: DateTime.utc(2026),
    );
    categories.add(category);
    return category;
  }

  @override
  Future<void> update(int id, String name) async {
    final index = categories.indexWhere((category) => category.id == id);
    categories[index] = Category(
      id: id,
      name: name,
      createdAt: categories[index].createdAt,
    );
  }

  @override
  Future<void> delete(int id) async {
    categories.removeWhere((category) => category.id == id);
  }
}
