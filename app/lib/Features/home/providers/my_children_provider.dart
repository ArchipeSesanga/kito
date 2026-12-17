import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/account/data/profile_repository.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/api/generated/api_client.dart';

/// My children, with the times they arrived and left today.
/// Separate from meProvider, because the router reacts each time that one
/// loads, and this one loads every 30 seconds.
final myChildrenProvider = FutureProvider.autoDispose<List<MyChild>>((
  ref,
) async {
  final user = await ref.watch(authStateProvider.future); // reloads per user
  if (user == null) return [];
  final me = await ref.watch(profileRepositoryProvider).me();
  return me.children;
});
