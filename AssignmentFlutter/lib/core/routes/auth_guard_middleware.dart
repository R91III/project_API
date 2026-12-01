import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app_routes.dart';
import '../storage/token_storage_service.dart';

class AuthGuardMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final tokenStorage = Get.find<TokenStorageService>();
    if (tokenStorage.hasSession) {
      return null;
    }

    return const RouteSettings(name: AppRoutes.login);
  }
}
