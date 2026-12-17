import 'package:flutter/material.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/helpers/sa_time.dart';

/// One message from Kito.
class MessageCard extends StatelessWidget {
  const new({super.key, required this.message});

  final MyMessage message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: mist,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Wraps with large text
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              const Text(
                'Kito',
                style: TextStyle(
                  color: gatePurple,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${saDate(message.sentAt)}, ${saClock(message.sentAt)}',
                style: const TextStyle(color: mutedColor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            message.text,
            style: const TextStyle(color: night, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
