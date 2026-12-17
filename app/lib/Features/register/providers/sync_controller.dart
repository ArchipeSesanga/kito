import 'package:flutter/foundation.dart';
import 'package:kito/Features/register/data/sync_repository.dart';
import 'package:kito/core/helpers/sa_time.dart';
import 'package:kito/core/outbox/outbox_uploader.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sync_controller.g.dart';

/// Downloads a centre into the local database.
/// The state is true when the last attempt failed.
@Riverpod(keepAlive: true)
class SyncController extends _$SyncController {
  Future<void>? _running;

  @override
  bool build() => false;

  /// Never throws. Calling it while a sync is running waits for that one.
  Future<void> sync(String centreId) =>
      _running ??= _sync(centreId).whenComplete(() => _running = null);

  Future<void> _sync(String centreId) async {
    // Taken before the download, with its database: after a log out that one
    // is closed, so a late answer cannot be written into the next one
    final repository = ref.read(syncRepositoryProvider);
    final now = ref.read(clockProvider);

    // Send what is waiting first, so the download already includes it
    await ref.read(outboxUploaderProvider).uploadPending();

    try {
      final data = await repository.download(centreId);
      await repository.save(centreId, data, syncedAt: now());
      state = false;
    } catch (error) {
      // The type only: the message could hold children's details
      debugPrint('Sync failed for centre $centreId: ${error.runtimeType}');
      state = true;
    }
  }
}
