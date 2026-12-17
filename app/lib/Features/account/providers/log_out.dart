import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/Features/profile_picture/providers/my_picture_provider.dart';
import 'package:kito/core/outbox/outbox_uploader.dart';
import 'package:kito/Features/register/providers/pickup_alerts_provider.dart';
import 'package:kito/Features/register/providers/register_providers.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/db/local_database.dart';
import 'package:kito/core/outbox/outbox_items.dart';

/// How long logging out waits for the last uploads.
const uploadBeforeLogOut = Duration(seconds: 15);

final logOutProvider = NotifierProvider<LogOutController, bool>(
  LogOutController.new,
);

/// Deletes this user's data from the phone, then signs out.
/// The state is true while that is running.
class LogOutController extends Notifier<bool> {
  @override
  bool build() => false;

  /// Uploads what is still waiting first. If some of it can't be sent,
  /// nothing is deleted and the user stays signed in: the answer is how many
  /// children it is about, so the screen can warn. 0 means there is nothing to
  /// warn about. [discardUnsent] logs out anyway and loses it.
  Future<int> logOut({bool discardUnsent = false}) async {
    if (state) return 0; // already logging out
    state = true;
    try {
      if (!discardUnsent) {
        final unsent = await _uploadWaiting();
        if (unsent > 0) return unsent;
      }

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
      return 0;
    } finally {
      state = false;
    }
  }

  /// Tries to empty the outbox. Returns how many children still have
  /// something in it.
  Future<int> _uploadWaiting() async {
    try {
      await _uploadPicture();
      if (await _childrenWaiting() == 0) return 0;
      // Not forever: on a slow connection, warn instead
      await ref
          .read(outboxUploaderProvider)
          .uploadPending()
          .timeout(uploadBeforeLogOut, onTimeout: () {});
      return await _childrenWaiting();
    } catch (error) {
      // A database that can't be read must not keep someone signed in
      debugPrint('Could not check the outbox: ${error.runtimeType}');
      return 0;
    }
  }

  /// One last try. A picture that can't be sent is not worth a warning: the
  /// user still has the photo.
  Future<void> _uploadPicture() async {
    final db = ref.read(appDatabaseProvider);
    final waiting = await (db.select(
      db.outboxItems,
    )..where((i) => i.kind.equals(OutboxKind.profilePicture))).get();
    if (waiting.isEmpty) return;
    await ref
        .read(myPictureProvider.notifier)
        .uploadWaiting()
        .timeout(uploadBeforeLogOut, onTimeout: () {});
  }

  // Children, not items: one pickup puts two items in the outbox
  Future<int> _childrenWaiting() async {
    final db = ref.read(appDatabaseProvider);
    final items = await (db.select(
      db.outboxItems,
    )..where((i) => i.kind.isNotValue(OutboxKind.profilePicture))).get();
    return {for (final item in items) item.childId}.length;
  }
}
