import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/home/providers/my_children_provider.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/widgets/kito_button.dart';
import 'package:kito/i18n/strings.g.dart';

/// Shown in the "My children" tab until a crèche adds this user. The crèche
/// finds them by their App ID, so it is shown large with a Copy button.
///
/// The rest of the app works without a crèche, because they may only collect
/// children for someone else.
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
      ref.invalidate(myChildrenProvider);
      final me = await ref.read(meProvider.future);
      if (isNotLinked(me)) {
        messenger.showSnackBar(SnackBar(content: Text(t.home.stillNotLinked)));
      }
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.home.couldNotCheck)));
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _copy(String appId) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: '@$appId'));
    messenger.showSnackBar(SnackBar(content: Text(t.home.appIdCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final appId = ref.watch(meProvider).value?.appId;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          t.home.notLinkedTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          t.home.notLinkedExplain,
          textAlign: TextAlign.center,
          style: const TextStyle(color: lineColor, fontSize: 16),
        ),
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: mist,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(t.home.yourAppId, style: const TextStyle(color: mutedColor)),
              const SizedBox(height: 4),
              Text(
                appId == null ? '…' : '@$appId',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: night,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: appId == null ? null : () => _copy(appId),
                style: TextButton.styleFrom(foregroundColor: gatePurple),
                icon: const Icon(Icons.copy),
                label: Text(t.home.copy),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        KitoButton(
          label: t.home.checkAgain,
          isLoading: _checking,
          onPressed: _checkAgain,
        ),
      ],
    );
  }
}
