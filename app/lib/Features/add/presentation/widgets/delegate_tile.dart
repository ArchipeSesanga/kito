import 'package:flutter/material.dart';
import 'package:kito/api/generated/collectors/models/my_collector.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';

/// One person on my list, with where their invite stands.
class DelegateTile extends StatelessWidget {
  const new({super.key, required this.delegate});

  final MyCollector delegate;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final name = '${delegate.firstName} ${delegate.lastName}'.trim();
    // The words and colour for each status the API can send
    final (label, color) = switch (delegate.status) {
      'Accepted' => (t.add.accepted, successColor),
      'Pending' => (t.add.pending, mutedColor),
      'EmailOnly' => (t.add.emailOnly, gatePurple),
      'Declined' => (t.add.declined, dangerColor),
      _ => (delegate.status, mutedColor),
    };

    return Card(
      color: white,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: mist,
          foregroundColor: gatePurple,
          child: Text(name.isEmpty ? '?' : name[0].toUpperCase()),
        ),
        title: Text(
          name,
          style: const TextStyle(color: night, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(label, style: TextStyle(color: color)),
      ),
    );
  }
}
