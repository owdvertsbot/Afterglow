import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/application/tracking_providers.dart';
import '../core/domain/user_preferences.dart';
import '../design_system/design_system.dart';
import 'router/afterglow_router.dart';
import 'showcase/design_system_showcase_screen.dart';
import 'theme_mode_provider.dart';

/// Root production application shell for Afterglow (Milestone 2).
///
/// Wires *Night Premiere* (Dark) and *Daylight Iris* (Light) *Ultraviolet Cinema*
/// themes, persistent SQLite [UserPreferences], and [GoRouter] navigation.
class AfterglowApp extends ConsumerWidget {
  const AfterglowApp({super.key});

  static ThemeMode _resolveThemeMode(AppThemePreference pref) {
    return switch (pref) {
      AppThemePreference.dark => ThemeMode.dark,
      AppThemePreference.light => ThemeMode.light,
      AppThemePreference.system => ThemeMode.system,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GoRouter router = ref.watch(afterglowRouterProvider);
    final AsyncValue<UserPreferences> prefsAsync = ref.watch(
      userPreferencesProvider,
    );
    final ThemeMode fallbackTheme = ref.watch(themeModeProvider);
    final ThemeMode effectiveThemeMode = prefsAsync.maybeWhen(
      data: (UserPreferences prefs) => _resolveThemeMode(prefs.themePreference),
      orElse: () => fallbackTheme,
    );

    return MaterialApp.router(
      title: 'Afterglow',
      debugShowCheckedModeBanner: false,
      theme: AfterglowTheme.light(),
      darkTheme: AfterglowTheme.dark(),
      themeMode: effectiveThemeMode,
      routerConfig: router,
    );
  }
}

/// Self-contained Milestone 1 Design System Showcase wrapper preserved intact
/// for the Milestone 1 visual regression & design-token test suite.
class AfterglowShowcaseApp extends ConsumerWidget {
  const AfterglowShowcaseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'Afterglow Showcase',
      debugShowCheckedModeBanner: false,
      theme: AfterglowTheme.light(),
      darkTheme: AfterglowTheme.dark(),
      themeMode: themeMode,
      home: const DesignSystemShowcaseScreen(),
    );
  }
}
