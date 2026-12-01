import 'package:dio/dio.dart';

import 'api_exception.dart';

abstract final class ApiErrorHandler {
  static ApiException fromDio(DioException exception) {
    final response = exception.response;
    final message =
        _messageFromBody(response?.data) ?? _fallbackMessage(exception.type);

    return ApiException(message, statusCode: response?.statusCode);
  }

  static String? _messageFromBody(Object? body) {
    if (body is Map) {
      final detail = body['detail'];
      if (detail is String && detail.trim().isNotEmpty) {
        return detail;
      }

      final title = body['title'];
      if (title is String && title.trim().isNotEmpty) {
        return title;
      }

      final message = body['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message;
      }

      final errors = body['errors'];
      if (errors is Map) {
        for (final value in errors.values) {
          if (value is List && value.isNotEmpty) {
            return value.first.toString();
          }
          if (value is String && value.trim().isNotEmpty) {
            return value;
          }
        }
      }
    }

    if (body is List && body.isNotEmpty) {
      final first = body.first;
      if (first is Map && first['description'] is String) {
        return first['description'] as String;
      }
    }

    return null;
  }

  static String _fallbackMessage(DioExceptionType type) => switch (type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout =>
      'انتهت مهلة الاتصال بالخادم. حاول مرة أخرى.',
    DioExceptionType.connectionError =>
      'تعذر الاتصال بالخادم. تحقق من اتصال الإنترنت.',
    DioExceptionType.cancel => 'تم إلغاء الطلب.',
    _ => 'حدث خطأ أثناء التواصل مع الخادم.',
  };
}
