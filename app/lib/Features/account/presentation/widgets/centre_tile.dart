import 'package:flutter/material.dart';
import 'package:kito/api/generated/me/models/my_membership.dart';
import 'package:kito/core/app_colors.dart';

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
    final role = membership.role == 'Practitioner' ? 'Teacher' : 'Parent';

    return Card(
      margin: const EdgeInsets.only(top: 12),
      elevation: 0,
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? AppColors.gatePurple : AppColors.line,
          width: selected ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        selected: selected, // also told to screen readers
        title: Text(
          membership.centreName,
          style: const TextStyle(color: AppColors.night),
        ),
        subtitle: Text(
          'You are: $role',
          style: const TextStyle(color: AppColors.muted),
        ),
        trailing: selected
            ? const Icon(
                Icons.check,
                color: AppColors.gatePurple,
                semanticLabel: 'Current view',
              )
            : null,
      ),
    );
  }
}
