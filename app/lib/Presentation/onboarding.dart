import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';

class Onboarding extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.night,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image(image: AssetImage('assets/kitoLogo/appAndWeb/favicon-180.png')),
          SizedBox(height: 80,),
          Container(
            height: 300,
            decoration: BoxDecoration(
              color: AppColors.muted,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton(
                  onPressed: () {
                    // TODO: log in
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gatePurple,
                    foregroundColor: AppColors.white,
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: const Text('Login'),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // TODO: sign up
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.gatePurple,
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: const Text('Sign up'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}