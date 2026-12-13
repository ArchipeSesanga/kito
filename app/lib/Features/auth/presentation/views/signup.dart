import 'package:flutter/material.dart';
import 'package:kito/Features/auth/presentation/views/login.dart';
import 'package:kito/Features/auth/presentation/widgets/auth_text_field.dart';
import 'package:kito/Features/auth/presentation/widgets/social_buttons.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/widgets/kito_button.dart';

class Signup extends StatelessWidget {
  const new({super.key});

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
                        const AuthTextField(
                          hintText: 'Email',
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 16),
                        const AuthTextField(
                          hintText: 'Password',
                          obscureText: true,
                        ),
                        const SizedBox(height: 16),
                        const AuthTextField(
                          hintText: 'Confirm password',
                          obscureText: true,
                        ),
                        const SizedBox(height: 24),
                        KitoButton(
                          label: 'Sign up',
                          onPressed: () {
                            // TODO: sign up
                          },
                        ),
                        const SocialButtons(),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => const Login(),
                              ),
                            );
                          },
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
