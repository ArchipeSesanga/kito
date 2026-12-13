import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/widgets/kito_button.dart';

class Login extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    );

    return Scaffold(
      backgroundColor: AppColors.night,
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
                        TextField(
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            hintText: 'Email',
                            filled: true,
                            fillColor: AppColors.white,
                            border: fieldBorder,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          obscureText: true,
                          decoration: InputDecoration(
                            hintText: 'Password',
                            filled: true,
                            fillColor: AppColors.white,
                            border: fieldBorder,
                          ),
                        ),
                        const SizedBox(height: 24),
                        KitoButton(
                          label: 'Login',
                          onPressed: () {
                            // TODO: log in
                          },
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Row(
                            children: [
                              Expanded(child: Divider(color: AppColors.line)),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  'or',
                                  style: TextStyle(color: AppColors.white),
                                ),
                              ),
                              Expanded(child: Divider(color: AppColors.line)),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            // TODO: log in with Google
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: AppColors.white,
                            foregroundColor: AppColors.night,
                            side: const BorderSide(color: AppColors.line),
                            minimumSize: const Size.fromHeight(52),
                          ),
                          icon: Image.asset(
                            'assets/google/google_g.png',
                            height: 22,
                          ),
                          label: const Text('Continue with Google'),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () {
                            // TODO: log in with Apple
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: AppColors.white,
                            side: BorderSide.none,
                            minimumSize: const Size.fromHeight(52),
                          ),
                          icon: const Icon(Icons.apple, size: 26),
                          label: const Text('Continue with Apple'),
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
