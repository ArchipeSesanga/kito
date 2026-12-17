import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/account/data/profile_repository.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/Features/auth/providers/sign_up_controller.dart';
import 'package:kito/i18n/strings.g.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_auth.dart';

class _MockProfiles extends Mock implements ProfileRepository {}

class _MockCredential extends Mock implements UserCredential {}

class _MockUser extends Mock implements User {}

void main() {
  late FakeAuthServices auth;
  late _MockProfiles profiles;
  late _MockUser login; // the one Firebase just made
  late ProviderContainer container;

  setUp(() {
    auth = FakeAuthServices();
    profiles = _MockProfiles();
    login = _MockUser();
    final credential = _MockCredential();
    when(() => credential.user).thenReturn(login);
    when(login.delete).thenAnswer((_) async {});
    when(() => auth.signUpWithEmail(any(), any()))
        .thenAnswer((_) async => credential);
    container = ProviderContainer.test(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(profiles),
      ],
    );
  });

  void whenSaving(Future<void> Function() answer) => when(
    () => profiles.save(
      displayName: any(named: 'displayName'),
      appId: any(named: 'appId'),
    ),
  ).thenAnswer((_) => answer());

  /// The API's answer when it doesn't save the profile. No status: no signal.
  DioException refusal([int? status, Object? data]) {
    final request = RequestOptions(path: '/api/v1/me');
    return DioException(
      requestOptions: request,
      response: status == null
          ? null
          : Response(requestOptions: request, statusCode: status, data: data),
    );
  }

  Future<String?> signUp() => container
      .read(signUpControllerProvider)
      .signUp(
        email: 'parent@example.com',
        password: 'secret123',
        displayName: 'Thandi Nkosi',
        appId: 'thandi1',
      );

  test('saves the profile, and says so while it is busy', () async {
    bool? busy;
    whenSaving(() async => busy = container.read(signingUpProvider));

    expect(await signUp(), isNull);

    expect(busy, isTrue);
    expect(container.read(signingUpProvider), isFalse);
    verify(() => profiles.save(displayName: 'Thandi Nkosi', appId: 'thandi1'))
        .called(1);
    verifyNever(login.delete);
  });

  for (final status in [400, 409]) {
    test('a profile refused with $status removes the login again', () async {
      whenSaving(
        () async => throw refusal(status, {'detail': 'That App ID is taken.'}),
      );

      expect(
        await signUp(),
        status == 400 ? t.auth.profileInvalid : t.auth.profileTaken,
      );

      verify(login.delete).called(1);
      expect(container.read(signingUpProvider), isFalse);
    });
  }

  for (final (name, error) in [
    ('no signal', refusal()),
    ('a server error', refusal(500)),
  ]) {
    test('$name keeps the login, so the profile can be added later', () async {
      whenSaving(() async => throw error);

      expect(await signUp(), contains('your profile was not saved'));

      verifyNever(login.delete);
      expect(container.read(signingUpProvider), isFalse);
    });
  }

  test('without a login no profile is sent', () async {
    when(() => auth.signUpWithEmail(any(), any()))
        .thenAnswer((_) async => throw Exception('This email is taken.'));

    expect(await signUp(), 'This email is taken.');

    verifyNever(
      () => profiles.save(
        displayName: any(named: 'displayName'),
        appId: any(named: 'appId'),
      ),
    );
    expect(container.read(signingUpProvider), isFalse);
  });
}
