import 'package:material_ui/material_ui.dart';

/// Media category for filtering in the Afterglow Showcase.
enum ShowcaseMediaKind {
  movie('Movie'),
  series('Series'),
  anime('Anime');

  const ShowcaseMediaKind(this.label);
  final String label;
}

/// Rich sample catalogue entry backed by real bundled TMDB / TVMaze theatrical
/// posters and `16:9` widescreen backdrops.
@immutable
class ShowcaseMediaItem {
  const ShowcaseMediaItem({
    required this.id,
    required this.title,
    required this.year,
    required this.kind,
    required this.genreAndRuntime,
    required this.creator,
    required this.rating,
    required this.posterAsset,
    this.backdropAsset,
    this.tagline,
    this.episodeCode,
    this.episodeTitle,
    this.progress,
    this.progressLabel,
    this.isUnderTwoHours = false,
  });

  final String id;
  final String title;
  final int year;
  final ShowcaseMediaKind kind;
  final String genreAndRuntime;
  final String creator;
  final double rating;
  final String posterAsset;
  final String? backdropAsset;
  final String? tagline;
  final String? episodeCode;
  final String? episodeTitle;
  final double? progress;
  final String? progressLabel;
  final bool isUnderTwoHours;
}

/// Curated sample catalogue & asset registry for the Afterglow v2.0 Showcase.
abstract final class ShowcaseArtwork {
  static const List<String> allAssetPaths = <String>[
    'assets/showcase/dune2_poster.jpg',
    'assets/showcase/dune2_backdrop.jpg',
    'assets/showcase/spiderverse_poster.jpg',
    'assets/showcase/spiderverse_backdrop.jpg',
    'assets/showcase/eeaao_poster.jpg',
    'assets/showcase/oppenheimer_poster.jpg',
    'assets/showcase/oppenheimer_backdrop.jpg',
    'assets/showcase/bladerunner_poster.jpg',
    'assets/showcase/bladerunner_backdrop.jpg',
    'assets/showcase/interstellar_poster.jpg',
    'assets/showcase/spirited_poster.jpg',
    'assets/showcase/severance_poster.jpg',
    'assets/showcase/severance_still.jpg',
    'assets/showcase/shogun_poster.jpg',
    'assets/showcase/shogun_still.jpg',
    'assets/showcase/arcane_poster.jpg',
    'assets/showcase/arcane_backdrop.jpg',
    'assets/showcase/arcane_still.jpg',
    'assets/showcase/frieren_poster.jpg',
    'assets/showcase/frieren_backdrop.jpg',
    'assets/showcase/thebear_poster.jpg',
    'assets/showcase/thebear_backdrop.jpg',
    'assets/showcase/thebear_still.jpg',
  ];

