import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';

/// Avatar, name, @appId and email.
class ProfileHeader extends StatelessWidget {
  const new({
    super.key,
    required this.displayName,
    required this.appId,
    this.email,
  });

  final String displayName;
  final String appId;
  final String? email;

  @override
  Widget build(BuildContext context) {
    const muted = TextStyle(color: AppColors.muted);

    return Column(
      children: [
        ExcludeSemantics(
          child: CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.gatePurple,
            foregroundColor: AppColors.white,
            child: Text(
              displayName.characters.take(1).toString().toUpperCase(),
              style: const TextStyle(fontSize: 28),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          displayName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.night,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text('@$appId', style: muted),
        if (email != null) Text(email!, style: muted),
      ],
    );
  }
}
