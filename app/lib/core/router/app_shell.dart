import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/Features/messages/presentation/widgets/messages_icon.dart';
import 'package:kito/core/app_colors.dart';

/// Holds the bottom navigation bar around a set of screens.
class AppShell extends StatelessWidget {
  const new({
    super.key,
    required this.navigationShell,
    required this.destinations,
  });

  final StatefulNavigationShell navigationShell;

  /// One per branch, in the same order.
  final List<NavigationDestination> destinations;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.line,
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          // Tapping the current tab again returns to its first screen
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: destinations,
      ),
    );
  }
}

const parentDestinations = [
  NavigationDestination(
    icon: Icon(Icons.home_outlined),
    selectedIcon: Icon(Icons.home),
    label: 'Home',
  ),
  NavigationDestination(
    icon: Icon(Icons.add_circle_outline),
    selectedIcon: Icon(Icons.add_circle),
    label: 'Add delegate',
  ),
  NavigationDestination(
    icon: MessagesIcon(Icons.chat_bubble_outline),
    selectedIcon: MessagesIcon(Icons.chat_bubble),
    label: 'Messages',
  ),
  NavigationDestination(
    icon: Icon(Icons.person_outline),
    selectedIcon: Icon(Icons.person),
    label: 'Account',
  ),
];

/// Where each teacher tab goes, in the same order as [teacherDestinations].
const teacherPaths = ['/register', '/scan', '/manage', '/teacher/account'];

const teacherDestinations = [
  NavigationDestination(
    icon: Icon(Icons.how_to_reg_outlined),
    selectedIcon: Icon(Icons.how_to_reg),
    label: 'Register',
  ),
  NavigationDestination(icon: Icon(Icons.qr_code_scanner), label: 'Scan'),
  NavigationDestination(
    icon: Icon(Icons.manage_accounts_outlined),
    selectedIcon: Icon(Icons.manage_accounts),
    label: 'Manage',
  ),
  NavigationDestination(
    icon: Icon(Icons.person_outline),
    selectedIcon: Icon(Icons.person),
    label: 'Account',
  ),
];
