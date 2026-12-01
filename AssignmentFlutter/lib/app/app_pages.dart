import 'package:get/get.dart';

import '../core/routes/auth_guard_middleware.dart';
import '../presentation/controllers/auth_controller.dart';
import '../presentation/controllers/category_controller.dart';
import '../presentation/pages/auth_gate_page.dart';
import '../presentation/pages/categories_page.dart';
import '../presentation/pages/login_page.dart';
import '../presentation/pages/register_page.dart';
import 'app_routes.dart';

abstract final class AppPages {
  static final pages = <GetPage<dynamic>>[
    GetPage(name: AppRoutes.bootstrap, page: AuthGatePage.new),
    GetPage(
      name: AppRoutes.login,
      page: LoginPage.new,
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(
          () => AuthController(Get.find(), Get.find()),
        );
      }),
    ),
    GetPage(
      name: AppRoutes.register,
      page: RegisterPage.new,
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(
          () => AuthController(Get.find(), Get.find()),
        );
      }),
    ),
    GetPage(
      name: AppRoutes.categories,
      page: CategoriesPage.new,
      middlewares: [AuthGuardMiddleware()],
      binding: BindingsBuilder(() {
        Get.lazyPut<CategoryController>(
          () => CategoryController(Get.find(), Get.find()),
        );
      }),
    ),
  ];
}
