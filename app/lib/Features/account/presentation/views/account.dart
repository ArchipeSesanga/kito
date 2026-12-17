import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/account/presentation/widgets/account_card.dart';
import 'package:kito/Features/account/presentation/widgets/centre_tile.dart';
import 'package:kito/Features/account/presentation/widgets/language_tile.dart';
import 'package:kito/Features/account/presentation/widgets/profile_header.dart';
import 'package:kito/Features/account/presentation/widgets/log_out_button.dart';
import 'package:kito/Features/account/presentation/widgets/verify_email_card.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/core/api/api_error.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';
import 'package:kito/i18n/strings.g.dart';

// ConsumerWidget is a StatelessWidget that can also read providers.
// It can be stateless because Riverpod rebuilds it when the profile arrives.
class Account extends ConsumerWidget {
  const new({super.key});

  // "ref" is how we reach providers, such as the auth service.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final state = ref.watch(meProvider);
    final me = state.value;
    final active = ref.watch(activeViewControllerProvider).value;
    final email = ref.watch(authServiceProvider).currentUser?.email;

    // Admin has no screens in the app, so it is not listed
    final memberships = [
      for (final m in me?.memberships ?? const [])
        if (viewRoleOf(m.role) != null) m,
    ];
    final canSwitch = memberships.length > 1;

    // The switch is only for people who are both a teacher and a parent. For
    // each role, prefer the centre that is showing now
    final ordered = [
      ...memberships.where((m) => m.centreId == active?.centreId),
      ...memberships.where((m) => m.centreId != active?.centreId),
    ];
    final asTeacher = ordered
        .where((m) => viewRoleOf(m.role) == ViewRole.practitioner)
        .firstOrNull;
    final asParent = ordered
        .where((m) => viewRoleOf(m.role) == ViewRole.parent)
        .firstOrNull;

    return Scaffold(
      backgroundColor: night,
      appBar: const KitoAppBar(),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // A spinner while loading, then the profile
          if (me != null)
            AccountCard(
              children: [
                ProfileHeader(
                  displayName: me.displayName,
                  appId: me.appId,
                  email: email,
                ),
              ],
            )
          else if (state.hasError)
            Text(
              isNoSignal(state.error!)
                  ? t.common.cantConnect
                  : t.account.couldNotLoad,
              textAlign: TextAlign.center,
              style: const TextStyle(color: dangerColor),
            )
          else
            const Center(child: CircularProgressIndicator()),
          if (me != null)
            VerifyEmailCard(displayName: me.displayName, appId: me.appId),
          if (asTeacher != null && asParent != null) ...[
            const SizedBox(height: 16),
            AccountCard(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: gatePurple,
                  title: Text(
                    t.account.teacherView,
                    style: const TextStyle(
                      color: night,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    t.account.teacherViewExplain,
                    style: const TextStyle(color: mutedColor),
                  ),
                  value: active?.role == ViewRole.practitioner,
                  onChanged: (on) => ref
                      .read(activeViewControllerProvider.notifier)
                      .switchTo(on ? asTeacher : asParent),
                ),
              ],
            ),
          ],
          if (memberships.isNotEmpty) ...[
            const SizedBox(height: 16),
            AccountCard(
              title: t.account.yourCentres,
              children: [
                for (final membership in memberships)
                  CentreTile(
                    membership: membership,
                    selected:
                        canSwitch &&
                        active?.centreId == membership.centreId &&
                        active?.role == viewRoleOf(membership.role),
                    onTap: canSwitch
                        ? () => ref
                              .read(activeViewControllerProvider.notifier)
                              .switchTo(membership)
                        : null,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          const AccountCard(children: [LanguageTile()]),
          const SizedBox(height: 32),
          const LogOutButton(),
        ],
      ),
    );
  }
}
