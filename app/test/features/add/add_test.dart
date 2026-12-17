import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/add/presentation/views/add.dart';
import 'package:kito/Features/add/presentation/widgets/delegate_tile.dart';
import 'package:kito/Features/add/providers/my_delegates_provider.dart';
import 'package:kito/core/widgets/auth_text_field.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';
import 'package:kito/i18n/strings.g.dart';

import '../../helpers/screen.dart';

void main() {
  late List<MyCollector> saved; // what the API has
  late List<Object?> sent; // the invites it was given
  late int status; // how it answers a search and an invite

  setUp(() {
    saved = [];
    sent = [];
    status = 200;
  });

  /// Stands in for the API's search and POST /collectors. It only knows Myrsa.
  Dio fakeApi() => Dio()
    ..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final body = jsonDecode(options.data as String) as Map;
          final isLookup = options.path.endsWith('/lookup');
          if (!isLookup) sent.add(body);
          final found = body['query'] == 'myrsa';
          final response = Response<dynamic>(
            requestOptions: options,
            statusCode: status,
            data: isLookup
                ? <String, Object?>{
                    'found': found,
                    'displayName': found ? 'Myrsa Test' : null,
                    'appId': found ? 'myrsa' : null,
                  }
                : <String, Object?>{
                    'id': 'c1',
                    'firstName': 'Myrsa',
                    'lastName': 'Test',
                    'status': 'Pending',
                  },
          );
          if (status != 200) {
            handler.reject(
              DioException.badResponse(
                statusCode: status,
                requestOptions: options,
                response: response,
              ),
            );
            return;
          }
          if (isLookup) {
            handler.resolve(response);
            return;
          }
          saved.add(
            const MyCollector(
              id: 'c1',
              firstName: 'Myrsa',
              lastName: 'Test',
              status: 'Pending',
            ),
          );
          handler.resolve(response);
        },
      ),
    );

  Future<void> pumpAdd(WidgetTester tester) async {
    await pumpScreen(
      tester,
      ProviderScope(
        overrides: [
          dioProvider.overrideWithValue(fakeApi()),
          myDelegatesProvider.overrideWith((ref) async => [...saved]),
        ],
        child: const Add(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String hint, String text) =>
      tester.enterText(find.widgetWithText(AuthTextField, hint), text);

  testWidgets('is in French when the app is', (tester) async {
    LocaleSettings.setLocaleSync(AppLocale.fr);
    await pumpAdd(tester);

    expect(find.text('Ajouter un délégué'), findsOneWidget);
    expect(find.text('Add a delegate'), findsNothing);
  });

  testWidgets('says when there are no delegates', (tester) async {
    await pumpAdd(tester);

    expect(find.byType(KitoAppBar), findsOneWidget);
    expect(find.text('No delegates yet'), findsOneWidget);
  });

  testWidgets('an invite is sent, then shows as waiting until accepted', (
    tester,
  ) async {
    await pumpAdd(tester);

    await type(tester, 'App ID or email', ' myrsa ');
    await tapText(tester, 'Find');
    expect(find.text('@myrsa'), findsOneWidget);
    expect(sent, isEmpty); // searching invites nobody
    await tapText(tester, 'Send invite');

    expect(sent, [
      {
        'appIdOrEmail': 'myrsa',
        'firstName': null,
        'lastName': null,
        'email': null,
      },
    ]);
    expect(find.text('Myrsa Test'), findsOneWidget);
    expect(find.text('Waiting for their answer'), findsOneWidget);

    // They accept on their own phone
    saved = [
      const MyCollector(
        id: 'c1',
        firstName: 'Myrsa',
        lastName: 'Test',
        status: 'Accepted',
      ),
    ];
    await tester.pump(delegatesRefreshWhileWaiting);
    await tester.pumpAndSettle();

    expect(find.text('Accepted'), findsOneWidget);
  });

  testWidgets('an unknown person is explained and the text is kept', (
    tester,
  ) async {
    await pumpAdd(tester);

    await type(tester, 'App ID or email', 'nobody');
    await tapText(tester, 'Find');

    expect(find.textContaining('No Kito user found'), findsOneWidget);
    expect(find.text('nobody'), findsOneWidget);
    expect(find.byType(DelegateTile), findsNothing);
  });

  testWidgets('too many searches are explained', (tester) async {
    status = 429;
    await pumpAdd(tester);

    await type(tester, 'App ID or email', 'myrsa');
    await tapText(tester, 'Find');

    expect(find.text(t.common.tooManyTries), findsOneWidget);
    expect(find.text('Send invite'), findsNothing);
  });

  testWidgets('an empty invite is not sent', (tester) async {
    await pumpAdd(tester);

    await tapText(tester, 'Find');

    expect(find.text('Enter their App ID or email.'), findsOneWidget);
    expect(sent, isEmpty);
  });
}
