import 'package:flutter/material.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const StanleyApp());
}

class StanleyApp extends StatelessWidget {
  const StanleyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stanley',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: const ThemePreview(),
    );
  }
}

class ThemePreview extends StatelessWidget {
  const ThemePreview({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: const Text('Stanley')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Balance',
                style: AppText.body.copyWith(color: c.textSecondary)),
            const Text('USD 1,240.50', style: AppText.display),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
                onPressed: () {}, child: const Text('Add to wallet')),
          ],
        ),
      ),
    );
  }
}