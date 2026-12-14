import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:kito/Features/auth/data/auth_services.dart';

//services provider
final authServiceProvider = Provider<AuthServices>((ref) {
  return AuthServices();
});

//auth-state provider
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).userChanges();
});