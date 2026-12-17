import 'package:flutter/material.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';

class Onboarding extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      backgroundColor: night,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image(image: AssetImage('assets/kitoLogo/appAndWeb/favicon-180.png')),
          SizedBox(height: 80),
          Container(
            height: 300,
            decoration: BoxDecoration(
              color: mutedColor,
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
                    backgroundColor: gatePurple,
                    foregroundColor: white,
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: Text(t.auth.login),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // TODO: sign up
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: white,
                    foregroundColor: gatePurple,
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: Text(t.auth.signUp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
