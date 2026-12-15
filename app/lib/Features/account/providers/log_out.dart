import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/Features/register/providers/pickup_alerts_provider.dart';
import 'package:kito/Features/register/providers/register_providers.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/db/local_database.dart';

final logOutProvider = NotifierProvider<LogOutController, bool>(
  LogOutController.new,
);

/// Deletes this user's data from the phone, then signs out.
/// The state is true while that is running.
class LogOutController extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> logOut() async {
    if (state) return; // already logging out
    state = true;
    try {
      // The hidden Register tab has paused these streams, and the database
      // can't close while a paused stream is still listening to it
      ref.invalidate(todayChildrenProvider);
      ref.invalidate(syncInfoProvider);
      ref.invalidate(pickupAlertsProvider);

      await wipeLocalData(
        db: ref.read(appDatabaseProvider),
        file: await kitoDatabaseFile(),
        keys: ref.read(dbKeyStoreProvider),
      );
      ref.invalidate(appDatabaseProvider); // next login gets an empty database

      // There is no navigation here: the router notices the change and shows
      // Login by itself.
      await ref.read(authServiceProvider).signOut();
      // After signing out, so the screens don't switch first
      await ref.read(activeViewControllerProvider.notifier).clear();
    } finally {
      state = false;
    }
  }
}