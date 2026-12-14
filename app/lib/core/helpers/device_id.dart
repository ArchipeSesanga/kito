import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kito/core/helpers/ids.dart';

/// Says which phone recorded something. Made once, then reused. It stays after
/// logging out, because it belongs to the phone and not to the person.
final deviceIdProvider = FutureProvider<String>((ref) async {
  const storage = FlutterSecureStorage();
  const name = 'kito_device_id';

  final existing = await storage.read(key: name);
  if (existing != null) return existing;

  final id = newId();
  await storage.write(key: name, value: id);
  return id;
});
