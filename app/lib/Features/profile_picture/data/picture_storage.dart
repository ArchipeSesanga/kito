import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final pictureStorageProvider = Provider<PictureStorage>(
  (ref) => FirebasePictureStorage(),
);

/// Where pictures are kept online. An interface, so tests can use a fake.
abstract interface class PictureStorage {
  Future<void> upload(String uid, Uint8List jpeg);

  /// Null when this user has no picture.
  Future<Uint8List?> download(String uid);
  Future<void> delete(String uid);
}

/// Firebase Storage. Who may do what is decided in storage.rules.
class FirebasePictureStorage implements PictureStorage {
  static const _maxBytes = 1024 * 1024; // the same limit as storage.rules

  // Firebase keeps trying for up to 10 minutes by default. Without signal,
  // give up soon: the outbox tries again later.
  static const _giveUpAfter = Duration(seconds: 10);

  late final FirebaseStorage _storage = FirebaseStorage.instance
    ..setMaxUploadRetryTime(_giveUpAfter)
    ..setMaxDownloadRetryTime(_giveUpAfter)
    ..setMaxOperationRetryTime(_giveUpAfter);

  Reference _file(String uid) => _storage.ref('profile_pictures/$uid');

  @override
  Future<void> upload(String uid, Uint8List jpeg) =>
      _file(uid).putData(jpeg, SettableMetadata(contentType: 'image/jpeg'));

  @override
  Future<Uint8List?> download(String uid) async {
    try {
      return await _file(uid).getData(_maxBytes);
    } on FirebaseException catch (error) {
      if (error.code == 'object-not-found') return null;
      rethrow;
    }
  }

  @override
  Future<void> delete(String uid) async {
    try {
      await _file(uid).delete();
    } on FirebaseException catch (error) {
      if (error.code != 'object-not-found') rethrow; // already gone is fine
    }
  }
}
