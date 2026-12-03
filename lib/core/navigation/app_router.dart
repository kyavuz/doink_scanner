import 'package:go_router/go_router.dart';

import '../../features/collection/presentation/collection_screen.dart';
import '../../features/history/presentation/history_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/scanner/presentation/scanner_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/shell/presentation/main_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
        GoRoute(
            path: '/scanner',
            builder: (context, state) => const ScannerScreen()),
        GoRoute(
            path: '/collection',
            builder: (context, state) => const CollectionScreen()),
        GoRoute(
            path: '/history',
            builder: (context, state) => const HistoryScreen()),
        GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen()),
      ],
    ),
  ],
);
