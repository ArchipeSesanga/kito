import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/api/api_client.dart';

final myPickupCodesProvider =
    FutureProvider.autoDispose<List<MyPickupCode>>((ref) async {
  final user = await ref.watch(authStateProvider.future); // reloads per user
  if (user == null) return [];
  return ApiClient(ref.watch(dioProvider)).pickupCodes.getApiV1PickupCodesMine();
});