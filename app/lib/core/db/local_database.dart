import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'app_database.dart';
import 'db_key_store.dart';

Future<File> kitoDatabaseFile() async {
  final dir = await getApplicationSupportDirectory();
  return File(p.join(dir.path, 'kito.db'));
}

// Opens the database file locked with the key.
QueryExecutor openEncrypted({required File file, required String key}) {
  return NativeDatabase.createInBackground(file, setup: (raw) {
    // Safety check: refuse to run if the encrypting engine isn't there.
    if (raw.select('PRAGMA cipher;').isEmpty) {
      throw StateError('Database encryption is not available');
    }
    raw.execute("PRAGMA key = '$key';");
  });
}

// Log out: close the database, delete the file (and its side files), delete the key.
Future<void> wipeLocalData({
  required AppDatabase db,
  required File file,
  required DbKeyStore keys,
}) async {
  await db.close();
  for (final path in [file.path, '${file.path}-wal', '${file.path}-shm', '${file.path}-journal']) {
    final f = File(path);
    if (await f.exists()) await f.delete();
  }
  await keys.delete();
}