import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:kito/Features/auth/data/auth_services.dart';
import 'package:mocktail/mocktail.dart';

class _FakeUser extends Mock implements User {
  @override
  String get uid => 'uid-1';
}

/// Tests have no Firebase, so this stands in for AuthServices.
class FakeAuthServices extends Mock implements AuthServices {
  FakeAuthServices({bool signedIn = false})
    : _user = signedIn ? _FakeUser() : null;

  User? _user;

  /// Set to false to test an unverified email.
  bool verified = true;

  @override
  bool get isEmailVerified => verified;
  final _changes = StreamController<User?>.broadcast();

  @override
  User? get currentUser => _user;

  @override
  Stream<User?> userChanges() => _changes.stream;

  /// Behaves as if Firebase had just signed someone in or out.
  void setSignedIn(bool signedIn) {
    _user = signedIn ? _FakeUser() : null;
    _changes.add(_user);
  }
}
