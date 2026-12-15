import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/Features/profile_picture/data/picture_storage.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/helpers/ids.dart';

/// The outbox word for "the picture online is not the one on this phone".
const pictureOutboxKind = 'ProfilePicture';

/// How long to wait before trying a failed upload again.
const pictureRetryAfter = Duration(minutes: 1);

final myPictureProvider = AsyncNotifierProvider<MyPicture, Uint8List?>(
  MyPicture.new,
);

/// The signed-in user's picture, or null if they have none.
///
/// A change is saved on the phone first, together with an outbox item, and
/// then uploaded. The picture itself is not in the outbox: it has its own
/// table, because it must stay on the phone after it has been sent.
///
/// This reads the database once instead of watching it. A watched query in a
/// hidden tab is paused, and would stop the database from closing at log out.
class MyPicture extends AsyncNotifier<Uint8List?> {
  Future<void>? _running;
  bool _again = false;
  Timer? _retry;

  @override
  Future<Uint8List?> build() async {
    // Runs again when someone else signs in
    final uid = ref.watch(authStateProvider.select((s) => s.value?.uid));
    if (uid == null) return null;

    // Back in the app: there may be signal now
    final lifecycle = AppLifecycleListener(onResume: uploadWaiting);
    ref.onDispose(() {
      lifecycle.dispose();
      _retry?.cancel();
    });

    try {
      // Taken before the download: after a log out this database is closed,
      // so a late picture cannot be saved into the next user's
      final db = ref.read(appDatabaseProvider);
      final saved = await _saved(db, uid);
      if (await _waiting(db) != null) {
        unawaited(uploadWaiting());
        return saved; // newer than the one online
      }
      if (saved != null) return saved;

      // A new phone, or the first time after logging in
      final online = await ref.read(pictureStorageProvider).download(uid);
      // Chosen while downloading? Then the new one wins
      if (await _waiting(db) != null) return await _saved(db, uid);
      if (online != null) await _save(db, uid, online);
      return online;
    } catch (error) {
      // No picture is not worth an error on the screen
      debugPrint('Could not load the picture: ${error.runtimeType}');
      return null;
    }
  }

  /// Shows and saves [jpeg] straight away, then uploads it.
  Future<void> change(Uint8List jpeg) => _change(jpeg);

  /// Removes the picture from the phone, then from Firebase.
  Future<void> remove() => _change(null);

  Future<void> _change(Uint8List? jpeg) async {
    final db = ref.read(appDatabaseProvider);
    final uid = ref.read(authServiceProvider).currentUser!.uid;

    // Both or neither: a saved picture is never forgotten by the outbox
    await db.transaction(() async {
      if (jpeg == null) {
        await (db.delete(
          db.profilePictures,
        )..where((p) => p.uid.equals(uid))).go();
      } else {
        await _save(db, uid, jpeg);
      }
      // Only the newest change matters. It gets a new id, so an upload that
      // is still busy with the old one can't tick this one off
      await (db.delete(
        db.outboxItems,
      )..where((i) => i.kind.equals(pictureOutboxKind))).go();
      await db
          .into(db.outboxItems)
          .insert(
            OutboxItemsCompanion.insert(
              id: newId(),
              kind: pictureOutboxKind,
              payloadJson: '{}', // the picture is in its own table
              createdAt: DateTime.now().toUtc(),
            ),
          );
    });
    state = AsyncData(jpeg);

    // Not awaited: nobody should wait for the network
    unawaited(uploadWaiting());
  }

  /// Sends the last change, if it is still waiting. Never throws.
  Future<void> uploadWaiting() {
    // Something changed while uploading is picked up by one more round
    _again = true;
    return _running ??= _run().whenComplete(() => _running = null);
  }

  Future<void> _run() async {
    while (_again) {
      _again = false;
      try {
        await _send();
      } catch (error) {
        debugPrint('Picture not sent: ${error.runtimeType}');
        if (!ref.mounted) return;
        _retry?.cancel();
        _retry = Timer(pictureRetryAfter, uploadWaiting);
      }
    }
  }

  Future<void> _send() async {
    final uid = ref.read(authServiceProvider).currentUser?.uid;
    if (uid == null) return;
    final db = ref.read(appDatabaseProvider);
    final storage = ref.read(pictureStorageProvider);

    final item = await _waiting(db);
    if (item == null) return;

    final picture = await _saved(db, uid);
    if (picture == null) {
      await storage.delete(uid); // it was removed
    } else {
      await storage.upload(uid, picture);
    }
    await (db.delete(
      db.outboxItems,
    )..where((i) => i.id.equals(item.id))).go();
  }

  Future<Uint8List?> _saved(AppDatabase db, String uid) async =>
      (await (db.select(
        db.profilePictures,
      )..where((p) => p.uid.equals(uid))).getSingleOrNull())?.bytes;

  Future<void> _save(AppDatabase db, String uid, Uint8List jpeg) => db
      .into(db.profilePictures)
      .insertOnConflictUpdate(
        ProfilePicturesCompanion.insert(uid: uid, bytes: jpeg),
      );

  Future<OutboxItem?> _waiting(AppDatabase db) => (db.select(
    db.outboxItems,
  )..where((i) => i.kind.equals(pictureOutboxKind))).getSingleOrNull();
}
