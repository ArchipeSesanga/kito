import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/account/presentation/widgets/log_out_button.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/auth/presentation/widgets/auth_text_field.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/widgets/kito_button.dart';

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
      show('Please enter your name and an App ID.');
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ApiClient(ref.read(dioProvider)).me.postApiV1Me(
        body: CreateMeRequest(displayName: name, appId: appId),
      );
      // The profile exists now, so load it again
      if (mounted) ref.invalidate(meProvider);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      // The API says what is wrong, for example that the App ID is taken
      show(
        status == 400 || status == 409
            ? '${e.response?.data['detail']}'
            : 'Could not save your profile. Are you online?',
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mist,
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
            const Text(
              'Finish your profile',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.night,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose an App ID. Your crèche uses it to find you.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 16),
            ),
            const SizedBox(height: 32),
            AuthTextField(
              controller: _nameController,
              hintText: 'Full name',
              keyboardType: TextInputType.name,
            ),
            const SizedBox(height: 16),
            AuthTextField(
              controller: _appIdController,
              hintText: 'App ID (e.g. thandi1)',
            ),
            const SizedBox(height: 24),
            KitoButton(label: 'Save', isLoading: _isSaving, onPressed: _save),
            const SizedBox(height: 12),
            const LogOutButton(),
          ],
        ),
      ),
    );
  }
}
