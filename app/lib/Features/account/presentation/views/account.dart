import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    await wipeLocalData(
      db: ref.read(appDatabaseProvider),
      file: await kitoDatabaseFile(),
      keys: ref.read(dbKeyStoreProvider),
    );
    ref.invalidate(appDatabaseProvider); // next login gets an empty database

    // There is no navigation here: the router notices the change and shows
    // Login by itself.
    await ref.read(authServiceProvider).signOut();
  }

  // "ref" is how we reach providers, such as the auth service.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(meProvider);
    final value = state.value;

    return Scaffold(
      backgroundColor: AppColors.night,
      appBar: const KitoAppBar(),
      // Center puts the column in the middle of the screen
      body: Center(
        child: Padding(
          // Space between the button and the screen edges
          padding: const EdgeInsets.all(24),
          child: Column(
            // Only as tall as its children, so it stays in the middle
            mainAxisSize: MainAxisSize.min,
            children: [
              // The name from /me: a spinner while loading, then the result
              if (value != null)
                Text(
                  value.displayName,
                  style: const TextStyle(color: AppColors.white, fontSize: 20),
                )
              else if (state.hasError)
                const Text(
                  'Could not load your profile',
                  style: TextStyle(color: AppColors.white),
                )
              else
                const CircularProgressIndicator(),
              const SizedBox(height: 24), // gap above the button
              OutlinedButton.icon(
                onPressed: () => _logOut(ref),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.white, // text and icon
                  side: const BorderSide(color: AppColors.white), // border
                  minimumSize: const Size.fromHeight(52), // full width
                ),
                icon: const Icon(Icons.logout),
                label: const Text('Log out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
