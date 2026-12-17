import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/Features/messages/presentation/widgets/messages_icon.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';

/// Holds the bottom navigation bar around a set of screens.
class AppShell extends StatelessWidget {
  const new({
    super.key,
    required this.navigationShell,
    required this.destinations,
  });

  final StatefulNavigationShell navigationShell;

  /// One per branch, in the same order.
  final List<NavigationDestination> Function(Translations t) destinations;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        backgroundColor: white,
        indicatorColor: lineColor,
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          // Tapping the current tab again returns to its first screen
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: destinations(context.t),
      ),
    );
  }
}

List<NavigationDestination> parentDestinations(Translations t) => [
  NavigationDestination(
    icon: const Icon(Icons.home_outlined),
    selectedIcon: const Icon(Icons.home),
    label: t.nav.home,
  ),
  NavigationDestination(
    icon: const Icon(Icons.add_circle_outline),
    selectedIcon: const Icon(Icons.add_circle),
    label: t.nav.addDelegate,
  ),
  NavigationDestination(
    icon: const MessagesIcon(Icons.chat_bubble_outline),
    selectedIcon: const MessagesIcon(Icons.chat_bubble),
    label: t.nav.messages,
  ),
  NavigationDestination(
    icon: const Icon(Icons.person_outline),
    selectedIcon: const Icon(Icons.person),
    label: t.nav.account,
  ),
];

/// Where each teacher tab goes, in the same order as [teacherDestinations].
const teacherPaths = ['/register', '/scan', '/manage', '/teacher/account'];

List<NavigationDestination> teacherDestinations(Translations t) => [
  NavigationDestination(
    icon: const Icon(Icons.how_to_reg_outlined),
    selectedIcon: const Icon(Icons.how_to_reg),
    label: t.nav.register,
  ),
  NavigationDestination(
    icon: const Icon(Icons.qr_code_scanner),
    label: t.nav.scan,
  ),
  NavigationDestination(
    icon: const Icon(Icons.manage_accounts_outlined),
    selectedIcon: const Icon(Icons.manage_accounts),
    label: t.nav.manage,
  ),
  NavigationDestination(
    icon: const Icon(Icons.person_outline),
    selectedIcon: const Icon(Icons.person),
    label: t.nav.account,
  ),
];
