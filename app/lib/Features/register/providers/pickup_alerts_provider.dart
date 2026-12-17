import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/register/data/register_repository.dart';
import 'package:kito/core/db/app_database.dart';

// Written by hand: Riverpod's code generator cannot read the row types that
// Drift generates.

/// Pickups the API flagged, newest first. Updates by itself.
final pickupAlertsProvider = StreamProvider.autoDispose<List<PickupAlert>>((
  ref,
) {
  return ref.watch(registerRepositoryProvider).watchAlerts();
});
