import 'package:assignment_flutter/core/errors/api_error_handler.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiErrorHandler', () {
    test('uses ProblemDetails detail and status code', () {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/api/Categories'),
        response: Response<dynamic>(
          requestOptions: RequestOptions(path: '/api/Categories'),
          statusCode: 404,
          data: {
            'title': 'Not Found',
            'detail': 'The category was not found.',
            'status': 404,
          },
        ),
      );

      final result = ApiErrorHandler.fromDio(exception);

      expect(result.message, 'The category was not found.');
      expect(result.statusCode, 404);
    });

    test('uses the first Identity validation error', () {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/api/auth/register'),
        response: Response<dynamic>(
          requestOptions: RequestOptions(path: '/api/auth/register'),
          statusCode: 400,
          data: [
            {
              'code': 'DuplicateUserName',
              'description': 'That email is already registered.',
            },
          ],
        ),
      );

      final result = ApiErrorHandler.fromDio(exception);

      expect(result.message, 'That email is already registered.');
      expect(result.statusCode, 400);
    });

    test('provides a useful message for connection failures', () {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/api/Categories'),
        type: DioExceptionType.connectionError,
      );

      expect(
        ApiErrorHandler.fromDio(exception).message,
        'تعذر الاتصال بالخادم. تحقق من اتصال الإنترنت.',
      );
    });
  });
}
