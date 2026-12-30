import 'package:albar_mobile/core/network/api_error.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppApiException.fromDio', () {
    test('detects offline connection errors', () {
      final dioErr = DioException(
        requestOptions: RequestOptions(path: '/items'),
        type: DioExceptionType.connectionError,
      );
      final ex = AppApiException.fromDio(dioErr);
      expect(ex.isOffline, isTrue);
      expect(ex.statusCode, isNull);
    });

    test('parses 401 with TENANT_SUSPENDED code', () {
      final dioErr = DioException(
        requestOptions: RequestOptions(path: '/auth/me'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/auth/me'),
          statusCode: 401,
          data: {'error': 'Tenant suspended', 'code': 'TENANT_SUSPENDED'},
        ),
      );
      final ex = AppApiException.fromDio(dioErr);
      expect(ex.isUnauthorized, isTrue);
      expect(ex.code, 'TENANT_SUSPENDED');
      expect(ex.message, 'Tenant suspended');
    });

    test('parses 409 conflict and 403 forbidden', () {
      final conflict = AppApiException.fromDio(
        DioException(
          requestOptions: RequestOptions(path: '/customers/1'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/customers/1'),
            statusCode: 409,
            data: {'error': 'Referenced by sales orders'},
          ),
        ),
      );
      expect(conflict.isConflict, isTrue);
      expect(conflict.message, 'Referenced by sales orders');

      final forbidden = AppApiException.fromDio(
        DioException(
          requestOptions: RequestOptions(path: '/users'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/users'),
            statusCode: 403,
            data: {'error': 'Insufficient permissions'},
          ),
        ),
      );
      expect(forbidden.isForbidden, isTrue);
    });
  });
}
