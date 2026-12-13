import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'api_client.g.dart';

/// Where the API lives. main.dart sets this for each flavor.
@Riverpod(keepAlive: true)
String apiBaseUrl(Ref ref) => throw UnimplementedError('Set in main.dart');

/// The one HTTP client the app uses.
@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  // TODO: add the Firebase token to every request once sign-in exists.
  // Until then the API answers 401.
  return Dio(
    BaseOptions(
      baseUrl: ref.watch(apiBaseUrlProvider),
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
}
