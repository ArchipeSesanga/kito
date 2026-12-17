import 'package:flutter/material.dart';
import 'package:kito/core/db/day_status.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/helpers/sa_time.dart';
import 'package:kito/i18n/strings.g.dart';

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
      DayStatus.isIn =>
        time.isEmpty ? t.register.here : t.register.hereSince(time: time),
      DayStatus.goneHome =>
        time.isEmpty ? t.register.leftToday : t.register.leftAt(time: time),
      _ => t.register.notHere,
    };
  }

  Widget get _action => switch (child.todayStatus) {
    DayStatus.isIn => OutlinedButton(
      onPressed: onCheckOut,
      style: OutlinedButton.styleFrom(
        foregroundColor: night,
        side: const BorderSide(color: night),
        minimumSize: _buttonSize,
      ),
      child: Text(t.register.checkOut),
    ),
    DayStatus.goneHome => Text(
      t.register.goneHome,
      style: const TextStyle(color: mutedColor),
    ),
    _ => FilledButton(
      onPressed: onCheckIn,
      style: FilledButton.styleFrom(
        backgroundColor: gatePurple,
        foregroundColor: white,
        minimumSize: _buttonSize,
      ),
      child: Text(t.register.checkIn),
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
              backgroundColor: lineColor,
              foregroundColor: night,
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
                    color: night,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _statusLine,
                  style: const TextStyle(color: mutedColor, fontSize: 13),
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
