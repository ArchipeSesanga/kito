import 'package:drift/drift.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Children,
    OutboxItems,
    UsedCodes,
    CancelledCodes,
    SyncInfo,
    PickupAlerts,
    ProfilePictures,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 4;

  // Phones that already have the database get the new column added
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.addColumn(outboxItems, outboxItems.childId);
      if (from < 3) await m.createTable(pickupAlerts);
      if (from < 4) await m.createTable(profilePictures);
    },
  );
}
