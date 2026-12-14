import 'package:drift/drift.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'app_database.dart';
import 'db_key_store.dart';
import 'local_database.dart';

part 'db_providers.g.dart';

@Riverpod(keepAlive: true)
DbKeyStore dbKeyStore(Ref ref) => SecureDbKeyStore(const FlutterSecureStorage());

// The open, encrypted database. LazyDatabase opens it the first time it's used.
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final keys = ref.watch(dbKeyStoreProvider);
  final db = AppDatabase(LazyDatabase(() async {
    final file = await kitoDatabaseFile();
    final key = await loadOrCreateKey(keys);
    return openEncrypted(file: file, key: key);
  }));
  ref.onDispose(db.close);
  return db;
}