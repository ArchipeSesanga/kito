import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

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
      throw Exception('Could not sign in with Google. Please try again.');
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseError(e);
    }
  }

  Exception _handleFirebaseError(FirebaseAuthException e) {
    debugPrint('Firebase error code: ${e.code}');
    switch (e.code) {
      case 'invalid-email':
        return Exception('The email address is not valid.');
      case 'user-disabled':
        return Exception('This account has been disabled.');
      case 'user-not-found':
        return Exception('No user found with this email.');
      case 'wrong-password':
      case 'invalid-credential':
      case 'INVALID_LOGIN_CREDENTIALS':
        return Exception('Incorrect password or email. Please try again.');
      case 'too-many-requests':
        return Exception('Too many requests. Please try again later.');
      case 'user-token-expired':
        return Exception('Session expired. Please log in again.');
      case 'network-request-failed':
        return Exception('No internet connection. Please check your network.');
      case 'email-already-in-use':
        return Exception('This email is already registered. Try Logging In.');
      case 'weak-password':
        return Exception('Password should be at least 6 characters.');
      case 'operation-not-allowed':
        return Exception('This way of signing in is not enabled.');
      default:
        return Exception('Something went wrong. Please try again.');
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
