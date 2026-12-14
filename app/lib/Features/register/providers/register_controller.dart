import 'package:drift/drift.dart';
import 'package:kito/Features/register/providers/register_providers.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/sa_time.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'register_controller.g.dart';

/// Records arrivals and departures.
@Riverpod(keepAlive: true)
class RegisterController extends _$RegisterController {
  @override
  void build() {}

  Future<void> checkIn(String childId) => _record(childId, DayStatus.isIn);

  Future<void> checkOut(String childId) => _record(childId, DayStatus.goneHome);

  Future<void> _record(String childId, String status) {
    final db = ref.read(appDatabaseProvider);
    final now = ref.read(clockProvider)();

    return db.transaction(() async {
      await (db.update(db.children)..where((c) => c.id.equals(childId))).write(
        ChildrenCompanion(todayStatus: Value(status), lastEventAt: Value(now)),
      );
      // TODO(outbox): add an OutboxItems row for this event here, in the same
      // transaction, so it is uploaded later. Nothing is sent to the API yet.
    });
  }
}
