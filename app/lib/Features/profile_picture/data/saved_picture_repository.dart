import 'package:drift/drift.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/helpers/ids.dart';
import 'package:kito/core/outbox/outbox_items.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'saved_picture_repository.g.dart';

/// The user's own picture on this phone, and whether it still has to be sent.
/// The one online is in picture_storage.dart.
class SavedPictureRepository {
  const new(this._db);

  final AppDatabase _db;

  Future<Uint8List?> read(String uid) async => (await (_db.select(
    _db.profilePictures,
  )..where((p) => p.uid.equals(uid))).getSingleOrNull())?.bytes;

  /// Saves a picture that is already online, so there is nothing to send.
  Future<void> save(String uid, Uint8List jpeg) => _db
      .into(_db.profilePictures)
      .insertOnConflictUpdate(
        ProfilePicturesCompanion.insert(uid: uid, bytes: jpeg),
      );

  /// Saves the user's new picture, or removes it if [jpeg] is null, and puts
  /// the change in the outbox.
  Future<void> change(String uid, Uint8List? jpeg) =>
      // Both or neither: a saved picture is never forgotten by the outbox
      _db.transaction(() async {
        if (jpeg == null) {
          await (_db.delete(
            _db.profilePictures,
          )..where((p) => p.uid.equals(uid))).go();
        } else {
          await save(uid, jpeg);
        }
        // Only the newest change matters. It gets a new id, so an upload that
        // is still busy with the old one can't tick this one off
        await (_db.delete(
          _db.outboxItems,
        )..where((i) => i.kind.equals(OutboxKind.profilePicture))).go();
        await _db
            .into(_db.outboxItems)
            .insert(
              OutboxItemsCompanion.insert(
                id: newId(),
                kind: OutboxKind.profilePicture,
                payloadJson: '{}', // the picture is in its own table
                createdAt: DateTime.now().toUtc(),
              ),
            );
      });

  /// The id of the change still waiting to be sent, or null if there is none.
  Future<String?> waitingId() async =>
      (await (_db.select(_db.outboxItems)
                ..where((i) => i.kind.equals(OutboxKind.profilePicture)))
              .getSingleOrNull())
          ?.id;

  Future<void> markSent(String id) =>
      (_db.delete(_db.outboxItems)..where((i) => i.id.equals(id))).go();
}

@Riverpod(keepAlive: true)
SavedPictureRepository savedPictureRepository(Ref ref) =>
    SavedPictureRepository(ref.watch(appDatabaseProvider));
