import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/auth/presentation/widgets/auth_text_field.dart';
import 'package:kito/Features/auth/presentation/widgets/social_buttons.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/widgets/kito_button.dart';

class Signup extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<Signup> createState() => _SignupState();
}

class _SignupState extends ConsumerState<Signup> {
  // Controllers let us read what was typed
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  final _nameController = TextEditingController();
  final _appIdController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();

    _nameController.dispose();
    _appIdController.dispose();
    super.dispose();
  }

  /// Runs when the Sign up button is tapped.
  Future<void> _signUp() async {
    final messenger = ScaffoldMessenger.of(context);
    void show(String message) =>
        messenger.showSnackBar(SnackBar(content: Text(message)));

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    final name = _nameController.text.trim();
    final appId = _appIdController.text.trim();

    // Check what we can before asking Firebase
    if (email.isEmpty || password.isEmpty) {
      show('Please enter your email and password.');
      return;
    }
    if (password != _confirmController.text) {
      show('The passwords do not match.');
      return;
    }

    // Get these now: signing in closes this screen, and "ref" stops working
    final auth = ref.read(authServiceProvider);
    final api = ApiClient(ref.read(dioProvider));
    final container = ProviderScope.containerOf(context);
    final signingUp = ref.read(signingUpProvider.notifier);

    setState(() => _isLoading = true);
    signingUp.set(true);
    try {
      final credential = await auth.signUpWithEmail(email, password);
      try {
        await api.me.postApiV1Me(
          body: CreateMeRequest(displayName: name, appId: appId),
        );
        // The profile exists now, so load it again
        container.invalidate(meProvider);
      } on DioException catch (e) {
        final status = e.response?.statusCode;
        if (status == 400 || status == 409) {
          // The API refused, so remove the login to let them try again
          await credential?.user?.delete();
          show('${e.response?.data['detail']}');
        } else {
          show('Your login was created, but your profile was not saved.');
        }
      }
    } catch (e) {
      show('$e'.replaceFirst('Exception: ', ''));
    } finally {
      signingUp.set(false);
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.night,
      // Fills the screen, and still scrolls when the keyboard is open
      body: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              children: [
                const SizedBox(height: 60),
                const Image(
                  image: AssetImage(
                    'assets/kitoLogo/appAndWeb/favicon-180.png',
                  ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.muted,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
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
                        const SizedBox(height: 16),
                        AuthTextField(
                          controller: _emailController,
                          hintText: 'Email',
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          controller: _passwordController,
                          hintText: 'Password',
                          obscureText: true,
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          controller: _confirmController,
                          hintText: 'Confirm password',
                          obscureText: true,
                        ),
                        const SizedBox(height: 24),
                        KitoButton(
                          label: 'Sign up',
                          isLoading: _isLoading,
                          onPressed: _signUp,
                        ),
                        const SocialButtons(),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => context.go('/login'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.white,
                          ),
                          child: const Text('Already have an account? Log in'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
