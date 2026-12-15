import 'dart:async';
import 'dart:typed_data';

import 'package:kito/Features/profile_picture/data/picture_storage.dart';

/// Stands in for Firebase Storage.
class FakePictureStorage implements PictureStorage {
  final files = <String, Uint8List>{};
  bool online = true;
  int tries = 0;

  /// Set this to make uploads wait until it completes.
  Completer<void>? hold;

  void _connect() {
    tries++;
    if (!online) throw TimeoutException('offline');
  }

  @override
  Future<void> upload(String uid, Uint8List jpeg) async {
    _connect();
    await hold?.future;
    files[uid] = jpeg;
  }

  @override
  Future<Uint8List?> download(String uid) async {
    _connect();
    return files[uid];
  }

  @override
  Future<void> delete(String uid) async {
    _connect();
    files.remove(uid);
  }
}
