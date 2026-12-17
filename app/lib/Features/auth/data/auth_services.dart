import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:kito/i18n/strings.g.dart';

class AuthServices {
  final _auth = FirebaseAuth.instance;

  /// Null when nobody is signed in.
  User? get currentUser => _auth.currentUser;

  /// True once they have tapped the link in the verification email.
  bool get isEmailVerified => currentUser?.emailVerified ?? false;

  Future<void> sendEmailVerification() async {
    try {
      await currentUser?.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseError(e);
    }
  }

  /// Fetches the latest answer from Firebase, and a new login token that
  /// says the same, so the API believes it.
  Future<bool> refreshEmailVerification() async {
    try {
      await currentUser?.reload();
      if (isEmailVerified) await currentUser?.getIdToken(true);
      return isEmailVerified;
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseError(e);
    }
  }

  /// Emits each time someone signs in or out.
  Stream<User?> userChanges() => _auth.authStateChanges();

  Future<UserCredential?> signUpWithEmail(String email, String password) async {
    try {
      final userCred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCred;
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseError(e);
    }
  }

  Future<UserCredential> signInWithEmail(String email, String password) async {
    try {
      final userCred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCred;
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseError(e);
    }
  }

  // Google must be set up once before it is used. The IDs come from the
  // Firebase config files, so there are none here.
  Future<void>? _googleReady;

  Future<GoogleSignIn> _google() async {
    try {
      await (_googleReady ??= GoogleSignIn.instance.initialize());
    } catch (_) {
      _googleReady = null; // try again next time
      rethrow;
    }
    return GoogleSignIn.instance;
  }

  /// Opens Google's account picker, then signs in to Firebase with the answer.
  /// The first time, this also creates the login. Returns null when the person
  /// closes the picker.
  Future<UserCredential?> signInWithGoogle() async {
    try {
      final account = await (await _google()).authenticate();
      return await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: account.authentication.idToken),
      );
    } on GoogleSignInException catch (e) {
      // Android can also say "canceled" when a fingerprint is missing in
      // Firebase, so keep the reason in the log
      debugPrint('Google sign-in: ${e.code.name} ${e.description}');
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      throw Exception(t.auth.errors.googleFailed);
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseError(e);
    }
  }

  Exception _handleFirebaseError(FirebaseAuthException e) {
    debugPrint('Firebase error code: ${e.code}');
    switch (e.code) {
      case 'invalid-email':
        return Exception(t.auth.errors.invalidEmail);
      case 'user-disabled':
        return Exception(t.auth.errors.userDisabled);
      case 'user-not-found':
        return Exception(t.auth.errors.userNotFound);
      case 'wrong-password':
      case 'invalid-credential':
      case 'INVALID_LOGIN_CREDENTIALS':
        return Exception(t.auth.errors.wrongPassword);
      case 'too-many-requests':
        return Exception(t.auth.errors.tooManyRequests);
      case 'user-token-expired':
        return Exception(t.auth.errors.sessionExpired);
      case 'network-request-failed':
        return Exception(t.auth.errors.noInternet);
      case 'email-already-in-use':
        return Exception(t.auth.errors.emailInUse);
      case 'weak-password':
        return Exception(t.auth.errors.weakPassword);
      case 'operation-not-allowed':
        return Exception(t.auth.errors.notAllowed);
      default:
        return Exception(t.auth.errors.unknown);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    // Also forget the Google account, so the next person on this phone can
    // choose their own
    try {
      await (await _google()).signOut();
    } catch (e) {
      debugPrint('Google sign-out failed: ${e.runtimeType}');
    }
  }
}
