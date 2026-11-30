/// Pure-Dart theme preference (`'system'`, `'dark'`, `'light'`).
enum AppThemePreference {
  system('system', 'System'),
  dark('dark', 'Night Premiere'),
  light('light', 'Daylight Iris');

  const AppThemePreference(this.storageKey, this.displayLabel);

  final String storageKey;
  final String displayLabel;

  static AppThemePreference fromStorageKey(String? raw) {
    return switch (raw) {
      'dark' => AppThemePreference.dark,
      'light' => AppThemePreference.light,
      'system' => AppThemePreference.system,
      _ => AppThemePreference.dark,
    };
  }
}

/// Device-local viewer preferences persisted in `user_preferences`
/// (`DATABASE_DESIGN.md` §3.2.1).
final class UserPreferences {
  const UserPreferences({
    this.themePreference = AppThemePreference.dark,
    this.preferOriginalTitles = false,
    this.hideUnwatchedEpisodeSpoilers = true,
    this.preferredMetadataLocale = 'en-US',
    this.clientEditedAtMs = 0,
  });

  final AppThemePreference themePreference;
  final bool preferOriginalTitles;
  final bool hideUnwatchedEpisodeSpoilers;
  final String preferredMetadataLocale;
  final int clientEditedAtMs;

  UserPreferences copyWith({
    AppThemePreference? themePreference,
    bool? preferOriginalTitles,
    bool? hideUnwatchedEpisodeSpoilers,
    String? preferredMetadataLocale,
    int? clientEditedAtMs,
  }) {
    return UserPreferences(
      themePreference: themePreference ?? this.themePreference,
      preferOriginalTitles: preferOriginalTitles ?? this.preferOriginalTitles,
      hideUnwatchedEpisodeSpoilers:
          hideUnwatchedEpisodeSpoilers ?? this.hideUnwatchedEpisodeSpoilers,
      preferredMetadataLocale:
          preferredMetadataLocale ?? this.preferredMetadataLocale,
      clientEditedAtMs: clientEditedAtMs ?? this.clientEditedAtMs,
    );
  }
}
