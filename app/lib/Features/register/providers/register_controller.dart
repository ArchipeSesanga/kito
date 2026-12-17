import 'package:kito/Features/register/data/register_repository.dart';
import 'package:kito/core/db/day_status.dart';
import 'package:kito/core/helpers/device_id.dart';
import 'package:kito/core/helpers/ids.dart';
import 'package:kito/core/helpers/sa_time.dart';
import 'package:kito/core/outbox/outbox_uploader.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'register_controller.g.dart';

/// Records arrivals and departures.
/// Each tap updates the child on the phone AND adds an outbox item,
/// in one transaction, then tries to upload.
@Riverpod(keepAlive: true)
class RegisterController extends _$RegisterController {
  @override
  void build() {}

  Future<void> checkIn(String childId) =>
      _record(childId, type: 'CheckIn', newStatus: DayStatus.isIn);

  Future<void> checkOut(String childId) =>
      _record(childId, type: 'CheckOut', newStatus: DayStatus.goneHome);

  Future<void> _record(
    String childId, {
    required String type, // what the API expects: CheckIn / CheckOut
    required String newStatus, // what the phone shows: In / GoneHome
  }) async {
    final repository = ref.read(registerRepositoryProvider);
    final deviceId = await ref.read(deviceIdProvider.future);
    final now = ref.read(clockProvider)().toUtc();
    final id = newId(); // made on the phone, so a retried upload is saved once

    await repository.record(
      id: id,
      childId: childId,
      type: type,
      newStatus: newStatus,
      at: now,
      deviceId: deviceId,
    );

    // Try to upload now. If there's no signal, it stays in the outbox for later.
    // Not awaited on purpose: the teacher shouldn't wait for the network.
    ref.read(outboxUploaderProvider).uploadPending();
  }
}
