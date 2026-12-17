import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/core/widgets/initials_avatar.dart';
import 'package:kito/Features/manage/presentation/widgets/send_message_dialog.dart';
import 'package:kito/Features/manage/presentation/widgets/user_card.dart';
import 'package:kito/Features/manage/providers/manage_providers.dart';
import 'package:kito/Features/register/providers/sync_controller.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';

/// Opens the actions for one user, from the Users tab.
Future<void> showUserActions(
  BuildContext context, {
  required String centreId,
  required CentreUser user,
}) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: white,
  builder: (_) => UserActionsSheet(centreId: centreId, user: user),
);

/// What staff can do with one user. Admin-only actions are hidden for other
/// staff, but the API checks the role again anyway.
class UserActionsSheet extends ConsumerWidget {
  const new({super.key, required this.centreId, required this.user});

  final String centreId;
  final CentreUser user;

  /// Runs one action, then closes the sheet and says how it went.
  Future<void> _run(
    BuildContext context,
    WidgetRef ref, {
    required Future<void> Function() action,
    required String done,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await action();
      refreshManage(ref, centreId);
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(manageErrorText(error))));
    }
    if (navigator.mounted) navigator.pop();
  }

  Future<void> _sendMessage(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final sent = await showDialog<bool>(
      context: context,
      barrierDismissible: false, // a stray tap would lose the text
      builder: (_) => SendMessageDialog(centreId: centreId, user: user),
    );
    if (sent != true) return;
    messenger.showSnackBar(
      SnackBar(content: Text(t.manage.messageSent(name: user.displayName))),
    );
    if (navigator.mounted) navigator.pop();
  }

  Future<void> _removeFromKito(BuildContext context, WidgetRef ref) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.manage.removeQuestion(name: user.displayName)),
        content: Text(t.manage.removeExplain),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.common.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: dangerColor),
            child: Text(t.common.remove),
          ),
        ],
      ),
    );
    if (sure != true || !context.mounted) return;

    await _run(
      context,
      ref,
      action: () async {
        await ref.manage((api) => api.removeParent(centreId, user.id));
        // The phone must learn about the cancelled codes. Not awaited.
        unawaited(ref.read(syncControllerProvider.notifier).sync(centreId));
      },
      done: t.manage.removed,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final online = ref.watch(manageSignalProvider);
    final isAdmin = ref.watch(isAdminHereProvider(centreId));
    final isMe = ref.watch(meProvider).value?.id == user.id;
    final isPractitioner = user.rolesHere.contains('Practitioner');

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: InitialsAvatar(name: user.displayName),
            title: Text(
              user.displayName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('@${user.appId}'),
          ),
          const Divider(height: 1),
          if (!online)
            ListTile(
              leading: const Icon(Icons.wifi_off, color: dangerColor),
              title: Text(t.common.needsSignal),
            ),
          ListTile(
            enabled: online,
            leading: const Icon(Icons.child_care),
            title: Text(t.manage.addChildForUser),
            onTap: () {
              Navigator.pop(context);
              context.push(
                '/manage/add',
                extra: (
                  id: user.id,
                  displayName: user.displayName,
                  appId: user.appId,
                ),
              );
            },
          ),
          // Teachers have no Messages tab, unless they are also a parent
          if (!isPractitioner || user.isParentHere)
            ListTile(
              enabled: online,
              leading: const Icon(Icons.chat_bubble_outline),
              title: Text(t.manage.sendMessage),
              onTap: () => _sendMessage(context),
            ),
          if (user.isParentHere)
            ListTile(
              enabled: online,
              leading: const Icon(
                Icons.person_remove_outlined,
                color: dangerColor,
              ),
              title: Text(t.manage.removeFromKito),
              onTap: () => _removeFromKito(context, ref),
            ),
          if (isAdmin && !isPractitioner)
            ListTile(
              enabled: online,
              leading: const Icon(Icons.badge_outlined),
              title: Text(t.manage.makeStaff),
              onTap: () => _run(
                context,
                ref,
                action: () =>
                    ref.manage((api) => api.makeStaff(centreId, user.id)),
                done: t.manage.nowStaff(name: user.displayName),
              ),
            ),
          // An admin can't remove themselves (the API refuses it too)
          if (isAdmin && isPractitioner && !isMe)
            ListTile(
              enabled: online,
              leading: const Icon(Icons.no_accounts_outlined),
              title: Text(t.manage.removeStaff),
              onTap: () => _run(
                context,
                ref,
                action: () =>
                    ref.manage((api) => api.removeStaff(centreId, user.id)),
                done: t.manage.noLongerStaff(name: user.displayName),
              ),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
