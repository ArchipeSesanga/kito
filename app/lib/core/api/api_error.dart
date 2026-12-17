import 'package:dio/dio.dart';

// Reads what went wrong in a failed API call, so the screens don't each do it
// their own way.

/// What a failed API call throws. The name lets screens catch it without
/// knowing about Dio.
typedef ApiError = DioException;

/// True when the call failed because the phone could not reach the API,
/// rather than because the API said no.
bool isNoSignal(Object error) =>
    error is DioException &&
    switch (error.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => true,
      // No answer at all, for example the network is off
      DioExceptionType.unknown => error.response == null,
      _ => false,
    };

/// The HTTP status the API answered with, or null if it didn't answer.
int? apiStatus(Object? error) =>
    error is DioException ? error.response?.statusCode : null;

/// The API's own explanation, written for the user, or null if it gave none.
String? apiDetail(Object? error) {
  final data = error is DioException ? error.response?.data : null;
  final detail = data is Map ? data['detail'] : null;
  return detail is String ? detail : null;
}
