import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/messages/providers/my_messages_provider.dart';
import 'package:kito/core/app_colors.dart';

/// The Messages icon in the bottom bar, with the number of unread messages.
class MessagesIcon extends ConsumerWidget {
  const new(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadMessagesProvider);
    return Badge.count(
      count: unread,
      isLabelVisible: unread > 0,
      backgroundColor: AppColors.sparkOrange,
      child: Icon(icon),
    );
  }
}
