import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/design_system.dart';
import 'showcase/design_system_showcase_screen.dart';
import 'theme_mode_provider.dart';

/// Root application shell for Afterglow (Milestone 1).
///
/// Wires Concept B (*Curated Film Archive*) *Matte Studio* (Dark) and
/// *Archival Paper* (Light) themes into [MaterialApp] and mounts the
/// interactive [DesignSystemShowcaseScreen].
class AfterglowApp extends ConsumerWidget {
  const AfterglowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeMode themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Afterglow',
      debugShowCheckedModeBanner: false,
      theme: AfterglowTheme.light(),
      darkTheme: AfterglowTheme.dark(),
      themeMode: themeMode,
      home: const DesignSystemShowcaseScreen(),
    );
  }
}
