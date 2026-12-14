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
});
