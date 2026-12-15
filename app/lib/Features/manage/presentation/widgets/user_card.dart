import 'package:flutter/material.dart';
import 'package:kito/Features/manage/presentation/widgets/initials_avatar.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/app_colors.dart';

/// Is this user a parent here? Staff means a practitioner or an admin.
extension CentreUserRoles on CentreUser {
  bool get isParentHere => rolesHere.contains('Parent');
  bool get isStaffHere =>
      rolesHere.contains('Practitioner') || rolesHere.contains('Admin');
}

/// One user in the Users tab: initials, name, @appId, badges and children.
class UserCard extends StatelessWidget {
  const new({super.key, required this.user, required this.onTap});

  final CentreUser user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final count = user.childrenHere;
    return Card(
      color: AppColors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.line),
      ),
      child: ListTile(
        onTap: onTap,
        leading: InitialsAvatar(name: user.displayName),
        title: Text(
          user.displayName,
          style: const TextStyle(
            color: AppColors.night,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          [
            '@${user.appId}',
            if (user.isParentHere && count > 0)
              count == 1 ? '1 child' : '$count children',
          ].join(' · '),
          style: const TextStyle(color: AppColors.muted),
        ),
        trailing: Wrap(
          spacing: 4,
          children: [
            if (user.isParentHere) const _Badge('Parent'),
            if (user.isStaffHere) const _Badge('Staff'),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.mist,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: Text(
        text,
        style: const TextStyle(color: AppColors.gatePurple, fontSize: 12),
      ),
    );
  }
}
