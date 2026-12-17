import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/pickup/data/pickup_repository.dart';
import 'package:kito/Features/pickup/domain/pickup_checker.dart';
import 'package:kito/core/helpers/sa_time.dart';

/// The checker, with the public key loaded from the app's assets.
final pickupCheckerProvider = FutureProvider<PickupChecker>((ref) async {
  final records = ref.watch(pickupRepositoryProvider);
  final now = ref.watch(clockProvider);

  String? key;
  try {
    key = await rootBundle.loadString('assets/keys/pickup_public.pem');
  } catch (_) {
    key = null; // no key: every code is refused
  }

  return PickupChecker(records: records, publicKeyPem: key, now: now);
});
