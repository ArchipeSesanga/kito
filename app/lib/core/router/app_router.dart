import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/Features/PickupCode/presentation/views/new_pick_up_code.dart';
import 'package:kito/Features/PickupCode/presentation/views/my_code_view.dart';
import 'package:kito/Features/account/presentation/views/account.dart';
import 'package:kito/Features/account/presentation/views/complete_profile.dart';
import 'package:kito/Features/account/presentation/views/not_linked.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/add/presentation/views/add.dart';
import 'package:kito/Features/auth/presentation/views/login.dart';
import 'package:kito/Features/auth/presentation/views/signup.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/Features/home/presentation/views/home.dart';
import 'package:kito/Features/manage/presentation/views/add_child_screen.dart';
import 'package:kito/Features/manage/presentation/views/manage.dart';
import 'package:kito/Features/messages/presentation/views/messages.dart';
import 'package:kito/Features/qr/presentation/views/pickup_scanner_screen.dart';
import 'package:kito/Features/register/presentation/views/register.dart';
import 'package:kito/core/router/app_shell.dart';

/// The app's routes. Signed-out users only see login and sign up. Signed-in
/// users see the parent or the teacher screens, following the active view.
final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authServiceProvider);

  // Makes the router run "redirect" again after signing in or out, after
  // switching view, or when the profile arrives
  final changed = ValueNotifier<int>(0);
  final subscription = auth.userChanges().listen((_) => changed.value++);
  ref.listen(activeViewControllerProvider, (_, _) => changed.value++);
  ref.listen(meProvider, (_, _) => changed.value++);
  ref.listen(signingUpProvider, (_, _) => changed.value++);

  final router = GoRouter(
    initialLocation: '/login',
    refreshListenable: changed,
    // Returns where to go instead, or null to stay
    redirect: (context, state) {
      final signedIn = auth.currentUser != null;
      final location = state.matchedLocation;
      final onAuthScreen = location == '/login' || location == '/signup';

      if (!signedIn) return onAuthScreen ? null : '/login';

      // Signed in with Google for the first time: Kito still needs a name and
      // an App ID
      if (isMissingProfile(ref.read(meProvider).error) &&
          !ref.read(signingUpProvider)) {
        return location == '/complete-profile' ? null : '/complete-profile';
      }

      // Signed up, but no crèche has added them yet. Only when the profile
      // has loaded: offline, we keep showing what they saw last time.
      final me = ref.read(meProvider).value;
      final notLinked =
          me != null && !me.memberships.any((m) => viewRoleOf(m.role) != null);
      if (notLinked) return location == '/not-linked' ? null : '/not-linked';

      // Which screens to show. Not a permission check.
      final view = ref.read(activeViewControllerProvider).value;
      final teacher = view?.role == ViewRole.practitioner;
      final onTeacherScreen =
          location == '/register' ||
          location == '/scan' ||
          location.startsWith('/manage') ||
          location.startsWith('/teacher/');

      // Each set of screens opens on its first tab
      if (onAuthScreen ||
          location == '/not-linked' ||
          location == '/complete-profile' ||
          teacher != onTeacherScreen) {
        return teacher ? '/register' : '/home';
      }
      return null;
    },
    routes: [
      // Outside the shell, so no bottom bar
      GoRoute(path: '/login', builder: (context, state) => const Login()),
      GoRoute(path: '/signup', builder: (context, state) => const Signup()),
      GoRoute(
        path: '/complete-profile',
        builder: (context, state) => const CompleteProfile(),
      ),
      GoRoute(
        path: '/not-linked',
        builder: (context, state) => const NotLinked(),
      ),

      // The parent screens. One branch per tab; each keeps its own state
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(
          navigationShell: navigationShell,
          destinations: parentDestinations,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const Home(),
                routes: [
                  // Inside the Home tab, so the bottom bar stays
                  GoRoute(
                    path: 'code/:codeId',
                    builder: (context, state) =>
                        MyCodeView(codeId: state.pathParameters['codeId']!),
                  ),
                  GoRoute(
                    path: 'pickupCode/:childId',
                    builder: (context, state) => NewPickupCode(
                      childId: state.pathParameters['childId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/add', builder: (context, state) => const Add()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/messages',
                builder: (context, state) => const Messages(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/account',
                builder: (context, state) => const Account(),
              ),
            ],
          ),
        ],
      ),

      // The teacher screens
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(
          navigationShell: navigationShell,
          destinations: teacherDestinations,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/register',
                builder: (context, state) => const Register(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/scan',
                builder: (context, state) => const PickupScannerScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/manage',
                builder: (context, state) => const Manage(),
                routes: [
                  // Inside the Manage tab, so the bottom bar stays
                  GoRoute(
                    path: 'add',
                    builder: (context, state) =>
                        AddChildScreen(parent: state.extra as ChosenParent?),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/teacher/account',
                builder: (context, state) => const Account(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    subscription.cancel();
    router.dispose();
    changed.dispose();
  });
  return router;
});
