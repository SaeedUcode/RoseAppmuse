import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/services/api_error.dart';

void main() {
  group('ApiError.fromDio', () {
    DioException dioEx({
      DioExceptionType type = DioExceptionType.unknown,
      int? statusCode,
      Object? data,
      Map<String, List<String>>? headers,
    }) {
      final req = RequestOptions(path: '/test');
      final response = statusCode == null
          ? null
          : Response(
              requestOptions: req,
              statusCode: statusCode,
              data: data,
              headers: headers == null ? null : Headers.fromMap(headers),
            );
      return DioException(requestOptions: req, type: type, response: response);
    }

    test('network timeout classified as network, retryable', () {
      final e = ApiError.fromDio(
        dioEx(type: DioExceptionType.connectionTimeout),
      );
      expect(e.kind, ApiErrorKind.network);
      expect(e.isRetryable, isTrue);
      expect(e.userMessage, isNotEmpty);
    });

    test('401 classified as auth, not retryable', () {
      final e = ApiError.fromDio(
        dioEx(type: DioExceptionType.badResponse, statusCode: 401),
      );
      expect(e.kind, ApiErrorKind.auth);
      expect(e.isRetryable, isFalse);
      expect(e.statusCode, 401);
      expect(e.userMessage, isNotEmpty);
    });

    test('404 classified as notFound', () {
      final e = ApiError.fromDio(
        dioEx(
          type: DioExceptionType.badResponse,
          statusCode: 404,
          data: {'error': 'List not found'},
        ),
      );
      expect(e.kind, ApiErrorKind.notFound);
      expect(e.userMessage, 'List not found');
    });

    test('422 validation extracts field errors', () {
      final e = ApiError.fromDio(
        dioEx(
          type: DioExceptionType.badResponse,
          statusCode: 422,
          data: {
            'error': 'Invalid data',
            'fields': {'email': 'Invalid email', 'password': 'Too short'},
          },
        ),
      );
      expect(e.kind, ApiErrorKind.validation);
      expect(e.fieldErrors, isNotNull);
      expect(e.fieldErrors!['email'], 'Invalid email');
      expect(e.fieldErrors!['password'], 'Too short');
    });

    test('500 classified as server, retryable', () {
      final e = ApiError.fromDio(
        dioEx(type: DioExceptionType.badResponse, statusCode: 500),
      );
      expect(e.kind, ApiErrorKind.server);
      expect(e.isRetryable, isTrue);
    });

    test('x-request-id is captured when present', () {
      final e = ApiError.fromDio(
        dioEx(
          type: DioExceptionType.badResponse,
          statusCode: 500,
          headers: {
            'x-request-id': ['req-abc123'],
          },
        ),
      );
      expect(e.requestId, 'req-abc123');
    });

    test('fromException passes ApiError through unchanged', () {
      const original = ApiError(
        kind: ApiErrorKind.auth,
        userMessage: 'Already classified',
      );
      final result = ApiError.fromException(original);
      expect(identical(result, original), isTrue);
    });
  });
}