  static const List<ShowcaseMediaItem> catalogue = <ShowcaseMediaItem>[
    ShowcaseMediaItem(
      id: 'dune2',
      title: 'Dune: Part Two',
      year: 2024,
      kind: ShowcaseMediaKind.movie,
      genreAndRuntime: 'Sci-Fi • 2h 46m',
      creator: 'Denis Villeneuve',
      rating: 4.7,
      posterAsset: 'assets/showcase/dune2_poster.jpg',
      backdropAsset: 'assets/showcase/dune2_backdrop.jpg',
      tagline: 'Paul Atreides unites with Chani and the Fremen on a mythic campaign across Arrakis.',
    ),
    ShowcaseMediaItem(
      id: 'spiderverse',
      title: 'Spider-Man: Across the Spider-Verse',
      year: 2023,
      kind: ShowcaseMediaKind.movie,
      genreAndRuntime: 'Animation • 2h 20m',
      creator: 'Joaquim Dos Santos',
      rating: 4.8,
      posterAsset: 'assets/showcase/spiderverse_poster.jpg',
      backdropAsset: 'assets/showcase/spiderverse_backdrop.jpg',
      tagline: 'Miles Morales catapults across the Multiverse to confront an elite society of Spider-People.',
    ),
    ShowcaseMediaItem(
      id: 'eeaao',
      title: 'Everything Everywhere All at Once',
      year: 2022,
      kind: ShowcaseMediaKind.movie,
      genreAndRuntime: 'Sci-Fi Adventure • 2h 19m',
      creator: 'Daniel Kwan • Daniel Scheinert',
      rating: 4.6,
      posterAsset: 'assets/showcase/eeaao_poster.jpg',
      tagline: 'An exhausted laundromat owner fractures across parallel lives to save her daughter.',
    ),
    ShowcaseMediaItem(
      id: 'severance',
      title: 'Severance',
      year: 2022,
      kind: ShowcaseMediaKind.series,
      genreAndRuntime: 'Sci-Fi Thriller • 2 Seasons',
      creator: 'Dan Erickson • Ben Stiller',
      rating: 4.8,
      posterAsset: 'assets/showcase/severance_poster.jpg',
      backdropAsset: 'assets/showcase/severance_still.jpg',
      tagline: 'Lumon employees undergo a surgical procedure separating work memories from personal life.',
      episodeCode: 'S02 · E05',
      episodeTitle: "Trojan's Horse",
      progress: 0.50,
      progressLabel: '5 of 10 eps',
      isUnderTwoHours: true,
    ),
    ShowcaseMediaItem(
      id: 'frieren',
      title: "Frieren: Beyond Journey's End",
      year: 2023,
      kind: ShowcaseMediaKind.anime,
      genreAndRuntime: 'Anime Fantasy • 28 Eps',
      creator: 'Keiichiro Saito',
      rating: 4.9,
      posterAsset: 'assets/showcase/frieren_poster.jpg',
      backdropAsset: 'assets/showcase/frieren_backdrop.jpg',
      tagline: 'An elven mage reflects on mortality, memory, and friendship decades after defeating the Demon King.',
      episodeCode: 'S01 · E24',
      episodeTitle: 'Perfect Replicas',
      progress: 0.86,
      progressLabel: '24 of 28 eps',
      isUnderTwoHours: true,
    ),
    ShowcaseMediaItem(
      id: 'oppenheimer',
      title: 'Oppenheimer',
      year: 2023,
      kind: ShowcaseMediaKind.movie,
      genreAndRuntime: 'Biography • 3h 00m',
      creator: 'Christopher Nolan',
      rating: 4.6,
      posterAsset: 'assets/showcase/oppenheimer_poster.jpg',
      backdropAsset: 'assets/showcase/oppenheimer_backdrop.jpg',
      tagline: 'J. Robert Oppenheimer leads the Manhattan Project into the atomic age.',
    ),
    ShowcaseMediaItem(
      id: 'shogun',
      title: 'Shōgun',
      year: 2024,
      kind: ShowcaseMediaKind.series,
      genreAndRuntime: 'Historical Drama • 10 Eps',
      creator: 'Rachel Kondo • Justin Marks',
      rating: 4.7,
      posterAsset: 'assets/showcase/shogun_poster.jpg',
      backdropAsset: 'assets/showcase/shogun_still.jpg',
      episodeCode: 'S01 · E09',
      episodeTitle: 'Crimson Sky',
      progress: 0.90,
      progressLabel: '9 of 10 eps',
      isUnderTwoHours: true,
    ),
    ShowcaseMediaItem(
      id: 'bladerunner',
      title: 'Blade Runner 2049',
      year: 2017,
      kind: ShowcaseMediaKind.movie,
      genreAndRuntime: 'Neo-Noir Sci-Fi • 2h 44m',
      creator: 'Denis Villeneuve',
      rating: 4.6,
      posterAsset: 'assets/showcase/bladerunner_poster.jpg',
      backdropAsset: 'assets/showcase/bladerunner_backdrop.jpg',
      tagline: 'Officer K unearths a long-buried secret with the potential to plunge society into chaos.',
    ),
    ShowcaseMediaItem(
      id: 'arcane',
      title: 'Arcane',
      year: 2021,
      kind: ShowcaseMediaKind.anime,
      genreAndRuntime: 'Animated Action • 2 Seasons',
      creator: 'Christian Linke • Fortiche',
      rating: 4.8,
      posterAsset: 'assets/showcase/arcane_poster.jpg',
      backdropAsset: 'assets/showcase/arcane_still.jpg',
      episodeCode: 'S02 · E06',
      episodeTitle: 'The Message Hidden Within',
      progress: 0.67,
      progressLabel: '6 of 9 eps',
      isUnderTwoHours: true,
    ),
    ShowcaseMediaItem(
      id: 'interstellar',
      title: 'Interstellar',
      year: 2014,
      kind: ShowcaseMediaKind.movie,
      genreAndRuntime: 'Sci-Fi • 2h 49m',
      creator: 'Christopher Nolan',
      rating: 4.8,
      posterAsset: 'assets/showcase/interstellar_poster.jpg',
    ),
    ShowcaseMediaItem(
      id: 'thebear',
      title: 'The Bear',
      year: 2022,
      kind: ShowcaseMediaKind.series,
      genreAndRuntime: 'Drama • 32m eps',
      creator: 'Christopher Storer',
      rating: 4.5,
      posterAsset: 'assets/showcase/thebear_poster.jpg',
      backdropAsset: 'assets/showcase/thebear_still.jpg',
      episodeCode: 'S03 · E07',
      episodeTitle: 'Legacy',
      progress: 0.70,
      progressLabel: '7 of 10 eps',
      isUnderTwoHours: true,
    ),
    ShowcaseMediaItem(
      id: 'spirited',
      title: 'Spirited Away',
      year: 2001,
      kind: ShowcaseMediaKind.anime,
      genreAndRuntime: 'Anime Film • 2h 05m',
      creator: 'Hayao Miyazaki',
      rating: 4.9,
      posterAsset: 'assets/showcase/spirited_poster.jpg',
    ),
  ];

  static List<ShowcaseMediaItem> get spotlightItems => <ShowcaseMediaItem>[
    catalogue[0], // Dune: Part Two
    catalogue[1], // Spider-Man: Across the Spider-Verse
    catalogue[7], // Blade Runner 2049
  ];

  static List<ShowcaseMediaItem> get continueWatchingItems => catalogue
      .where((ShowcaseMediaItem item) => item.episodeCode != null)
      .toList(growable: false);
}
