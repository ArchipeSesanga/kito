import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:kito/Features/auth/data/auth_services.dart';

// "ref" instead of creating it themselves, so tests can swap in a fake.

// Gives the app one AuthServices, the class that talks to Firebase.
// It is created the first time something asks for it, then reused.
final authServiceProvider = Provider<AuthServices>((ref) {
  return AuthServices();
});

// Tells the app who is signed in, and updates when that changes.
// A StreamProvider is for values that arrive over time.
// "User?" means a Firebase user, or null when nobody is signed in.
// Nothing uses this one yet: the router listens to userChanges() itself.
final authStateProvider = StreamProvider<User?>((ref) {
  // Gets the service above, then listens to its sign in and sign out events.
  // "watch" rebuilds this provider if the service is ever replaced.
  return ref.watch(authServiceProvider).userChanges();
});