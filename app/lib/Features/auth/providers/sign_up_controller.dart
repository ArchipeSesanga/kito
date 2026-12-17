import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/account/data/profile_repository.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/core/api/api_error.dart';
import 'package:kito/i18n/strings.g.dart';

final signUpControllerProvider = Provider<SignUpController>(
  SignUpController.new,
);

/// Creates a login in Firebase, then its profile in Kito. Not part of the
/// screen, because signing in closes that before the profile is saved.
class SignUpController {
  SignUpController(this._ref);

  final Ref _ref;

  /// Null if it worked, otherwise what to tell the user. Never throws.
  Future<String?> signUp({
    required String email,
    required String password,
    required String displayName,
    required String appId,
  }) async {
    final signingUp = _ref.read(signingUpProvider.notifier);
    signingUp.set(true);
    try {
      final credential = await _ref
          .read(authServiceProvider)
          .signUpWithEmail(email, password);
      try {
        await _ref
            .read(profileRepositoryProvider)
            .save(displayName: displayName, appId: appId);
      } on ApiError catch (e) {
        final status = apiStatus(e);
        if (status == 400 || status == 409) {
          // The API refused, so remove the login to let them try again
          await credential?.user?.delete();
          return status == 400 ? t.auth.profileInvalid : t.auth.profileTaken;
        }
        return t.auth.loginWithoutProfile;
      }
      // The profile exists now, so load it again
      _ref.invalidate(meProvider);
      return null;
    } catch (e) {
      return '$e'.replaceFirst('Exception: ', '');
    } finally {
      signingUp.set(false);
    }
  }
}
