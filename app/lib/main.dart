import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme/liscolite_theme.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const ProviderScope(child: LiscoliteApp()));
}

class LiscoliteApp extends ConsumerWidget {
  const LiscoliteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final accent = ref.watch(accentColorProvider);

    return MaterialApp(
      title: 'Liscolite',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: LiscoliteTheme.light(accent),
      darkTheme: LiscoliteTheme.dark(accent),
      home: const HomeScreen(),
    );
  }
}
