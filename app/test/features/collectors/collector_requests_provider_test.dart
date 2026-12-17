import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/collectors/data/collector_repository.dart';
import 'package:kito/Features/collectors/data/collector_request.dart';
import 'package:kito/Features/collectors/presentation/providers/collector_requests_provider.dart';
import 'package:kito/i18n/strings.g.dart';
import 'package:mocktail/mocktail.dart';

class MockRepository extends Mock implements CollectorRepository {}

void main() {
  late MockRepository repository;
  late ProviderContainer container;

  setUp(() async {
    repository = MockRepository();
    when(repository.pending).thenAnswer(
      (_) async => [
        CollectorRequest(
          id: '1',
          parentName: 'Test Parent',
          createdAt: DateTime.utc(2026),
        ),
      ],
    );
    container = ProviderContainer(
      overrides: [collectorRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    // Keeps the provider alive during the test, like a screen would.
    container.listen(collectorRequestsProvider, (_, _) {});
    await container.read(collectorRequestsProvider.future);
  });

  List<CollectorRequest> requests() =>
      container.read(collectorRequestsProvider).requireValue;

  test('accept removes the request from the list', () async {
    when(() => repository.accept('1')).thenAnswer((_) async {});

    final error = await container
        .read(collectorRequestsProvider.notifier)
        .accept('1');

    expect(error, isNull);
    expect(requests(), isEmpty);
  });

  test('an API error keeps the request and says why', () async {
    final options = RequestOptions();
    when(() => repository.accept('1')).thenThrow(
      DioException(
        requestOptions: options,
        response: Response<Map<String, dynamic>>(
          requestOptions: options,
          statusCode: 409,
          data: {'title': 'You already declined it.'},
        ),
      ),
    );

    final error = await container
        .read(collectorRequestsProvider.notifier)
        .accept('1');

    expect(error, t.collectors.alreadyAnswered);
    expect(requests().single.isBusy, isFalse);
  });
}
