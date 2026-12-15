import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/account/providers/log_out.dart';
import 'package:kito/core/app_colors.dart';

/// Logs out. Asks first when something recorded here has not been sent yet,
/// because logging out deletes it.
class LogOutButton extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loggingOut = ref.watch(logOutProvider);

    return OutlinedButton.icon(
      onPressed: loggingOut
          ? null // null disables the button
          : () => _logOut(context, ref),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.white, // text and icon
        side: const BorderSide(color: AppColors.danger), // border
        backgroundColor: AppColors.sparkOrange,
        minimumSize: const Size.fromHeight(52), // full width
      ),
      icon: const Icon(Icons.logout),
      // Sending the last records can take a few seconds
      label: Text(loggingOut ? 'Logging out…' : 'Log out'),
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
        title: const Text('Not everything has been sent'),
        content: Text(
          'Check-ins, check-outs or pickups for '
          '${unsent == 1 ? '1 child' : '$unsent children'} are only on this '
          'phone. If you log out now, they will be lost.\n\n'
          'Connect to the internet and try again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Stay logged in'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Log out anyway'),
          ),
        ],
      ),
    );
    if (sure == true) await controller.logOut(discardUnsent: true);
  }
}
