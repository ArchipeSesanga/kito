import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/Features/auth/presentation/widgets/auth_text_field.dart';
import 'package:kito/Features/auth/presentation/widgets/social_buttons.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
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
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  /// Runs when the Sign up button is tapped.
  Future<void> _signUp() async {
    final messenger = ScaffoldMessenger.of(context);
    void show(String message) =>
        messenger.showSnackBar(SnackBar(content: Text(message)));

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    // Check what we can before asking Firebase
    if (email.isEmpty || password.isEmpty) {
      show('Please enter your email and password.');
      return;
    }
    if (password != _confirmController.text) {
      show('The passwords do not match.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      // Creating the account also signs you in, so the router then
      // opens Home by itself
      await ref.read(authServiceProvider).signUpWithEmail(email, password);
    } catch (e) {
      show('$e'.replaceFirst('Exception: ', ''));
    } finally {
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
                        const AuthTextField(
                          hintText: 'Full name',
                          keyboardType: TextInputType.name,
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
