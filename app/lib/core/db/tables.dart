import 'package:drift/drift.dart';

// Today's children, downloaded at sync. Lets the register work offline.
@DataClassName('CachedChild')
class Children extends Table {
  TextColumn get id => text()();
  TextColumn get centreId => text()();
  TextColumn get firstName => text()();
  TextColumn get lastName => text()();
  TextColumn get classGroupId => text()();
  TextColumn get className => text()();
  TextColumn get todayStatus => text()(); // NotHere | In | GoneHome
  DateTimeColumn get lastEventAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Things waiting to upload. The id is made on the phone and sent to the API,
// so if it's uploaded twice the server keeps only one.
class OutboxItems extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()(); // AttendanceEvent | Release | ProfilePicture
  TextColumn get childId => text().nullable()(); // who it is about
  TextColumn get payloadJson => text()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Pickup codes released on THIS phone. Blocks a second use, even offline.
class UsedCodes extends Table {
  TextColumn get codeId => text()();
  DateTimeColumn get usedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {codeId};
}

// Releases the API flagged after upload: another phone used the code first,
// or the parent had cancelled it. Shown on the Register until dismissed.
// Only ids and a reason: the child's name is looked up when shown.
class PickupAlerts extends Table {
  TextColumn get releaseId => text()();
  TextColumn get childId => text()();
  TextColumn get reason => text()(); // CodeAlreadyUsed | CodeWasCancelled
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {releaseId};
}

// The signed-in user's own picture, so it shows without signal. Kept here and
// not as a file, so it is encrypted and logging out deletes it.
@DataClassName('CachedPicture')
class ProfilePictures extends Table {
  TextColumn get uid => text()(); // the Firebase user
  BlobColumn get bytes => blob()(); // a small JPEG

  @override
  Set<Column> get primaryKey => {uid};
}

// Codes the parent cancelled, downloaded at sync.
class CancelledCodes extends Table {
  TextColumn get codeId => text()();

  @override
  Set<Column> get primaryKey => {codeId};
}

// One row: when this phone last synced. Used for the "synced within 2 hours" rule.
@DataClassName('SyncInfoRow')
class SyncInfo extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get centreId => text()();
  DateTimeColumn get lastSyncedAt => dateTime()();
  DateTimeColumn get serverTime => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
