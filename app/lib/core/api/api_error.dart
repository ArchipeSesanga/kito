import 'package:dio/dio.dart';
import 'package:kito/i18n/strings.g.dart';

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

/// The API's own explanation, in English, or null if it gave none.
String? apiDetail(Object? error) {
  final data = error is DioException ? error.response?.data : null;
  final detail = data is Map ? data['detail'] : null;
  return detail is String ? detail : null;
}

/// What to tell the user about a failed call, in their language. The status
/// decides: [messages] has the ones this screen can explain. The API's own
/// text is English, so it is only used when nothing else fits.
String apiErrorText(
  Object error, {
  Map<int, String> messages = const {},
  required String fallback,
}) {
  if (isNoSignal(error)) return t.common.noConnection;
  final status = apiStatus(error);
  return messages[status] ??
      switch (status) {
        401 => t.common.logInAgain,
        429 => t.common.tooManyTries,
        _ => apiDetail(error) ?? fallback,
      };
}
