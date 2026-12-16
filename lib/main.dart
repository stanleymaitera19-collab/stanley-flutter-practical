import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/dashboard_repository.dart';
import 'debug_flags.dart';
import 'screens/dashboard_screen.dart';
import 'state/dashboard_controller.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const StanleyApp());
}

class StanleyApp extends StatelessWidget {
  const StanleyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DebugFlags()),
        ChangeNotifierProvider(
          create: (ctx) => DashboardController(
            MockDashboardRepository(ctx.read<DebugFlags>()),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Stanley',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: const DashboardScreen(),
      ),
    );
  }
}