import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/account/providers/log_out.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/widgets/kito_button.dart';

/// Shown after sign-up until a crèche adds this user. The crèche finds them
/// by their App ID, so it is shown large with a Copy button.
///
/// There is no "go to Home" here: when /me shows a role, the router moves
/// them to the right screens by itself.
class NotLinked extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<NotLinked> createState() => _NotLinkedState();
}

class _NotLinkedState extends ConsumerState<NotLinked> {
  bool _checking = false;

  Future<void> _checkAgain() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _checking = true);
    try {
      // Asks the API for the profile again
      ref.invalidate(meProvider);
      final me = await ref.read(meProvider.future);
      if (me != null && me.memberships.isEmpty) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Not linked yet. Try again later.')),
        );
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not check. Are you online?')),
      );
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _copy(String appId) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: '@$appId'));
    messenger.showSnackBar(const SnackBar(content: Text('App ID copied')));
  }

  @override
  Widget build(BuildContext context) {
    final loggingOut = ref.watch(logOutProvider);
    final appId = ref.watch(meProvider).value?.appId;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            const Center(
              child: Image(
                image: AssetImage('assets/kitoLogo/appAndWeb/favicon-180.png'),
                height: 96,
                semanticLabel: 'Kito',
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              "You're not linked to a crèche yet",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.night,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ask your crèche to add you.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 16),
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.mist,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text(
                    'Your App ID',
                    style: TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    appId == null ? '…' : '@$appId',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.night,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: appId == null ? null : () => _copy(appId),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.gatePurple,
                    ),
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            KitoButton(
              label: 'Check again',
              isLoading: _checking,
              onPressed: _checkAgain,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: loggingOut
                  ? null // null disables the button
                  : () => ref.read(logOutProvider.notifier).logOut(),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.night,
                side: const BorderSide(color: AppColors.night),
                minimumSize: const Size.fromHeight(52),
              ),
              icon: const Icon(Icons.logout),
              label: const Text('Log out'),
            ),
          ],
        ),
      ),
    );
  }
}
