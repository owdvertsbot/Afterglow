import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/afterglow_database.dart';
import '../data/repositories/drift_catalogue_repository.dart';
import '../data/repositories/drift_library_repository.dart';
import '../data/repositories/drift_preferences_repository.dart';
import '../domain/domain.dart';

/// Composition-root provider for the local SQLite [AfterglowDatabase].
///
/// Presentation and feature layers never import this file directly; they depend
/// only on pure-Dart domain models and application providers in
/// `tracking_providers.dart`.
final Provider<AfterglowDatabase> afterglowDatabaseProvider =
    Provider<AfterglowDatabase>((Ref ref) {
      final AfterglowDatabase db = AfterglowDatabase();
      ref.onDispose(() {
        db.close();
      });
      return db;
    });

final Provider<CatalogueRepository> catalogueRepositoryProvider =
    Provider<CatalogueRepository>((Ref ref) {
      return DriftCatalogueRepository(ref.watch(afterglowDatabaseProvider));
    });

/// Injectable local wall-clock calendar source (`M-5`), defaulting to
/// [DateTime.now] at runtime and overridable in golden/unit tests.
final Provider<DateTime Function()> currentLocalDateBuilderProvider =
    Provider<DateTime Function()>((Ref ref) => DateTime.now);

final Provider<LibraryRepository> libraryRepositoryProvider =
    Provider<LibraryRepository>((Ref ref) {
      return DriftLibraryRepository(
        ref.watch(afterglowDatabaseProvider),
        localDateClock: ref.watch(currentLocalDateBuilderProvider),
      );
    });

final Provider<PreferencesRepository> preferencesRepositoryProvider =
    Provider<PreferencesRepository>((Ref ref) {
      return DriftPreferencesRepository(ref.watch(afterglowDatabaseProvider));
    });
