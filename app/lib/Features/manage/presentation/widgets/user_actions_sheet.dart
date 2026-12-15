import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/manage/presentation/widgets/initials_avatar.dart';
import 'package:kito/Features/manage/presentation/widgets/send_message_dialog.dart';
import 'package:kito/Features/manage/presentation/widgets/user_card.dart';
import 'package:kito/Features/manage/providers/manage_providers.dart';
import 'package:kito/Features/register/providers/sync_controller.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/app_colors.dart';

/// Opens the actions for one user, from the Users tab.
Future<void> showUserActions(
  BuildContext context, {
  required String centreId,
  required CentreUser user,
}) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: AppColors.white,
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
      SnackBar(content: Text('Message sent to ${user.displayName}')),
    );
    if (navigator.mounted) navigator.pop();
  }

  Future<void> _removeFromKito(BuildContext context, WidgetRef ref) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${user.displayName} from Kito?'),
        content: const Text(
          'Their children stay at the crèche. This parent will no longer see '
          'them, and their pickup codes that are still valid are cancelled.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Remove'),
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
      done: 'Removed from Kito',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(manageSignalProvider);
    final isAdmin = ref.watch(isAdminHereProvider(centreId));
    final isMe = ref.watch(meProvider).value?.id == user.id;
    final isPractitioner = user.rolesHere.contains('Practitioner');

    return SafeArea(
      // Scrolls when there is little room, like when the keyboard is open
      child: SingleChildScrollView(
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
              const ListTile(
                leading: Icon(Icons.wifi_off, color: AppColors.danger),
                title: Text('This needs signal'),
              ),
            ListTile(
              enabled: online,
              leading: const Icon(Icons.child_care),
              title: const Text('Add child for this user'),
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
                title: const Text('Send a message'),
                onTap: () => _sendMessage(context),
              ),
            if (user.isParentHere)
              ListTile(
                enabled: online,
                leading: const Icon(
                  Icons.person_remove_outlined,
                  color: AppColors.danger,
                ),
                title: const Text('Remove from Kito'),
                onTap: () => _removeFromKito(context, ref),
              ),
            if (isAdmin && !isPractitioner)
              ListTile(
                enabled: online,
                leading: const Icon(Icons.badge_outlined),
                title: const Text('Make staff'),
                onTap: () => _run(
                  context,
                  ref,
                  action: () =>
                      ref.manage((api) => api.makeStaff(centreId, user.id)),
                  done: '${user.displayName} is now staff',
                ),
              ),
            // An admin can't remove themselves (the API refuses it too)
            if (isAdmin && isPractitioner && !isMe)
              ListTile(
                enabled: online,
                leading: const Icon(Icons.no_accounts_outlined),
                title: const Text('Remove staff'),
                onTap: () => _run(
                  context,
                  ref,
                  action: () =>
                      ref.manage((api) => api.removeStaff(centreId, user.id)),
                  done: '${user.displayName} is no longer staff',
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
