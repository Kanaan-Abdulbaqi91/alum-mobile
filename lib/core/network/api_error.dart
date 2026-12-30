import 'package:dio/dio.dart';

/// Typed API exception normalizing Dio errors and backend error payloads
/// across all repositories and providers.
class AppApiException implements Exception {
  final int? statusCode;
  final String? code;
  final String message;
  final bool isOffline;
  final Map<String, dynamic>? details;

  const AppApiException({
    this.statusCode,
    this.code,
    required this.message,
    this.isOffline = false,
    this.details,
  });

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;
  bool get isValidation => statusCode == 400 || statusCode == 422;
  bool get isRateLimited => statusCode == 429;
  bool get isServerError => statusCode != null && statusCode! >= 500;

  factory AppApiException.fromDio(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return const AppApiException(
        message: 'Unable to reach the server. Please check your network connection and try again.',
        isOffline: true,
      );
    }

    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    String? serverMsg;
    String? code;
    Map<String, dynamic>? details;

    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      details = map;
      code = map['code']?.toString();
      serverMsg = map['error']?.toString() ?? map['message']?.toString();
      if (map['issues'] is Map && (map['issues'] as Map)['fieldErrors'] is Map) {
        final fieldErrors = (map['issues'] as Map)['fieldErrors'] as Map;
        final first = fieldErrors.values.firstOrNull;
        if (first is List && first.isNotEmpty) {
          serverMsg = first.first.toString();
        }
      }
    }

    if (statusCode == 401) {
      return AppApiException(
        statusCode: 401,
        code: code,
        message: serverMsg ?? 'Your session has expired. Please sign in again.',
        details: details,
      );
    }

    if (statusCode == 403) {
      return AppApiException(
        statusCode: 403,
        code: code,
        message: serverMsg ?? 'You do not have permission to perform this action.',
        details: details,
      );
    }

    if (statusCode == 409) {
      return AppApiException(
        statusCode: 409,
        code: code,
        message: serverMsg ?? 'This record cannot be modified or deleted because it is in use.',
        details: details,
      );
    }

    if (statusCode == 429) {
      return AppApiException(
        statusCode: 429,
        code: code,
        message: serverMsg ?? 'Too many attempts. Please wait a few minutes and try again.',
        details: details,
      );
    }

    return AppApiException(
      statusCode: statusCode,
      code: code,
      message: serverMsg ?? e.message ?? 'An unexpected error occurred. Please try again.',
      details: details,
    );
  }

  factory AppApiException.fromError(Object error) {
    if (error is AppApiException) return error;
    if (error is DioException) return AppApiException.fromDio(error);
    return AppApiException(message: error.toString());
  }

  @override
  String toString() => 'AppApiException($statusCode, $code): $message';
}
