import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/account/data/profile_repository.dart';
import 'package:kito/Features/account/presentation/widgets/log_out_button.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/core/widgets/auth_text_field.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/core/api/api_error.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/widgets/kito_button.dart';
import 'package:kito/i18n/strings.g.dart';

/// Shown to someone who is signed in but has no Kito profile, like after the
/// first "Continue with Google". Asks for what Google can't tell us.
///
/// There is no navigation here: once the profile loads, the router moves on.
class CompleteProfile extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<CompleteProfile> createState() => _CompleteProfileState();
}

class _CompleteProfileState extends ConsumerState<CompleteProfile> {
  // Starts with the name from Google
  late final _nameController = TextEditingController(
    text: ref.read(authServiceProvider).currentUser?.displayName,
  );
  final _appIdController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _appIdController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    void show(String message) =>
        messenger.showSnackBar(SnackBar(content: Text(message)));

    final name = _nameController.text.trim();
    final appId = _appIdController.text.trim();
    if (name.isEmpty || appId.isEmpty) {
      show(t.auth.enterNameAndAppId);
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .save(displayName: name, appId: appId);
      // The profile exists now, so load it again
      if (mounted) ref.invalidate(meProvider);
    } on ApiError catch (e) {
      show(
        apiErrorText(
          e,
          messages: {400: t.auth.profileInvalid, 409: t.auth.profileTaken},
          fallback: t.auth.profileNotSaved,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      backgroundColor: mist,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            const Center(
              child: Image(
                image: AssetImage('assets/kitoLogo/appAndWeb/favicon-180.png'),
                height: 96,
                semanticLabel: 'Kito',
              ),
            ),
            const SizedBox(height: 32),
            Text(
              t.account.finishTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: night,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              t.account.finishExplain,
              textAlign: TextAlign.center,
              style: const TextStyle(color: mutedColor, fontSize: 16),
            ),
            const SizedBox(height: 32),
            AuthTextField(
              controller: _nameController,
              hintText: t.auth.fullName,
              keyboardType: TextInputType.name,
            ),
            const SizedBox(height: 16),
            AuthTextField(
              controller: _appIdController,
              hintText: t.auth.appIdHint,
            ),
            const SizedBox(height: 24),
            KitoButton(
              label: t.common.save,
              isLoading: _isSaving,
              onPressed: _save,
            ),
            const SizedBox(height: 12),
            const LogOutButton(),
          ],
        ),
      ),
    );
  }
}
