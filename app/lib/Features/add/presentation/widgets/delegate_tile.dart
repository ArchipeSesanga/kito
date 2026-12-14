import 'package:flutter/material.dart';
import 'package:kito/api/generated/collectors/models/my_collector.dart';
import 'package:kito/core/app_colors.dart';

/// One person on my list, with where their invite stands.
class DelegateTile extends StatelessWidget {
  const new({super.key, required this.delegate});

  final MyCollector delegate;

  @override
  Widget build(BuildContext context) {
    final name = '${delegate.firstName} ${delegate.lastName}'.trim();
    // The words and colour for each status the API can send
    final (label, color) = switch (delegate.status) {
      'Accepted' => ('Accepted', AppColors.success),
      'Pending' => ('Waiting for their answer', AppColors.muted),
      'EmailOnly' => ('Gets codes by email', AppColors.gatePurple),
      'Declined' => ('Declined', AppColors.danger),
      _ => (delegate.status, AppColors.muted),
    };

    return Card(
      color: AppColors.white,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.mist,
          foregroundColor: AppColors.gatePurple,
          child: Text(name.isEmpty ? '?' : name[0].toUpperCase()),
        ),
        title: Text(
          name,
          style: const TextStyle(
            color: AppColors.night,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(label, style: TextStyle(color: color)),
      ),
    );
  }
}
