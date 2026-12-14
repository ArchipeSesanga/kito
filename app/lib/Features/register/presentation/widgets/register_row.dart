import 'package:flutter/material.dart';
import 'package:kito/Features/register/providers/register_providers.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/sa_time.dart';

/// One child in the register, with the button that fits their status.
class RegisterRow extends StatelessWidget {
  const new({
    super.key,
    required this.child,
    required this.onCheckIn,
    required this.onCheckOut,
  });

  final CachedChild child;
  final VoidCallback onCheckIn;
  final VoidCallback onCheckOut;

  static const _buttonSize = Size(88, 44); // easy to tap

  String get _statusLine {
    final time = child.lastEventAt == null ? '' : saClock(child.lastEventAt!);
    return switch (child.todayStatus) {
      DayStatus.isIn => time.isEmpty ? 'In' : 'In since $time',
      DayStatus.goneHome => time.isEmpty ? 'Left today' : 'Left at $time',
      _ => 'Not here yet',
    };
  }

  Widget get _action => switch (child.todayStatus) {
    DayStatus.isIn => OutlinedButton(
      onPressed: onCheckOut,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.night,
        side: const BorderSide(color: AppColors.night),
        minimumSize: _buttonSize,
      ),
      child: const Text('Check out'),
    ),
    DayStatus.goneHome => const Text(
      'Gone home',
      style: TextStyle(color: AppColors.muted),
    ),
    _ => FilledButton(
      onPressed: onCheckIn,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.gatePurple,
        foregroundColor: AppColors.white,
        minimumSize: _buttonSize,
      ),
      child: const Text('Check in'),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final name = '${child.firstName} ${child.lastName}';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ExcludeSemantics(
            child: CircleAvatar(
              backgroundColor: AppColors.line,
              foregroundColor: AppColors.night,
              child: Text(child.firstName.characters.take(1).toString()),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: AppColors.night,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _statusLine,
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // May shrink when the text is very large
          Flexible(child: _action),
        ],
      ),
    );
  }
}
