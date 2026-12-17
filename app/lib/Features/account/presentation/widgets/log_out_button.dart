import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/account/providers/log_out.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';

/// Logs out. Asks first when something recorded here has not been sent yet,
/// because logging out deletes it.
class LogOutButton extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final loggingOut = ref.watch(logOutProvider);

    return OutlinedButton.icon(
      onPressed: loggingOut
          ? null // null disables the button
          : () => _logOut(context, ref),
      style: OutlinedButton.styleFrom(
        foregroundColor: white, // text and icon
        side: const BorderSide(color: dangerColor), // border
        backgroundColor: sparkOrange,
        minimumSize: const Size.fromHeight(52), // full width
      ),
      icon: const Icon(Icons.logout),
      // Sending the last records can take a few seconds
      label: Text(loggingOut ? t.account.loggingOut : t.account.logOut),
    );
  }

  Future<void> _logOut(BuildContext context, WidgetRef ref) async {
    // Looked up first: this button is gone once the user is signed out
    final controller = ref.read(logOutProvider.notifier);

    final unsent = await controller.logOut();
    if (unsent == 0 || !context.mounted) return;

    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.account.unsentTitle),
        content: Text(t.account.unsent(n: unsent)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.account.stayLoggedIn),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: dangerColor),
            child: Text(t.account.logOutAnyway),
          ),
        ],
      ),
    );
    if (sure == true) await controller.logOut(discardUnsent: true);
  }
}
