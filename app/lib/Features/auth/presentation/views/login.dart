import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/core/widgets/auth_text_field.dart';
import 'package:kito/Features/auth/presentation/widgets/social_buttons.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/widgets/kito_button.dart';
import 'package:kito/i18n/strings.g.dart';

class Login extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<Login> createState() => _LoginState();
}

class _LoginState extends ConsumerState<Login> {
    // 1. Initialize the controller 
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  

  Future<void> _login() async {
    // The messenger shows SnackBars. Get it now, because using "context"
    // after waiting is unsafe if the screen has closed.
    final messenger = ScaffoldMessenger.of(context);

    // setState rebuilds the screen, so it can show that we are busy.
    setState(() => _isLoading = true);

    // Code that might fail goes inside "try".
    try {
      // ref.read gets the auth service from its provider.
      // "await" pauses here until Firebase answers.
      await ref
          .read(authServiceProvider)
          .signInWithEmail(
            // trim() removes accidental spaces around the email.
            // The password is sent exactly as typed.
            _emailController.text.trim(),
            _passwordController.text,
          );
      
    } catch (e) {
      // Runs only if signing in failed, for example a wrong password.
      messenger.showSnackBar(
        // e.toString() starts with "Exception: ", so cut that off.
        SnackBar(content: Text('$e'.replaceFirst('Exception: ', ''))),
      );
    } finally {
      // Runs whether it worked or failed.
      // "mounted" is false if the screen has closed, and calling setState
      // then would cause an error.
      if (mounted) setState(() => _isLoading = false);
      
    }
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
                const SizedBox(height: 80),
                const Image(
                  image: AssetImage(
                    'assets/kitoLogo/appAndWeb/favicon-180.png',
                  ),
                ),
                const SizedBox(height: 40),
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
                        const SizedBox(height: 24),
                        KitoButton(
                          label: t.auth.login,
                          isLoading: _isLoading,
                          onPressed: _login,
                        ),
                        const SocialButtons(),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => context.go('/signup'),
                          style: TextButton.styleFrom(
                            foregroundColor: white,
                          ),
                          child: Text(t.auth.goToSignUp),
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
