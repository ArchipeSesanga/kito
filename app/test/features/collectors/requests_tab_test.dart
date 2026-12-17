import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/collectors/data/collector_repository.dart';
import 'package:kito/Features/collectors/data/collector_request.dart';
import 'package:kito/Features/collectors/presentation/providers/collector_requests_provider.dart';
import 'package:kito/Features/collectors/presentation/widgets/collector_request_card.dart';
import 'package:kito/Features/collectors/presentation/widgets/requests_tab.dart';
import 'package:kito/i18n/strings.g.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/screen.dart';

class MockRepository extends Mock implements CollectorRepository {}

void main() {
  late MockRepository repository;

  setUp(() => repository = MockRepository());

  final request = CollectorRequest(
    id: '1',
    parentName: 'Test Parent',
    createdAt: DateTime.utc(2026),
  );

  void returns(List<CollectorRequest> requests) =>
      when(repository.pending).thenAnswer((_) async => requests);

  Future<void> pumpTab(WidgetTester tester) {
    usePhone(tester);
    return tester.pumpWidget(
      ProviderScope(
        overrides: [collectorRepositoryProvider.overrideWithValue(repository)],
        child: TranslationProvider(
          child: const MaterialApp(home: Scaffold(body: RequestsTab())),
        ),
      ),
    );
  }

  testWidgets('shows a spinner while loading', (tester) async {
    final pending = Completer<List<CollectorRequest>>();
    when(repository.pending).thenAnswer((_) => pending.future);

    await pumpTab(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('says when there are no requests', (tester) async {
    returns([]);

    await pumpTab(tester);
    await tester.pumpAndSettle();

    expect(find.text('No requests right now'), findsOneWidget);
  });

  testWidgets('Try again reloads after an error', (tester) async {
    when(repository.pending)
        .thenAnswer((_) async => throw Exception('offline'));
    await pumpTab(tester);
    await tester.pumpAndSettle();
    expect(find.text(genericError), findsOneWidget);

    returns([request]);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.byType(CollectorRequestCard), findsOneWidget);
  });

  testWidgets('Approve sends accept and removes the card', (tester) async {
    returns([request]);
    when(() => repository.accept('1')).thenAnswer((_) async {});
    await pumpTab(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();

    verify(() => repository.accept('1')).called(1);
    expect(find.text('No requests right now'), findsOneWidget);
  });

  testWidgets('Decline shows a spinner until the answer is sent', (
    tester,
  ) async {
    final sending = Completer<void>();
    returns([request]);
    when(() => repository.decline('1')).thenAnswer((_) => sending.future);
    await pumpTab(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Decline'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Decline'), findsNothing); // replaced by the spinner
    expect(find.text('Approve'), findsOneWidget);

    sending.complete();
    await tester.pumpAndSettle();

    expect(find.byType(CollectorRequestCard), findsNothing);
  });

  testWidgets('a failed answer keeps the card and shows the API message', (
    tester,
  ) async {
    final options = RequestOptions();
    returns([request]);
    when(() => repository.accept('1')).thenAnswer(
      (_) async => throw DioException(
        requestOptions: options,
        response: Response<Map<String, dynamic>>(
          requestOptions: options,
          data: {'title': 'You already declined it.'},
        ),
      ),
    );
    await pumpTab(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();

    expect(find.text('You already declined it.'), findsOneWidget);
    expect(find.byType(CollectorRequestCard), findsOneWidget);
  });
}
