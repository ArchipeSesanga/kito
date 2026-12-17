import 'package:flutter/material.dart';
import 'package:kito/api/generated/me/models/my_membership.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';

/// One centre and your role there. Tap to switch to it.
class CentreTile extends StatelessWidget {
  const new({
    super.key,
    required this.membership,
    required this.selected,
    required this.onTap,
  });

  final MyMembership membership;
  final bool selected;

  /// Null when there is nothing to switch to.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final role = membership.role == 'Practitioner'
        ? t.account.teacher
        : t.account.parent;

    return Card(
      margin: const EdgeInsets.only(top: 12),
      elevation: 0,
      color: white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? gatePurple : lineColor,
          width: selected ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        selected: selected, // also told to screen readers
        title: Text(
          membership.centreName,
          style: const TextStyle(color: night),
        ),
        subtitle: Text(
          t.account.youAre(role: role),
          style: const TextStyle(color: mutedColor),
        ),
        trailing: selected
            ? Icon(
                Icons.check,
                color: gatePurple,
                semanticLabel: t.account.currentView,
              )
            : null,
      ),
    );
  }
}
