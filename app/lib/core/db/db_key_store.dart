import 'dart:convert';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Where the database key lives. An interface, so tests can use a fake.
abstract interface class DbKeyStore {
  Future<String?> read();
  Future<void> write(String key);
  Future<void> delete();
}

// Real one: the phone's secure storage (Keychain / Android Keystore).
class SecureDbKeyStore implements DbKeyStore {
  SecureDbKeyStore(this._storage);
  final FlutterSecureStorage _storage;
  static const _name = 'kito_db_key';

  @override
  Future<String?> read() => _storage.read(key: _name);
  @override
  Future<void> write(String key) => _storage.write(key: _name, value: key);
  @override
  Future<void> delete() => _storage.delete(key: _name);
}

// Gets the key, or makes a new random one the first time. Never log it.
Future<String> loadOrCreateKey(DbKeyStore store) async {
  final existing = await store.read();
  if (existing != null) return existing;
  final bytes = List<int>.generate(32, (_) => Random.secure().nextInt(256));
  final key = base64UrlEncode(bytes).replaceAll('=', ''); // no quotes or '=' in it
  await store.write(key);
  return key;
}