import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/pickup/data/pickup_repository.dart';
import 'package:kito/core/helpers/device_id.dart';
import 'package:kito/core/helpers/sa_time.dart';
import 'package:kito/core/outbox/outbox_uploader.dart';

final releaseControllerProvider = Provider<ReleaseController>(
  ReleaseController.new,
);

/// Records that a child was handed over with a pickup code. Saved on the phone
/// first, so it works without signal, and uploaded from the outbox.
class ReleaseController {
  ReleaseController(this._ref);

  final Ref _ref;

  /// False if this code was already used on this phone.
  Future<bool> confirm({
    required String codeId,
    required String childId,
    required bool idChecked,
  }) async {
    final repository = _ref.read(pickupRepositoryProvider);
    final deviceId = await _ref.read(deviceIdProvider.future);
    final now = _ref.read(clockProvider)().toUtc();

    final saved = await repository.release(
      codeId: codeId,
      childId: childId,
      idChecked: idChecked,
      at: now,
      deviceId: deviceId,
    );
    if (!saved) return false;

    // Not awaited: the teacher shouldn't wait for the network
    _ref.read(outboxUploaderProvider).uploadPending();
    return true;
  }
}
