import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/db_key_store.dart';
import 'package:kito/core/db/local_database.dart';

// Fake key store for tests (no real phone storage).
class FakeKeyStore implements DbKeyStore {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String key) async => value = key;
  @override
  Future<void> delete() async => value = null;
}

//basically this is the cache
ChildrenCompanion sampleChild() => ChildrenCompanion.insert(
      id: 'child-1', centreId: 'centre-1', firstName: 'Amo', lastName: 'Test',
      classGroupId: 'class-1', className: 'Sunflowers', todayStatus: 'In');

void main() {
  late Directory dir;
  late File file;
  late FakeKeyStore keys;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('kito_db_test');
    file = File('${dir.path}/kito.db');
    keys = FakeKeyStore();
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('the file on disk is encrypted (not readable as plain SQLite)', () async {
    final db = AppDatabase(openEncrypted(file: file, key: await loadOrCreateKey(keys)));
    await db.into(db.children).insert(sampleChild());
    await db.close();

    // A normal SQLite file starts with "SQLite format 3". An encrypted one must not.
    final header = String.fromCharCodes((await file.readAsBytes()).take(15));
    expect(header, isNot('SQLite format 3'));
  });

  test('logout leaves no database file and no key behind', () async {
    final db = AppDatabase(openEncrypted(file: file, key: await loadOrCreateKey(keys)));
    await db.into(db.children).insert(sampleChild());

    await wipeLocalData(db: db, file: file, keys: keys);

    expect(await file.exists(), isFalse);
    expect(await File('${file.path}-wal').exists(), isFalse);
    expect(keys.value, isNull);
  });
}