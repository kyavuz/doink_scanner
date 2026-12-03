import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  static const _locations = [
    '/',
    '/scanner',
    '/collection',
    '/history',
    '/settings'
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final selectedIndex = _locations.indexOf(location).clamp(0, 4).toInt();

    return Scaffold(
      body: SafeArea(child: child),
      bottomNavigationBar: NavigationBar(
        height: 68,
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => context.go(_locations[index]),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.grid_view_rounded), label: 'HOME'),
          NavigationDestination(
              icon: Icon(Icons.center_focus_strong), label: 'SCAN'),
          NavigationDestination(
              icon: Icon(Icons.collections_bookmark_outlined),
              label: 'COLLECTION'),
          NavigationDestination(icon: Icon(Icons.history), label: 'HISTORY'),
          NavigationDestination(icon: Icon(Icons.tune), label: 'SETTINGS'),
        ],
      ),
    );
  }
}
