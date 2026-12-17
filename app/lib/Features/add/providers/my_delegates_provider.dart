import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/add/data/delegate_repository.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/api/generated/api_client.dart';

/// The people on my list, from GET /collectors.
final myDelegatesProvider = FutureProvider.autoDispose<List<MyCollector>>((
  ref,
) async {
  final user = await ref.watch(authStateProvider.future); // reloads per user
  if (user == null) return [];
  return ref.watch(delegateRepositoryProvider).mine();
});
