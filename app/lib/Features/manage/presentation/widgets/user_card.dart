import 'package:flutter/material.dart';
import 'package:kito/core/widgets/initials_avatar.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';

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
    final t = context.t;
    final count = user.childrenHere;
    return Card(
      color: white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: lineColor),
      ),
      child: ListTile(
        onTap: onTap,
        leading: InitialsAvatar(name: user.displayName),
        title: Text(
          user.displayName,
          style: const TextStyle(color: night, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          [
            '@${user.appId}',
            if (user.isParentHere && count > 0) t.manage.childCount(n: count),
          ].join(' · '),
          style: const TextStyle(color: mutedColor),
        ),
        trailing: Wrap(
          spacing: 4,
          children: [
            if (user.isParentHere) _Badge(t.manage.parent),
            if (user.isStaffHere) _Badge(t.manage.staff),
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
        color: mist,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: lineColor),
      ),
      child: Text(
        text,
        style: const TextStyle(color: gatePurple, fontSize: 12),
      ),
    );
  }
}
