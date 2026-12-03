import 'package:flutter/material.dart';

import 'core/navigation/app_router.dart';
import 'core/theme/doink_theme.dart';

class DoinkApp extends StatelessWidget {
  const DoinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'DOINK',
      debugShowCheckedModeBanner: false,
      theme: DoinkTheme.dark,
      routerConfig: appRouter,
    );
  }
}
