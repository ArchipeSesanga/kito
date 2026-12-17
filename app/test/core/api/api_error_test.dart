import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/core/api/api_error.dart';

void main() {
  final request = RequestOptions(path: '/x');

  DioException answer(int status, Object? data) => DioException.badResponse(
    statusCode: status,
    requestOptions: request,
    response: Response<Object?>(
      requestOptions: request,
      statusCode: status,
      data: data,
    ),
  );

  test('reads the status and explanation the API gave', () {
    final error = answer(409, {'detail': 'That App ID is taken.'});

    expect(apiStatus(error), 409);
    expect(apiDetail(error), 'That App ID is taken.');
    expect(isNoSignal(error), isFalse);
  });

  test('has no explanation when the API gave none', () {
    expect(apiDetail(answer(400, <String, Object?>{})), isNull);
    expect(apiDetail(answer(502, '<html>')), isNull);
    expect(apiDetail(StateError('other')), isNull);
  });

  test('knows when there was no signal', () {
    final error = DioException.connectionError(
      requestOptions: request,
      reason: 'offline',
    );

    expect(isNoSignal(error), isTrue);
    expect(apiStatus(error), isNull);
  });
}
