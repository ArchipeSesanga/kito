import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/Features/auth/presentation/widgets/social_buttons.dart';
import 'package:kito/Features/auth/providers/sign_up_controller.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/widgets/auth_text_field.dart';
import 'package:kito/core/widgets/kito_button.dart';
import 'package:kito/i18n/strings.g.dart';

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
    if (name.isEmpty || appId.isEmpty) {
      show(t.auth.enterNameAndAppId);
      return;
    }
    if (email.isEmpty || password.isEmpty) {
      show(t.auth.enterEmailAndPassword);
      return;
    }
    if (password != _confirmController.text) {
      show(t.auth.passwordsDontMatch);
      return;
    }

    setState(() => _isLoading = true);
    final problem = await ref
        .read(signUpControllerProvider)
        .signUp(
          email: email,
          password: password,
          displayName: name,
          appId: appId,
        );
    // Signing in may have closed this screen, but the message still shows
    if (problem != null) show(problem);
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      backgroundColor: night,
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
                      color: mutedColor,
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
                          hintText: t.auth.fullName,
                          keyboardType: TextInputType.name,
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          controller: _appIdController,
                          hintText: t.auth.appIdHint,
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          controller: _emailController,
                          hintText: t.auth.email,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          controller: _passwordController,
                          hintText: t.auth.password,
                          obscureText: true,
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          controller: _confirmController,
                          hintText: t.auth.confirmPassword,
                          obscureText: true,
                        ),
                        const SizedBox(height: 24),
                        KitoButton(
                          label: t.auth.signUp,
                          isLoading: _isLoading,
                          onPressed: _signUp,
                        ),
                        const SocialButtons(),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => context.go('/login'),
                          style: TextButton.styleFrom(foregroundColor: white),
                          child: Text(t.auth.goToLogin),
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
