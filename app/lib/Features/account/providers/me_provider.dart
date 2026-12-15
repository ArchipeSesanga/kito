import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/api/api_client.dart';

/// The signed-in user's profile, or null when signed out.
final meProvider = FutureProvider<MeResponse?>((ref) async {
  // Loads again when someone else signs in
  final user = await ref.watch(authStateProvider.future);
  if (user == null) return null;
  return ApiClient(ref.watch(dioProvider)).me.getApiV1Me();
}, retry: _retry);

// Asking again doesn't help when there is no profile. Other errors, like no
// signal, are retried as usual.
Duration? _retry(int count, Object error) =>
    isMissingProfile(error) ? null : ProviderContainer.defaultRetry(count, error);

/// True when the API says this login has no Kito profile yet. That happens the
/// first time someone continues with Google.
bool isMissingProfile(Object? error) =>
    error is DioException && error.response?.statusCode == 404;

/// True while the Sign up screen is saving the profile, so the router doesn't
/// ask for the same details again.
final signingUpProvider = NotifierProvider<SigningUp, bool>(SigningUp.new);

class SigningUp extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}
