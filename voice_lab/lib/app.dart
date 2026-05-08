import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'features/record/record_screen.dart';

class VoiceLabApp extends StatelessWidget {
  const VoiceLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'voice_lab',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}

final _router = GoRouter(
  initialLocation: '/record',
  routes: [
    GoRoute(path: '/record', builder: (_, _) => const RecordScreen()),
  ],
);
