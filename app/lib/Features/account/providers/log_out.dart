import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/db/local_database.dart';

/// Deletes this user's data from the phone, then signs out.
/// Used by the Account screen and the "Not linked yet" screen.
Future<void> logOut(WidgetRef ref) async {
  // Looked up first: the screen may be gone by the time we need them
  final auth = ref.read(authServiceProvider);
  final activeView = ref.read(activeViewControllerProvider.notifier);

  await wipeLocalData(
    db: ref.read(appDatabaseProvider),
    file: await kitoDatabaseFile(),
    keys: ref.read(dbKeyStoreProvider),
  );
  ref.invalidate(appDatabaseProvider); // next login gets an empty database

  // There is no navigation here: the router notices the change and shows
  // Login by itself.
  await auth.signOut();
  // After signing out, so the screens don't switch first
  await activeView.clear();
}
