import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'presentation/providers/app_providers.dart';
import 'presentation/screens/home_screen.dart';

class MarkDayApp extends ConsumerWidget {
  const MarkDayApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final useDarkChrome = ref.watch(darkChromeProvider);

    return MaterialApp(
      title: 'MarkDay',
      debugShowCheckedModeBanner: false,
      themeMode: useDarkChrome ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        brightness: Brightness.light,
        colorSchemeSeed: const Color(0xFFE86F3A),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F4F1),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFFFFB74D),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0E0B14),
        cardColor: const Color(0xFF191423),
      ),
      home: const HomeScreen(),
    );
  }
}
