import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/account/presentation/views/complete_profile.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/auth/presentation/views/login.dart';
import 'package:kito/core/widgets/auth_text_field.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/Features/home/presentation/views/home.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/core/kito_app.dart';
import 'package:kito/i18n/strings.g.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_auth.dart';
import '../../helpers/fake_view.dart';
import '../../helpers/screen.dart';

void main() {
  late FakeAuthServices auth;
  late bool hasProfile;
  late List<Object?> saved; // the profiles sent to the API
  String? refusal; // what the API answers instead of saving

  setUp(() {
    auth = FakeAuthServices();
    hasProfile = false;
    saved = [];
    refusal = null;
    when(() => auth.signInWithGoogle()).thenAnswer((_) async {
      auth.setSignedIn(true);
      return null;
    });
  });

  /// Behaves like /me: 404 until a profile has been saved.
  Dio fakeApi() => Dio()
    ..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          void fail(int status, Object? data) => handler.reject(
            DioException(
              requestOptions: options,
              response: Response(
                requestOptions: options,
                statusCode: status,
                data: data,
              ),
            ),
          );
          // Home also asks for lists, which are empty here
          if (!options.path.endsWith('/me')) {
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: <Object?>[],
              ),
            );
          }
          if (options.method == 'POST') {
            if (refusal != null) return fail(409, {'detail': refusal});
            saved.add(jsonDecode(options.data as String));
            hasProfile = true;
          }
          if (!hasProfile) return fail(404, null);
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: <String, Object?>{
                'id': '1',
                'displayName': 'Thandi Nkosi',
                'appId': 'thandi1',
                'memberships': <Object?>[],
                'children': <Object?>[],
                'collectors': <Object?>[],
              },
            ),
          );
        },
      ),
    );

  Future<void> pumpApp(WidgetTester tester) async {
    usePhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
          activeViewStoreProvider.overrideWithValue(FakeViewStore()),
          dioProvider.overrideWithValue(fakeApi()),
        ],
        child: TranslationProvider(
          child: const KitoApp(baseUrl: 'http://test'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapGoogle(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.enterText(
      find.widgetWithText(AuthTextField, 'Full name'),
      ' Thandi Nkosi ',
    );
    await tester.enterText(
      find.widgetWithText(AuthTextField, 'App ID (e.g. thandi1)'),
      'thandi1',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  testWidgets('a new Google user finishes their profile, then moves on', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapGoogle(tester);
    expect(find.byType(CompleteProfile), findsOneWidget);

    await save(tester);

    expect(saved, [
      {'displayName': 'Thandi Nkosi', 'appId': 'thandi1'},
    ]);
    expect(find.byType(Home), findsOneWidget);
  });

  testWidgets('a Google user with a profile is not asked again', (
    tester,
  ) async {
    hasProfile = true;
    await pumpApp(tester);
    await tapGoogle(tester);

    expect(find.byType(CompleteProfile), findsNothing);
    expect(find.byType(Home), findsOneWidget);
  });

  testWidgets('a taken App ID shows the reason and can be changed', (
    tester,
  ) async {
    refusal = 'Choose a different App ID.';
    await pumpApp(tester);
    await tapGoogle(tester);
    await save(tester);

    expect(find.text('Choose a different App ID.'), findsOneWidget);
    expect(find.byType(CompleteProfile), findsOneWidget);

    refusal = null;
    await save(tester);
    expect(find.byType(Home), findsOneWidget);
  });

  testWidgets('the profile screen stays away while Sign up is saving', (
    tester,
  ) async {
    await pumpApp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(KitoApp)),
    );
    container.read(signingUpProvider.notifier).set(true);
    auth.setSignedIn(true);
    await tester.pump();
    await tester.pump();
    expect(find.byType(CompleteProfile), findsNothing);

    container.read(signingUpProvider.notifier).set(false);
    await tester.pumpAndSettle();
    expect(find.byType(CompleteProfile), findsOneWidget);
  });

  testWidgets('closing the Google picker stays on Login', (tester) async {
    when(() => auth.signInWithGoogle()).thenAnswer((_) async => null);
    await pumpApp(tester);
    await tapGoogle(tester);

    expect(find.byType(Login), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('the button waits, then shows an error', (tester) async {
    final waiting = Completer<UserCredential?>();
    when(() => auth.signInWithGoogle()).thenAnswer((_) => waiting.future);
    await pumpApp(tester);
    await tapGoogle(tester);

    await tester.tap(find.text('Continue with Google'));
    verify(() => auth.signInWithGoogle()).called(1); // not twice

    waiting.completeError(Exception('Could not sign in with Google.'));
    await tester.pumpAndSettle();
    expect(find.text('Could not sign in with Google.'), findsOneWidget);
  });
}
