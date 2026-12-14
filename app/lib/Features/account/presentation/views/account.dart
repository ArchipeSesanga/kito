import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/account/presentation/widgets/account_card.dart';
import 'package:kito/Features/account/presentation/widgets/centre_tile.dart';
import 'package:kito/Features/account/presentation/widgets/profile_header.dart';
import 'package:kito/Features/account/presentation/widgets/verify_email_card.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/db/local_database.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';

// ConsumerWidget is a StatelessWidget that can also read providers.
// It can be stateless because Riverpod rebuilds it when the profile arrives.
class Account extends ConsumerWidget {
  const new({super.key});

  /// Deletes this user's data from the phone, then signs out.
  Future<void> _logOut(WidgetRef ref) async {
    // Looked up first: this screen may be gone by the time we need them
    final auth = ref.read(authServiceProvider);
    final activeView = ref.read(activeViewControllerProvider.notifier);

    await wipeLocalData(
      db: ref.read(appDatabaseProvider),
      file: await kitoDatabaseFile(),
      keys: ref.read(dbKeyStoreProvider),
    );
    ref.invalidate(appDatabaseProvider); // next login gets an empty database

    // There is no navigation here: the router notices the change and shows
    // Login by itself.
    await auth.signOut();
    // After signing out, so the screens don't switch first
    await activeView.clear();
  }

  // "ref" is how we reach providers, such as the auth service.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      backgroundColor: AppColors.white,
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
            const Text(
              'Could not load your profile',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.danger),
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
                  activeThumbColor: AppColors.gatePurple,
                  title: const Text(
                    'Teacher view',
                    style: TextStyle(
                      color: AppColors.night,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: const Text(
                    'Register and scan instead of the parent screens',
                    style: TextStyle(color: AppColors.muted),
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
              title: 'Your centres',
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
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: () => _logOut(ref),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.night, // text and icon
              side: const BorderSide(color: AppColors.night), // border
              minimumSize: const Size.fromHeight(52), // full width
            ),
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
          ),
        ],
      ),
    );
  }
}
