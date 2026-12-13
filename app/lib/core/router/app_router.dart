import 'package:go_router/go_router.dart';
import 'package:kito/Features/PickupCode/presentation/views/pick_up_code_view.dart';
import 'package:kito/Features/account/presentation/views/account.dart';
import 'package:kito/Features/add/presentation/views/add.dart';
import 'package:kito/Features/auth/presentation/views/login.dart';
import 'package:kito/Features/auth/presentation/views/signup.dart';
import 'package:kito/Features/home/presentation/views/home.dart';
import 'package:kito/Features/qr/presentation/views/qr_code.dart';
import 'package:kito/core/router/app_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    // Outside the shell, so no bottom bar
    GoRoute(path: '/login', builder: (context, state) => const Login()),
    GoRoute(path: '/signup', builder: (context, state) => const Signup()),

    // One branch per tab; each keeps its own state
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const Home(),
              routes: [
                // Inside the Home tab, so the bottom bar stays
                GoRoute(
                  path: 'pickupCodeView',
                  // Sample data until the code comes from the API
                  builder: (context, state) => const PickUpCodeView(
                    childName: 'Full Name',
                    qrData: 'sample-pickup-code',
                    backupCode: '482915',
                    validUntil: '18:00',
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
            GoRoute(path: '/qr', builder: (context, state) => const QrCode()),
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
  ],
);
