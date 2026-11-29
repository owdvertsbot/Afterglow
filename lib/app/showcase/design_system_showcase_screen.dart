import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../theme_mode_provider.dart';
import 'showcase_artwork.dart';

enum _WatchlistPreviewMode { saved, empty, loading }

enum _HeaderOverlay { none, profile, studio }

/// Final Milestone 1 Afterglow (*Ultraviolet Cinema*) Design System & Showcase.
///
/// Represents the locked Milestone 1 product & visual decisions consistently:
/// 1. Provisionally approved 90/10 neutral-to-ultraviolet colour architecture
///    (*Night Premiere* `#0A0A0E` Dark & *Daylight Iris* `#F6F6FA` Light)
/// 2. Unobstructed integrated `16:9` cinematic Hero Spotlight stage + portrait
///    `2:3` posters across all movie, series, and curated collection cards
/// 3. Locked 4-destination primary navigation (`Home`, `Search`, `Watchlist`,
///    `Library`) with `Profile` accessible through the top-right avatar.
class DesignSystemShowcaseScreen extends ConsumerStatefulWidget {
  const DesignSystemShowcaseScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  ConsumerState<DesignSystemShowcaseScreen> createState() =>
      _DesignSystemShowcaseScreenState();
}

class _DesignSystemShowcaseScreenState
    extends ConsumerState<DesignSystemShowcaseScreen> {
  late int _selectedTab = widget.initialTab;
  _HeaderOverlay _overlay = _HeaderOverlay.none;
  int _spotlightIndex = 0;
  String _homeCategory = 'For You';
  String _searchCategory = 'All';
  String _searchQuery = '';
  _WatchlistPreviewMode _watchlistMode = _WatchlistPreviewMode.saved;
  String _libraryFilter = 'All';
  bool _preferOriginalTitles = true;
  bool _veilUnwatchedSpoilers = true;

  late final TextEditingController _searchController = TextEditingController();

  final Set<String> _watchlistedIds = <String>{
    'dune2',
    'eeaao',
    'severance',
    'frieren',
  };
  final Set<String> _watchedLibraryIds = <String>{
    'spiderverse',
    'oppenheimer',
    'bladerunner',
    'spirited',
  };
  final Set<String> _favouriteIds = <String>{'dune2', 'frieren', 'spirited'};
  final Set<String> _completedEpisodeIds = <String>{};

  static const List<AfterglowDestination> _destinations =
      <AfterglowDestination>[
        AfterglowDestination(
          label: 'Home',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
        ),
        AfterglowDestination(
          label: 'Search',
          icon: Icons.search_rounded,
          selectedIcon: Icons.manage_search_rounded,
        ),
        AfterglowDestination(
          label: 'Watchlist',
          icon: Icons.bookmark_border_rounded,
          selectedIcon: Icons.bookmark_rounded,
        ),
        AfterglowDestination(
          label: 'Library',
          icon: Icons.video_library_outlined,
          selectedIcon: Icons.video_library_rounded,
        ),
      ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleWatchlist(String id) {
    setState(() {
      if (_watchlistedIds.contains(id)) {
        _watchlistedIds.remove(id);
      } else {
        _watchlistedIds.add(id);
      }
    });
  }

  void _toggleEpisodeComplete(String id) {
    setState(() {
      if (_completedEpisodeIds.contains(id)) {
        _completedEpisodeIds.remove(id);
      } else {
        _completedEpisodeIds.add(id);
      }
    });
  }

  void _jumpToSearchWithQuery(String query) {
    setState(() {
      _overlay = _HeaderOverlay.none;
      _selectedTab = 1;
      _searchQuery = query;
      _searchController.text = query;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    final bool isDark = colors.brightness == Brightness.dark;
    final Size viewportSize = MediaQuery.sizeOf(context);
    final AfterglowLayoutSize layoutTier = AfterglowSpacing.layoutSizeForWidth(
      viewportSize.width,
    );
    final bool hasExpandedSidebar = layoutTier == AfterglowLayoutSize.expanded;

    final String expandedTitle = switch (_overlay) {
      _HeaderOverlay.profile => 'Profile & Preferences',
      _HeaderOverlay.studio => 'Design System Studio',
      _HeaderOverlay.none => switch (_selectedTab) {
        0 => 'Tonight on Afterglow',
        1 => 'Search Cinema & TV',
        2 => 'Your Watchlist',
        _ => 'Personal Library',
      },
    };

    return AdaptiveScaffold(
      destinations: _destinations,
      selectedIndex: _overlay == _HeaderOverlay.none ? _selectedTab : -1,
      onDestinationSelected: (int index) {
        setState(() {
          _overlay = _HeaderOverlay.none;
          _selectedTab = index;
        });
      },
      appBar: AppBar(
        titleSpacing: AfterglowSpacing.screenGutterForWidth(viewportSize.width),
        title: hasExpandedSidebar
            ? Text(
                expandedTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.headlineScreen,
              )
            : const AfterglowBrandLockup(),
        actions: <Widget>[
          AfterglowIconButton(
            icon: Icons.tune_rounded,
            semanticLabel: 'Open design system studio',
            isActive: _overlay == _HeaderOverlay.studio,
            onPressed: () {
              setState(() {
                _overlay = _overlay == _HeaderOverlay.studio
                    ? _HeaderOverlay.none
                    : _HeaderOverlay.studio;
              });
            },
          ),
          AfterglowIconButton(
            icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            semanticLabel: isDark
                ? 'Switch to Daylight Iris light theme'
                : 'Switch to Night Premiere dark theme',
            onPressed: () {
              ref
                  .read(themeModeProvider.notifier)
                  .select(isDark ? ThemeMode.light : ThemeMode.dark);
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: AfterglowSpacing.xs),
            child: AfterglowAvatarButton(
              semanticLabel: 'Open profile',
              isActive: _overlay == _HeaderOverlay.profile,
              onPressed: () {
                setState(() {
                  _overlay = _overlay == _HeaderOverlay.profile
                      ? _HeaderOverlay.none
                      : _HeaderOverlay.profile;
                });
              },
            ),
          ),
        ],
      ),
      sidebarHeader: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AfterglowBrandLockup(),
          SizedBox(height: AfterglowSpacing.xs),
          AfterglowBadge(label: 'MOVIES • SERIES • ANIME'),
        ],
      ),
      sidebarFooter: AfterglowSurfaceCard(
        tone: AfterglowSurfaceTone.subtle,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          children: <Widget>[
            Icon(
              isDark ? Icons.nights_stay_rounded : Icons.wb_sunny_rounded,
              size: 15,
              color: colors.textSecondary,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                isDark ? 'NIGHT PREMIERE • #0A0A0E' : 'DAYLIGHT IRIS • #F6F6FA',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.metaTabular.copyWith(
                  fontSize: 10.5,
                  letterSpacing: 0.0,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
      body: AfterglowAmbientStage(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AfterglowSpacing.maxContentWidth,
            ),
            child: switch (_overlay) {
              _HeaderOverlay.profile => _ProfileShowcaseView(
                layoutTier: layoutTier,
                themeMode: themeMode,
                watchedCount: _watchedLibraryIds.length,
                watchlistCount: _watchlistedIds.length,
                inProgressCount: ShowcaseArtwork.continueWatchingItems.length,
                preferOriginalTitles: _preferOriginalTitles,
                veilUnwatchedSpoilers: _veilUnwatchedSpoilers,
                onSelectThemeMode: (ThemeMode mode) {
                  ref.read(themeModeProvider.notifier).select(mode);
                },
                onToggleOriginalTitles: (bool v) =>
                    setState(() => _preferOriginalTitles = v),
                onToggleSpoilerVeil: (bool v) =>
                    setState(() => _veilUnwatchedSpoilers = v),
                onOpenStudio: () =>
                    setState(() => _overlay = _HeaderOverlay.studio),
              ),
              _HeaderOverlay.studio => _DesignSystemStudioView(
                layoutTier: layoutTier,
                viewportSize: viewportSize,
                themeMode: themeMode,
                watchlistedIds: _watchlistedIds,
                completedEpisodeIds: _completedEpisodeIds,
                onSelectThemeMode: (ThemeMode mode) {
                  ref.read(themeModeProvider.notifier).select(mode);
                },
                onToggleWatchlist: _toggleWatchlist,
                onToggleEpisodeComplete: _toggleEpisodeComplete,
              ),
              _HeaderOverlay.none => switch (_selectedTab) {
                0 => _HomeExperienceView(
                  layoutTier: layoutTier,
                  spotlightIndex: _spotlightIndex,
                  selectedCategory: _homeCategory,
                  watchlistedIds: _watchlistedIds,
                  completedEpisodeIds: _completedEpisodeIds,
                  onSelectSpotlight: (int i) =>
                      setState(() => _spotlightIndex = i),
                  onSelectCategory: (String cat) =>
                      setState(() => _homeCategory = cat),
                  onToggleWatchlist: _toggleWatchlist,
                  onToggleEpisodeComplete: _toggleEpisodeComplete,
                  onOpenMoodSearch: _jumpToSearchWithQuery,
                  onOpenWatchlistTab: () => setState(() => _selectedTab = 2),
                ),
                1 => _InstantSearchView(
                  layoutTier: layoutTier,
                  controller: _searchController,
                  query: _searchQuery,
                  selectedCategory: _searchCategory,
                  watchlistedIds: _watchlistedIds,
                  onQueryChanged: (String value) =>
                      setState(() => _searchQuery = value),
                  onSelectQuickQuery: (String value) {
                    _searchController.text = value;
                    setState(() => _searchQuery = value);
                  },
                  onSelectCategory: (String cat) =>
                      setState(() => _searchCategory = cat),
                  onToggleWatchlist: _toggleWatchlist,
                ),
                2 => _WatchlistShowcaseView(
                  layoutTier: layoutTier,
                  mode: _watchlistMode,
                  watchlistedIds: _watchlistedIds,
                  onSelectMode: (_WatchlistPreviewMode next) =>
                      setState(() => _watchlistMode = next),
                  onExploreHome: () => setState(() => _selectedTab = 0),
                  onToggleWatchlist: _toggleWatchlist,
                ),
                _ => _PersonalLibraryShowcaseView(
                  layoutTier: layoutTier,
                  selectedFilter: _libraryFilter,
                  watchedIds: _watchedLibraryIds,
                  watchlistedIds: _watchlistedIds,
                  favouriteIds: _favouriteIds,
                  onSelectFilter: (String next) =>
                      setState(() => _libraryFilter = next),
                  onToggleWatchlist: _toggleWatchlist,
                ),
              },
            },
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// TAB 0 — HOME (PRIMARY DISCOVERY + CONTINUE WATCHING)
// =============================================================================

class _HomeExperienceView extends StatelessWidget {
  const _HomeExperienceView({
    required this.layoutTier,
    required this.spotlightIndex,
    required this.selectedCategory,
    required this.watchlistedIds,
    required this.completedEpisodeIds,
    required this.onSelectSpotlight,
    required this.onSelectCategory,
    required this.onToggleWatchlist,
    required this.onToggleEpisodeComplete,
    required this.onOpenMoodSearch,
    required this.onOpenWatchlistTab,
  });

  final AfterglowLayoutSize layoutTier;
  final int spotlightIndex;
  final String selectedCategory;
  final Set<String> watchlistedIds;
  final Set<String> completedEpisodeIds;
  final ValueChanged<int> onSelectSpotlight;
  final ValueChanged<String> onSelectCategory;
  final ValueChanged<String> onToggleWatchlist;
  final ValueChanged<String> onToggleEpisodeComplete;
  final ValueChanged<String> onOpenMoodSearch;
  final VoidCallback onOpenWatchlistTab;

  static const List<String> _categories = <String>[
    'For You',
    'Movies',
    'Series',
    'Anime',
    'Under 2h',
  ];

  List<ShowcaseMediaItem> _filteredItems() {
    return ShowcaseArtwork.catalogue
        .where((ShowcaseMediaItem item) {
          return switch (selectedCategory) {
            'Movies' => item.kind == ShowcaseMediaKind.movie,
            'Series' => item.kind == ShowcaseMediaKind.series,
            'Anime' => item.kind == ShowcaseMediaKind.anime,
            'Under 2h' => item.isUnderTwoHours,
            _ => true,
          };
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final Size mediaSize = MediaQuery.sizeOf(context);
    final double gutter = AfterglowSpacing.screenGutterForWidth(
      mediaSize.width,
    );
    final double bottomClearance = layoutTier == AfterglowLayoutSize.compact
        ? AfterglowSpacing.floatingDockClearance
        : AfterglowSpacing.xxl;

    final List<ShowcaseMediaItem> spotlights = ShowcaseArtwork.spotlightItems;
    final ShowcaseMediaItem activeSpotlight =
        spotlights[spotlightIndex % spotlights.length];
    final List<ShowcaseMediaItem> filtered = _filteredItems();
    final List<ShowcaseMediaItem> acclaimList = ShowcaseArtwork
        .catalogue
        .reversed
        .take(6)
        .toList(growable: false);

    return SingleChildScrollView(
      key: const PageStorageKey<String>('showcase_scroll'),
      padding: EdgeInsets.only(
        top: AfterglowSpacing.xxs,
        bottom: bottomClearance,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // 1. Clean Text-First Category Pills
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: Row(
              children: <Widget>[
                for (int i = 0; i < _categories.length; i++) ...<Widget>[
                  AfterglowFilterChip(
                    label: _categories[i],
                    selected: selectedCategory == _categories[i],
                    onSelected: (_) => onSelectCategory(_categories[i]),
                  ),
                  if (i < _categories.length - 1)
                    const SizedBox(width: AfterglowSpacing.xs),
                ],
              ],
            ),
          ),
          const SizedBox(height: AfterglowSpacing.sm),

          // 2. Premiere Eyebrow + Approved Integrated 16:9 Hero Spotlight Stage
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: const AfterglowPremiereDivider(label: 'In The Spotlight'),
          ),
          const SizedBox(height: AfterglowSpacing.sm),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: _FeaturedSpotlightHero(
              item: activeSpotlight,
              spotlights: spotlights,
              activeIndex: spotlightIndex,
              isWatchlisted: watchlistedIds.contains(activeSpotlight.id),
              isWide: mediaSize.width >= 760,
              onSelectSlide: onSelectSpotlight,
              onToggleWatchlist: () => onToggleWatchlist(activeSpotlight.id),
            ),
          ),

          // 3. Continue Watching 16:9 Landscape Rail (Clean Episode Stills)
          const SizedBox(height: AfterglowSpacing.lg),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: AfterglowSectionHeader(
              title: 'Continue watching',
              actionLabel: 'Watchlist',
              onActionTap: onOpenWatchlistTab,
            ),
          ),
          const SizedBox(height: AfterglowSpacing.xs),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (
                  int i = 0;
                  i < ShowcaseArtwork.continueWatchingItems.length;
                  i++
                ) ...<Widget>[
                  Builder(
                    builder: (BuildContext context) {
                      final ShowcaseMediaItem ep =
                          ShowcaseArtwork.continueWatchingItems[i];
                      final bool done = completedEpisodeIds.contains(ep.id);
                      return SizedBox(
                        width: 264,
                        child: LandscapeMediaCard(
                          title: ep.title,
                          subtitle: '${ep.episodeCode} • ${ep.episodeTitle}',
                          progress: done ? 1.0 : ep.progress,
                          progressLabel: done ? 'Caught up' : ep.progressLabel,
                          assetPath: ep.backdropAsset,
                          isCompleted: done,
                          actionSemanticLabel:
                              'Mark ${ep.title} ${ep.episodeCode} watched',
                          onActionTap: () => onToggleEpisodeComplete(ep.id),
                        ),
                      );
                    },
                  ),
                  if (i < ShowcaseArtwork.continueWatchingItems.length - 1)
                    const SizedBox(width: AfterglowSpacing.railItemGap),
                ],
              ],
            ),
          ),

          // 4. Trending This Week (Portrait 2:3 Posters + 2-Line Integrated Footers)
          const SizedBox(height: AfterglowSpacing.lg),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: AfterglowSectionHeader(
              title: selectedCategory == 'For You'
                  ? 'Trending this week'
                  : '$selectedCategory picks',
              actionLabel: 'See all',
              onActionTap: () => onOpenMoodSearch(''),
            ),
          ),
          const SizedBox(height: AfterglowSpacing.xs),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (int i = 0; i < filtered.length; i++) ...<Widget>[
                  SizedBox(
                    width: 170,
                    child: PosterCard(
                      title: filtered[i].title,
                      year: filtered[i].year,
                      mediumLabel: filtered[i].kind.label,
                      rating: filtered[i].rating,
                      assetPath: filtered[i].posterAsset,
                      heroTag: 'home_trending_${filtered[i].id}',
                      style: PosterCardStyle.integratedFooter,
                      statusMarker: watchlistedIds.contains(filtered[i].id)
                          ? PosterStatusMarker.watchlisted
                          : PosterStatusMarker.none,
                      onTap: () => onToggleWatchlist(filtered[i].id),
                      onBookmarkTap: () => onToggleWatchlist(filtered[i].id),
                    ),
                  ),
                  if (i < filtered.length - 1)
                    const SizedBox(width: AfterglowSpacing.railItemGap),
                ],
              ],
            ),
          ),

          // 5. Curated Collections on Home (Portrait 2:3 Posters)
          const SizedBox(height: AfterglowSpacing.lg),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: AfterglowSectionHeader(
              title: "What's the mood?",
              actionLabel: 'Browse',
              onActionTap: () => onOpenMoodSearch(''),
            ),
          ),
          const SizedBox(height: AfterglowSpacing.xs),
          _CuratedPosterCollectionsRail(
            gutter: gutter,
            viewportWidth: mediaSize.width,
            onSelectMood: onOpenMoodSearch,
          ),

          // 6. Essential Anime & Global Cinema (Full-Bleed Scrim 2:3 Posters)
          const SizedBox(height: AfterglowSpacing.lg),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: const AfterglowSectionHeader(
              title: 'Essential anime & cinema',
            ),
          ),
          const SizedBox(height: AfterglowSpacing.xs),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (int i = 0; i < acclaimList.length; i++) ...<Widget>[
                  SizedBox(
                    width: 162,
                    child: PosterCard(
                      title: acclaimList[i].title,
                      year: acclaimList[i].year,
                      mediumLabel: acclaimList[i].kind.label,
                      rating: acclaimList[i].rating,
                      assetPath: acclaimList[i].posterAsset,
                      style: PosterCardStyle.fullBleedScrim,
                      statusMarker: watchlistedIds.contains(acclaimList[i].id)
                          ? PosterStatusMarker.watchlisted
                          : PosterStatusMarker.none,
                      onTap: () => onToggleWatchlist(acclaimList[i].id),
                    ),
                  ),
                  if (i < acclaimList.length - 1)
                    const SizedBox(width: AfterglowSpacing.railItemGap),
                ],
              ],
            ),
          ),

          const SizedBox(height: AfterglowSpacing.xl),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: Text(
              'Sample film & series artwork courtesy of TMDB and TVMaze. '
              'This product uses the TMDB API but is not endorsed or certified by TMDB.',
              textAlign: TextAlign.center,
              style: context.afterglowType.subtitleOriginal.copyWith(
                fontSize: 11.5,
                color: context.afterglowColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Approved integrated `16:9` (`21:9` wide) cinematic spotlight stage keeping
/// artwork 100% unobstructed so text never covers faces or important subjects.
class _FeaturedSpotlightHero extends StatelessWidget {
  const _FeaturedSpotlightHero({
    required this.item,
    required this.spotlights,
    required this.activeIndex,
    required this.isWatchlisted,
    required this.isWide,
    required this.onSelectSlide,
    required this.onToggleWatchlist,
  });

  final ShowcaseMediaItem item;
  final List<ShowcaseMediaItem> spotlights;
  final int activeIndex;
  final bool isWatchlisted;
  final bool isWide;
  final ValueChanged<int> onSelectSlide;
  final VoidCallback onToggleWatchlist;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    final bool isLight = colors.brightness == Brightness.light;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        borderRadius: BorderRadius.circular(AfterglowSpacing.radiusPosterHero),
        border: Border.all(
          color: colors.borderHairline,
          width: AfterglowSpacing.hairlineWidth,
        ),
        boxShadow: isLight
            ? const <BoxShadow>[
                BoxShadow(
                  color: Color(0x12111118),
                  blurRadius: 24,
                  offset: Offset(0, 10),
                ),
              ]
            : const <BoxShadow>[
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 24,
                  offset: Offset(0, 10),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AfterglowSpacing.radiusPosterHero),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // 100% unobstructed widescreen cinematography frame
            AspectRatio(
              aspectRatio: isWide ? 21 / 9 : 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  Image.asset(
                    item.backdropAsset ?? item.posterAsset,
                    fit: BoxFit.cover,
                    alignment: const Alignment(0.0, -0.20),
                    excludeFromSemantics: true,
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 54,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[
                              colors.surfaceCard.withValues(alpha: 0.0),
                              colors.surfaceCard.withValues(alpha: 0.72),
                              colors.surfaceCard,
                            ],
                            stops: const <double>[0.0, 0.62, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Integrated Stage Footer — crisp in both Dark (#16161E) & Light (#FFFFFF)
            Padding(
              padding: EdgeInsets.fromLTRB(
                isWide ? 24 : 18,
                6,
                isWide ? 24 : 18,
                isWide ? 20 : 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '${item.year} • ${item.genreAndRuntime} • ${item.creator}'
                              .toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.microBadge.copyWith(
                            fontSize: 10.5,
                            letterSpacing: 0.9,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AfterglowSpacing.xs),
                      Icon(
                        Icons.star_rounded,
                        size: 15,
                        color: colors.ratingStarIcon,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        item.rating.toStringAsFixed(1),
                        style: type.metaTabular.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.displayTitle.copyWith(
                      fontSize: isWide ? 30 : 25,
                      height: isWide ? 36 / 30 : 30 / 25,
                    ),
                  ),
                  if (item.tagline != null) ...<Widget>[
                    const SizedBox(height: 4),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: Text(
                        item.tagline!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: type.subtitleOriginal.copyWith(
                          fontSize: 13.5,
                          height: 19 / 13.5,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      spacing: AfterglowSpacing.xs,
                      runSpacing: AfterglowSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      alignment: WrapAlignment.spaceBetween,
                      children: <Widget>[
                        Wrap(
                          spacing: AfterglowSpacing.xs,
                          runSpacing: AfterglowSpacing.xs,
                          children: <Widget>[
                            AfterglowButton(
                              label: isWatchlisted
                                  ? 'In Watchlist'
                                  : 'Watchlist',
                              icon: isWatchlisted
                                  ? Icons.bookmark_added_rounded
                                  : Icons.add_rounded,
                              variant: AfterglowButtonVariant.spotlightPearl,
                              onPressed: onToggleWatchlist,
                            ),
                            AfterglowButton(
                              label: 'Rate',
                              icon: Icons.star_outline_rounded,
                              variant: AfterglowButtonVariant.tonal,
                              onPressed: onToggleWatchlist,
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            for (
                              int i = 0;
                              i < spotlights.length;
                              i++
                            ) ...<Widget>[
                              Semantics(
                                button: true,
                                selected:
                                    i == (activeIndex % spotlights.length),
                                label: 'Show spotlight ${spotlights[i].title}',
                                excludeSemantics: true,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => onSelectSlide(i),
                                  child: SizedBox(
                                    width: 24,
                                    height: AfterglowSpacing.minTouchTarget,
                                    child: Center(
                                      child: AnimatedContainer(
                                        duration:
                                            AfterglowMotion.resolveDuration(
                                              context,
                                              AfterglowMotion.durationFast,
                                            ),
                                        height: 5,
                                        width:
                                            i ==
                                                (activeIndex %
                                                    spotlights.length)
                                            ? 20
                                            : 6,
                                        decoration: BoxDecoration(
                                          color:
                                              i ==
                                                  (activeIndex %
                                                      spotlights.length)
                                              ? colors.textPrimary
                                              : colors.textTertiary.withValues(
                                                  alpha: 0.40,
                                                ),
                                          borderRadius: BorderRadius.circular(
                                            AfterglowSpacing.radiusPill,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CuratedPosterCollectionsRail extends StatelessWidget {
  const _CuratedPosterCollectionsRail({
    required this.gutter,
    required this.viewportWidth,
    required this.onSelectMood,
  });

  final double gutter;
  final double viewportWidth;
  final ValueChanged<String> onSelectMood;

  static const List<(String, String, String, String)> _collections =
      <(String, String, String, String)>[
        (
          'Mind-bending sci-fi',
          '18 titles',
          'Sci-Fi',
          'assets/showcase/bladerunner_poster.jpg',
        ),
        (
          'Masterpiece anime',
          '24 titles',
          'Anime',
          'assets/showcase/frieren_poster.jpg',
        ),
        (
          'High-tension worlds',
          '14 titles',
          'Arcane',
          'assets/showcase/arcane_poster.jpg',
        ),
        (
          'Director spotlights',
          '12 titles',
          'Nolan',
          'assets/showcase/oppenheimer_poster.jpg',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    if (viewportWidth >= 760) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: gutter),
        child: Row(
          children: <Widget>[
            for (int i = 0; i < _collections.length; i++) ...<Widget>[
              Expanded(
                child: MoodDiscoveryCard(
                  title: _collections[i].$1,
                  eyebrow: _collections[i].$2,
                  assetPath: _collections[i].$4,
                  onTap: () => onSelectMood(_collections[i].$3),
                ),
              ),
              if (i < _collections.length - 1)
                const SizedBox(width: AfterglowSpacing.railItemGap),
            ],
          ],
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: gutter),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < _collections.length; i++) ...<Widget>[
            SizedBox(
              width: 148,
              child: MoodDiscoveryCard(
                title: _collections[i].$1,
                eyebrow: _collections[i].$2,
                assetPath: _collections[i].$4,
                onTap: () => onSelectMood(_collections[i].$3),
              ),
            ),
            if (i < _collections.length - 1)
              const SizedBox(width: AfterglowSpacing.railItemGap),
          ],
        ],
      ),
    );
  }
}

// =============================================================================
// TAB 1 — SEARCH
// =============================================================================

class _InstantSearchView extends StatelessWidget {
  const _InstantSearchView({
    required this.layoutTier,
    required this.controller,
    required this.query,
    required this.selectedCategory,
    required this.watchlistedIds,
    required this.onQueryChanged,
    required this.onSelectQuickQuery,
    required this.onSelectCategory,
    required this.onToggleWatchlist,
  });

  final AfterglowLayoutSize layoutTier;
  final TextEditingController controller;
  final String query;
  final String selectedCategory;
  final Set<String> watchlistedIds;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onSelectQuickQuery;
  final ValueChanged<String> onSelectCategory;
  final ValueChanged<String> onToggleWatchlist;

  static const List<String> _filters = <String>[
    'All',
    'Movies',
    'Series',
    'Anime',
    'Watchlisted',
  ];

  static const List<String> _trendingQueries = <String>[
    'Dune',
    'Everything Everywhere',
    'Severance',
    'Anime',
  ];

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    final double gutter = AfterglowSpacing.screenGutterForWidth(
      MediaQuery.sizeOf(context).width,
    );
    final double bottomClearance = layoutTier == AfterglowLayoutSize.compact
        ? AfterglowSpacing.floatingDockClearance
        : AfterglowSpacing.xxl;

    final String normalizedQuery = query.trim().toLowerCase();
    final List<ShowcaseMediaItem> matches = ShowcaseArtwork.catalogue
        .where((ShowcaseMediaItem item) {
          final bool categoryOk = switch (selectedCategory) {
            'Movies' => item.kind == ShowcaseMediaKind.movie,
            'Series' => item.kind == ShowcaseMediaKind.series,
            'Anime' => item.kind == ShowcaseMediaKind.anime,
            'Watchlisted' => watchlistedIds.contains(item.id),
            _ => true,
          };
          if (!categoryOk) return false;
          if (normalizedQuery.isEmpty) return true;
          return item.title.toLowerCase().contains(normalizedQuery) ||
              item.creator.toLowerCase().contains(normalizedQuery) ||
              item.kind.label.toLowerCase().contains(normalizedQuery) ||
              item.genreAndRuntime.toLowerCase().contains(normalizedQuery);
        })
        .toList(growable: false);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        gutter,
        AfterglowSpacing.xxs,
        gutter,
        bottomClearance,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceCard,
              borderRadius: BorderRadius.circular(AfterglowSpacing.radiusPill),
              border: Border.all(
                color: colors.borderHairline,
                width: AfterglowSpacing.hairlineWidth,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: colors.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      onChanged: onQueryChanged,
                      style: type.bodyProse,
                      decoration: InputDecoration(
                        filled: false,
                        border: InputBorder.none,
                        hintText: 'Search movies, series, anime, directors...',
                        hintStyle: type.bodyProse.copyWith(
                          color: colors.textTertiary,
                        ),
                      ),
                    ),
                  ),
                  if (query.isNotEmpty)
                    AfterglowIconButton(
                      icon: Icons.close_rounded,
                      semanticLabel: 'Clear search query',
                      onPressed: () => onSelectQuickQuery(''),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AfterglowSpacing.sm),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                for (int i = 0; i < _filters.length; i++) ...<Widget>[
                  AfterglowFilterChip(
                    label: _filters[i],
                    selected: selectedCategory == _filters[i],
                    onSelected: (_) => onSelectCategory(_filters[i]),
                  ),
                  if (i < _filters.length - 1)
                    const SizedBox(width: AfterglowSpacing.xs),
                ],
              ],
            ),
          ),
          const SizedBox(height: AfterglowSpacing.sm),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                Text(
                  'TRENDING',
                  style: type.microBadge.copyWith(
                    fontSize: 10,
                    color: colors.textTertiary,
                  ),
                ),
                const SizedBox(width: AfterglowSpacing.xs),
                for (int i = 0; i < _trendingQueries.length; i++) ...<Widget>[
                  GestureDetector(
                    onTap: () => onSelectQuickQuery(_trendingQueries[i]),
                    child: AfterglowBadge(label: _trendingQueries[i]),
                  ),
                  if (i < _trendingQueries.length - 1) const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          const SizedBox(height: AfterglowSpacing.md),

          if (matches.isEmpty)
            AfterglowSurfaceCard(
              padding: const EdgeInsets.all(AfterglowSpacing.xl),
              child: Column(
                children: <Widget>[
                  Icon(
                    Icons.travel_explore_rounded,
                    size: 36,
                    color: colors.textSecondary,
                  ),
                  const SizedBox(height: AfterglowSpacing.sm),
                  Text(
                    'No matches for "$query"',
                    textAlign: TextAlign.center,
                    style: type.sectionTitle,
                  ),
                  const SizedBox(height: AfterglowSpacing.xs),
                  Text(
                    'Try searching by original title, director, or clearing active filters.',
                    textAlign: TextAlign.center,
                    style: type.subtitleOriginal,
                  ),
                  const SizedBox(height: AfterglowSpacing.md),
                  AfterglowButton(
                    label: 'Reset Search',
                    variant: AfterglowButtonVariant.spotlightPearl,
                    onPressed: () {
                      onSelectCategory('All');
                      onSelectQuickQuery('');
                    },
                  ),
                ],
              ),
            )
          else ...<Widget>[
            AfterglowSectionHeader(
              title: normalizedQuery.isEmpty
                  ? 'Popular right now'
                  : '${matches.length} Instant Matches',
            ),
            const SizedBox(height: AfterglowSpacing.xs),
            AfterglowSurfaceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: <Widget>[
                  for (int i = 0; i < matches.length; i++) ...<Widget>[
                    Builder(
                      builder: (BuildContext context) {
                        final ShowcaseMediaItem item = matches[i];
                        final bool saved = watchlistedIds.contains(item.id);
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          child: Row(
                            children: <Widget>[
                              SizedBox(
                                width: 52,
                                child: AfterglowImage.asset(
                                  assetPath: item.posterAsset,
                                  borderRadius: 10,
                                  showInnerRim: true,
                                  fallbackLabel: item.title,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      item.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: type.titleItem.copyWith(
                                        fontSize: 15.5,
                                        height: 20 / 15.5,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${item.year} • ${item.kind.label} • ${item.creator}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: type.subtitleOriginal.copyWith(
                                        fontSize: 12.5,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: <Widget>[
                                        Icon(
                                          Icons.star_rounded,
                                          size: 13,
                                          color: colors.ratingStarIcon,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          item.rating.toStringAsFixed(1),
                                          style: type.metaTabular.copyWith(
                                            fontSize: 11.5,
                                            color: colors.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            item.genreAndRuntime,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: type.subtitleOriginal
                                                .copyWith(
                                                  fontSize: 12,
                                                  color: colors.textTertiary,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              AfterglowIconButton(
                                icon: saved
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                semanticLabel: 'Toggle ${item.title} watchlist',
                                isActive: saved,
                                onPressed: () => onToggleWatchlist(item.id),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    if (i < matches.length - 1)
                      Divider(
                        height: 1,
                        thickness: 1,
                        indent: 80,
                        color: colors.borderHairline,
                      ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// =============================================================================
// TAB 2 — WATCHLIST (SAVED QUEUE + EMPTY & SHIMMER SHOWCASE STATES)
// =============================================================================

class _WatchlistShowcaseView extends StatelessWidget {
  const _WatchlistShowcaseView({
    required this.layoutTier,
    required this.mode,
    required this.watchlistedIds,
    required this.onSelectMode,
    required this.onExploreHome,
    required this.onToggleWatchlist,
  });

  final AfterglowLayoutSize layoutTier;
  final _WatchlistPreviewMode mode;
  final Set<String> watchlistedIds;
  final ValueChanged<_WatchlistPreviewMode> onSelectMode;
  final VoidCallback onExploreHome;
  final ValueChanged<String> onToggleWatchlist;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    final double gutter = AfterglowSpacing.screenGutterForWidth(
      MediaQuery.sizeOf(context).width,
    );
    final double bottomClearance = layoutTier == AfterglowLayoutSize.compact
        ? AfterglowSpacing.floatingDockClearance
        : AfterglowSpacing.xxl;

    final List<ShowcaseMediaItem> savedItems = ShowcaseArtwork.catalogue
        .where((ShowcaseMediaItem item) => watchlistedIds.contains(item.id))
        .toList(growable: false);

    final bool showEmpty =
        mode == _WatchlistPreviewMode.empty ||
        (mode == _WatchlistPreviewMode.saved && savedItems.isEmpty);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        gutter,
        AfterglowSpacing.xxs,
        gutter,
        bottomClearance,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                AfterglowFilterChip(
                  label: 'Saved (${savedItems.length})',
                  selected: mode == _WatchlistPreviewMode.saved,
                  onSelected: (_) => onSelectMode(_WatchlistPreviewMode.saved),
                ),
                const SizedBox(width: AfterglowSpacing.xs),
                AfterglowFilterChip(
                  label: 'Empty State',
                  selected: mode == _WatchlistPreviewMode.empty,
                  onSelected: (_) => onSelectMode(_WatchlistPreviewMode.empty),
                ),
                const SizedBox(width: AfterglowSpacing.xs),
                AfterglowFilterChip(
                  label: 'Shimmer Loading State',
                  selected: mode == _WatchlistPreviewMode.loading,
                  onSelected: (_) =>
                      onSelectMode(_WatchlistPreviewMode.loading),
                ),
              ],
            ),
          ),
          const SizedBox(height: AfterglowSpacing.md),

          if (mode == _WatchlistPreviewMode.loading) ...<Widget>[
            const AfterglowPremiereDivider(label: 'Fetching Catalogue'),
            const SizedBox(height: AfterglowSpacing.sm),
            const AfterglowImage.tonalPlaceholder(
              aspectRatio: AfterglowAspectRatio.widescreen16x9,
              borderRadius: AfterglowSpacing.radiusPosterHero,
              showInnerRim: true,
            ),
            const SizedBox(height: AfterglowSpacing.lg),
            const Align(
              alignment: Alignment.centerLeft,
              child: AfterglowShimmerBlock(
                width: 180,
                height: 20,
                borderRadius: 8,
              ),
            ),
            const SizedBox(height: AfterglowSpacing.sm),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  for (int i = 0; i < 3; i++) ...<Widget>[
                    const SizedBox(
                      width: 164,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          AfterglowImage.tonalPlaceholder(
                            borderRadius: AfterglowSpacing.radiusCard,
                            showInnerRim: true,
                          ),
                          SizedBox(height: 10),
                          AfterglowShimmerBlock(
                            width: 132,
                            height: 15,
                            borderRadius: 6,
                          ),
                          SizedBox(height: 6),
                          AfterglowShimmerBlock(
                            width: 88,
                            height: 12,
                            borderRadius: 6,
                          ),
                        ],
                      ),
                    ),
                    if (i < 2)
                      const SizedBox(width: AfterglowSpacing.railItemGap),
                  ],
                ],
              ),
            ),
          ] else if (showEmpty) ...<Widget>[
            AfterglowSurfaceCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AfterglowSpacing.lg,
                vertical: AfterglowSpacing.xl,
              ),
              child: Column(
                children: <Widget>[
                  const AfterglowEclipseMark(size: 52),
                  const SizedBox(height: AfterglowSpacing.md),
                  Text(
                    'Your tonight queue is wide open',
                    textAlign: TextAlign.center,
                    style: type.headlineScreen,
                  ),
                  const SizedBox(height: AfterglowSpacing.xs),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Text(
                      'Bookmark movies, series, and anime you want to watch next. '
                      'Everything works locally right away—no account required.',
                      textAlign: TextAlign.center,
                      style: type.bodyProse.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AfterglowSpacing.lg),
                  AfterglowButton(
                    label: 'Explore Tonight',
                    trailingIcon: Icons.arrow_forward_rounded,
                    variant: AfterglowButtonVariant.spotlightPearl,
                    onPressed: onExploreHome,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AfterglowSpacing.lg),
            const AfterglowSectionHeader(title: 'Popular starters'),
            const SizedBox(height: AfterglowSpacing.xs),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (int i = 0; i < 4; i++) ...<Widget>[
                    SizedBox(
                      width: 168,
                      child: PosterCard(
                        title: ShowcaseArtwork.catalogue[i].title,
                        year: ShowcaseArtwork.catalogue[i].year,
                        mediumLabel: ShowcaseArtwork.catalogue[i].kind.label,
                        rating: ShowcaseArtwork.catalogue[i].rating,
                        assetPath: ShowcaseArtwork.catalogue[i].posterAsset,
                        statusMarker:
                            watchlistedIds.contains(
                              ShowcaseArtwork.catalogue[i].id,
                            )
                            ? PosterStatusMarker.watchlisted
                            : PosterStatusMarker.none,
                        onBookmarkTap: () =>
                            onToggleWatchlist(ShowcaseArtwork.catalogue[i].id),
                        onTap: () =>
                            onToggleWatchlist(ShowcaseArtwork.catalogue[i].id),
                      ),
                    ),
                    if (i < 3)
                      const SizedBox(width: AfterglowSpacing.railItemGap),
                  ],
                ],
              ),
            ),
          ] else ...<Widget>[
            const AfterglowSectionHeader(title: 'Saved to watch next'),
            const SizedBox(height: AfterglowSpacing.sm),
            _ResponsivePosterCollectionGrid(
              items: savedItems,
              statusResolver: (_) => PosterStatusMarker.watchlisted,
              onToggleItem: onToggleWatchlist,
            ),
          ],
        ],
      ),
    );
  }
}

// =============================================================================
// TAB 3 — PERSONAL LIBRARY (PORTRAIT 2:3 POSTER COLLECTION)
// =============================================================================

class _PersonalLibraryShowcaseView extends StatelessWidget {
  const _PersonalLibraryShowcaseView({
    required this.layoutTier,
    required this.selectedFilter,
    required this.watchedIds,
    required this.watchlistedIds,
    required this.favouriteIds,
    required this.onSelectFilter,
    required this.onToggleWatchlist,
  });

  final AfterglowLayoutSize layoutTier;
  final String selectedFilter;
  final Set<String> watchedIds;
  final Set<String> watchlistedIds;
  final Set<String> favouriteIds;
  final ValueChanged<String> onSelectFilter;
  final ValueChanged<String> onToggleWatchlist;

  static const List<String> _filters = <String>[
    'All',
    'Watching',
    'Completed',
    'Favourites',
  ];

  @override
  Widget build(BuildContext context) {
    final double gutter = AfterglowSpacing.screenGutterForWidth(
      MediaQuery.sizeOf(context).width,
    );
    final double bottomClearance = layoutTier == AfterglowLayoutSize.compact
        ? AfterglowSpacing.floatingDockClearance
        : AfterglowSpacing.xxl;

    final List<ShowcaseMediaItem> libraryItems = ShowcaseArtwork.catalogue
        .where((ShowcaseMediaItem item) {
          return switch (selectedFilter) {
            'Watching' => item.episodeCode != null,
            'Completed' => watchedIds.contains(item.id),
            'Favourites' => favouriteIds.contains(item.id),
            _ =>
              watchedIds.contains(item.id) ||
                  watchlistedIds.contains(item.id) ||
                  item.episodeCode != null,
          };
        })
        .toList(growable: false);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        gutter,
        AfterglowSpacing.xxs,
        gutter,
        bottomClearance,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                for (int i = 0; i < _filters.length; i++) ...<Widget>[
                  AfterglowFilterChip(
                    label: _filters[i],
                    selected: selectedFilter == _filters[i],
                    onSelected: (_) => onSelectFilter(_filters[i]),
                  ),
                  if (i < _filters.length - 1)
                    const SizedBox(width: AfterglowSpacing.xs),
                ],
              ],
            ),
          ),
          const SizedBox(height: AfterglowSpacing.md),
          AfterglowSectionHeader(
            title: 'Tracked collection (${libraryItems.length})',
          ),
          const SizedBox(height: AfterglowSpacing.sm),
          _ResponsivePosterCollectionGrid(
            items: libraryItems,
            statusResolver: (ShowcaseMediaItem item) {
              if (watchedIds.contains(item.id)) {
                return PosterStatusMarker.watched;
              }
              if (watchlistedIds.contains(item.id)) {
                return PosterStatusMarker.watchlisted;
              }
              return PosterStatusMarker.none;
            },
            onToggleItem: onToggleWatchlist,
          ),
        ],
      ),
    );
  }
}

class _ResponsivePosterCollectionGrid extends StatelessWidget {
  const _ResponsivePosterCollectionGrid({
    required this.items,
    required this.statusResolver,
    required this.onToggleItem,
  });

  final List<ShowcaseMediaItem> items;
  final PosterStatusMarker Function(ShowcaseMediaItem item) statusResolver;
  final ValueChanged<String> onToggleItem;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double textScale =
            MediaQuery.textScalerOf(context).scale(14.0) / 14.0;
        final int cols = constraints.maxWidth >= 860
            ? 4
            : (constraints.maxWidth >= 560 ? 3 : (textScale > 1.65 ? 1 : 2));
        const double gap = AfterglowSpacing.posterGridGapHorizontal;
        final double cardWidth =
            (constraints.maxWidth - (cols - 1) * gap) / cols;

        return Wrap(
          spacing: gap,
          runSpacing: AfterglowSpacing.posterGridGapVertical,
          children: <Widget>[
            for (final ShowcaseMediaItem item in items)
              SizedBox(
                width: cardWidth,
                child: PosterCard(
                  title: item.title,
                  year: item.year,
                  mediumLabel: item.kind.label,
                  rating: item.rating,
                  assetPath: item.posterAsset,
                  statusMarker: statusResolver(item),
                  onBookmarkTap: () => onToggleItem(item.id),
                  onTap: () => onToggleItem(item.id),
                ),
              ),
          ],
        );
      },
    );
  }
}

// =============================================================================
// TOP-RIGHT AVATAR ENTRY — PERSONAL PROFILE & PREFERENCES SHOWCASE
// =============================================================================

class _ProfileShowcaseView extends StatelessWidget {
  const _ProfileShowcaseView({
    required this.layoutTier,
    required this.themeMode,
    required this.watchedCount,
    required this.watchlistCount,
    required this.inProgressCount,
    required this.preferOriginalTitles,
    required this.veilUnwatchedSpoilers,
    required this.onSelectThemeMode,
    required this.onToggleOriginalTitles,
    required this.onToggleSpoilerVeil,
    required this.onOpenStudio,
  });

  final AfterglowLayoutSize layoutTier;
  final ThemeMode themeMode;
  final int watchedCount;
  final int watchlistCount;
  final int inProgressCount;
  final bool preferOriginalTitles;
  final bool veilUnwatchedSpoilers;
  final ValueChanged<ThemeMode> onSelectThemeMode;
  final ValueChanged<bool> onToggleOriginalTitles;
  final ValueChanged<bool> onToggleSpoilerVeil;
  final VoidCallback onOpenStudio;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    final double gutter = AfterglowSpacing.screenGutterForWidth(
      MediaQuery.sizeOf(context).width,
    );
    final double bottomClearance = layoutTier == AfterglowLayoutSize.compact
        ? AfterglowSpacing.floatingDockClearance
        : AfterglowSpacing.xxl;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        gutter,
        AfterglowSpacing.xxs,
        gutter,
        bottomClearance,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AfterglowSurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const AfterglowEclipseMark(size: 44),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Personal Cinema Profile',
                            style: type.titleItem,
                          ),
                          const SizedBox(height: 4),
                          const AfterglowBadge(
                            label: 'Stored on this device only',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AfterglowSpacing.md),
                Wrap(
                  spacing: AfterglowSpacing.md,
                  runSpacing: AfterglowSpacing.xs,
                  children: <Widget>[
                    _ProfileStatPill(
                      label: 'Completed',
                      value: '$watchedCount',
                    ),
                    _ProfileStatPill(
                      label: 'Watchlist',
                      value: '$watchlistCount',
                    ),
                    _ProfileStatPill(
                      label: 'In Progress',
                      value: '$inProgressCount',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AfterglowSpacing.lg),
          const AfterglowSectionHeader(title: 'Appearance'),
          const SizedBox(height: AfterglowSpacing.xs),
          AfterglowSurfaceCard(
            child: Wrap(
              spacing: AfterglowSpacing.xs,
              runSpacing: AfterglowSpacing.xs,
              children: <Widget>[
                AfterglowFilterChip(
                  label: 'Night Premiere',
                  leadingIcon: Icons.nights_stay_rounded,
                  selected: themeMode == ThemeMode.dark,
                  onSelected: (_) => onSelectThemeMode(ThemeMode.dark),
                ),
                AfterglowFilterChip(
                  label: 'Daylight Iris',
                  leadingIcon: Icons.wb_sunny_rounded,
                  selected: themeMode == ThemeMode.light,
                  onSelected: (_) => onSelectThemeMode(ThemeMode.light),
                ),
                AfterglowFilterChip(
                  label: 'System',
                  selected: themeMode == ThemeMode.system,
                  onSelected: (_) => onSelectThemeMode(ThemeMode.system),
                ),
              ],
            ),
          ),
          const SizedBox(height: AfterglowSpacing.lg),
          const AfterglowSectionHeader(title: 'Viewing preferences'),
          const SizedBox(height: AfterglowSpacing.xs),
          AfterglowSurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: AfterglowSpacing.xs,
                  runSpacing: AfterglowSpacing.xs,
                  children: <Widget>[
                    AfterglowFilterChip(
                      label: 'Original-language titles',
                      selected: preferOriginalTitles,
                      onSelected: onToggleOriginalTitles,
                    ),
                    AfterglowFilterChip(
                      label: 'Veil unwatched episode spoilers',
                      selected: veilUnwatchedSpoilers,
                      onSelected: onToggleSpoilerVeil,
                    ),
                  ],
                ),
                const SizedBox(height: AfterglowSpacing.sm),
                Text(
                  'Milestone 1 preview — local SQLite persistence, JSON backup export, '
                  'and optional cloud sync remain scheduled for later milestones.',
                  style: type.subtitleOriginal.copyWith(
                    color: colors.textTertiary,
                  ),
                ),
                const SizedBox(height: AfterglowSpacing.md),
                AfterglowButton(
                  label: 'Inspect Design System Studio',
                  icon: Icons.tune_rounded,
                  variant: AfterglowButtonVariant.tonal,
                  onPressed: onOpenStudio,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStatPill extends StatelessWidget {
  const _ProfileStatPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AfterglowSpacing.radiusCompactTile),
        border: Border.all(color: colors.borderHairline),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              value,
              style: type.headlineScreen.copyWith(
                fontFamily: AfterglowTypography.tabularFamily,
                fontSize: 20,
              ),
            ),
            Text(label, style: type.subtitleOriginal.copyWith(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// TOP-BAR INSPECTOR — ULTRAVIOLET DESIGN SYSTEM STUDIO
// =============================================================================

class _DesignSystemStudioView extends StatelessWidget {
  const _DesignSystemStudioView({
    required this.layoutTier,
    required this.viewportSize,
    required this.themeMode,
    required this.watchlistedIds,
    required this.completedEpisodeIds,
    required this.onSelectThemeMode,
    required this.onToggleWatchlist,
    required this.onToggleEpisodeComplete,
  });

  final AfterglowLayoutSize layoutTier;
  final Size viewportSize;
  final ThemeMode themeMode;
  final Set<String> watchlistedIds;
  final Set<String> completedEpisodeIds;
  final ValueChanged<ThemeMode> onSelectThemeMode;
  final ValueChanged<String> onToggleWatchlist;
  final ValueChanged<String> onToggleEpisodeComplete;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    final double gutter = AfterglowSpacing.screenGutterForWidth(
      viewportSize.width,
    );
    final double bottomClearance = layoutTier == AfterglowLayoutSize.compact
        ? AfterglowSpacing.floatingDockClearance
        : AfterglowSpacing.xxl;

    final String tierBadge = switch (layoutTier) {
      AfterglowLayoutSize.compact => 'COMPACT · FLOATING DOCK',
      AfterglowLayoutSize.medium => 'MEDIUM · CAPSULE RAIL',
      AfterglowLayoutSize.expanded => 'EXPANDED · SIDEBAR',
    };

    final List<(String, String, Color)> paletteRoles =
        <(String, String, Color)>[
          ('Canvas (90%)', 'surfaceCanvas', colors.surfaceCanvas),
          ('Elevated Card', 'surfaceCard', colors.surfaceCard),
          ('Spotlight Pill', 'spotlightPill', colors.spotlightPill),
          ('Royal Iris (10%)', 'accentCue', colors.accentCue),
          ('Cinema Gold', 'ratingStarIcon', colors.ratingStarIcon),
          ('Mint Complete', 'statusCompleted', colors.statusCompleted),
        ];

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        gutter,
        AfterglowSpacing.xxs,
        gutter,
        bottomClearance,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AfterglowSurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const AfterglowEclipseMark(size: 36),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Afterglow Design Studio',
                            style: type.cardTitle,
                          ),
                          Text(
                            '90% neutral obsidian/porcelain + 10% royal iris',
                            style: type.subtitleOriginal.copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AfterglowSpacing.sm),
                Wrap(
                  spacing: AfterglowSpacing.xs,
                  runSpacing: AfterglowSpacing.xxs,
                  children: <Widget>[
                    AfterglowBadge(label: tierBadge),
                    AfterglowBadge(
                      label:
                          '${viewportSize.width.round()}×${viewportSize.height.round()} DP',
                    ),
                  ],
                ),
                const SizedBox(height: AfterglowSpacing.sm),
                Wrap(
                  spacing: AfterglowSpacing.xs,
                  runSpacing: AfterglowSpacing.xs,
                  children: <Widget>[
                    AfterglowFilterChip(
                      label: 'Night Premiere',
                      leadingIcon: Icons.nights_stay_rounded,
                      selected: themeMode == ThemeMode.dark,
                      onSelected: (_) => onSelectThemeMode(ThemeMode.dark),
                    ),
                    AfterglowFilterChip(
                      label: 'Daylight Iris',
                      leadingIcon: Icons.wb_sunny_rounded,
                      selected: themeMode == ThemeMode.light,
                      onSelected: (_) => onSelectThemeMode(ThemeMode.light),
                    ),
                    AfterglowFilterChip(
                      label: 'System',
                      selected: themeMode == ThemeMode.system,
                      onSelected: (_) => onSelectThemeMode(ThemeMode.system),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: AfterglowSpacing.lg),
          const AfterglowSectionHeader(title: '90/10 colour architecture'),
          const SizedBox(height: AfterglowSpacing.xs),
          Wrap(
            spacing: AfterglowSpacing.sm,
            runSpacing: AfterglowSpacing.sm,
            children: <Widget>[
              for (final (String title, String token, Color color)
                  in paletteRoles)
                SizedBox(
                  width: 186,
                  child: AfterglowSurfaceCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: <Widget>[
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: colors.borderHairline),
                          ),
                          child: const SizedBox(width: 34, height: 34),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: type.cardTitle.copyWith(fontSize: 13.5),
                              ),
                              Text(
                                token,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: type.metaTabular.copyWith(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: AfterglowSpacing.lg),
          const AfterglowSectionHeader(title: 'Typography scale'),
          const SizedBox(height: AfterglowSpacing.xs),
          AfterglowSurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('HERO DISPLAY • 30SP W800', style: type.metaTabular),
                const SizedBox(height: 4),
                Text('Dune: Part Two', style: type.displayTitle),
                const SizedBox(height: AfterglowSpacing.md),
                Text('SECTION HEADER • 19SP W700', style: type.metaTabular),
                const SizedBox(height: 4),
                Text(
                  'Spider-Man: Across the Spider-Verse',
                  style: type.sectionTitle,
                ),
                const SizedBox(height: AfterglowSpacing.xs),
                Text(
                  'Plus Jakarta Sans keeps multi-line titles, episode rails, '
                  'and search results crisp without heavy magazine serifs.',
                  style: type.bodyProse,
                ),
                const SizedBox(height: AfterglowSpacing.md),
                Wrap(
                  spacing: AfterglowSpacing.xs,
                  runSpacing: AfterglowSpacing.xs,
                  children: <Widget>[
                    const AfterglowBadge(label: 'S02 · E05'),
                    const AfterglowBadge(
                      label: 'ROYAL IRIS',
                      isBrandAccent: true,
                    ),
                    AfterglowBadge(
                      label: '★ 4.8 RATING',
                      foregroundColor: colors.ratingStar,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: AfterglowSpacing.lg),
          const AfterglowSectionHeader(title: 'Buttons & controls'),
          const SizedBox(height: AfterglowSpacing.xs),
          AfterglowSurfaceCard(
            child: Wrap(
              spacing: AfterglowSpacing.xs,
              runSpacing: AfterglowSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                AfterglowButton(
                  label: 'Spotlight Pill',
                  icon: Icons.add_rounded,
                  variant: AfterglowButtonVariant.spotlightPearl,
                  onPressed: () {},
                ),
                AfterglowButton(
                  label: 'Brand Iris',
                  icon: Icons.play_arrow_rounded,
                  variant: AfterglowButtonVariant.primaryCue,
                  onPressed: () {},
                ),
                AfterglowButton(
                  label: 'Soft Tonal',
                  variant: AfterglowButtonVariant.tonal,
                  onPressed: () {},
                ),
                AfterglowButton(
                  label: 'Outline',
                  variant: AfterglowButtonVariant.outline,
                  onPressed: () {},
                ),
                const AfterglowButton(
                  label: 'Disabled',
                  variant: AfterglowButtonVariant.tonal,
                  onPressed: null,
                ),
              ],
            ),
          ),

          const SizedBox(height: AfterglowSpacing.lg),
          const AfterglowSectionHeader(
            title: 'Approved card formats (2:3 posters • 16:9 stills)',
          ),
          const SizedBox(height: AfterglowSpacing.xs),
          Wrap(
            spacing: AfterglowSpacing.md,
            runSpacing: AfterglowSpacing.md,
            children: <Widget>[
              SizedBox(
                width: 170,
                child: PosterCard(
                  title: ShowcaseArtwork.catalogue[2].title,
                  year: ShowcaseArtwork.catalogue[2].year,
                  mediumLabel: 'Movie',
                  rating: ShowcaseArtwork.catalogue[2].rating,
                  assetPath: ShowcaseArtwork.catalogue[2].posterAsset,
                  style: PosterCardStyle.integratedFooter,
                  statusMarker: watchlistedIds.contains('eeaao')
                      ? PosterStatusMarker.watchlisted
                      : PosterStatusMarker.none,
                  onBookmarkTap: () => onToggleWatchlist('eeaao'),
                  onTap: () => onToggleWatchlist('eeaao'),
                ),
              ),
              SizedBox(
                width: 162,
                child: PosterCard(
                  title: ShowcaseArtwork.catalogue[4].title,
                  year: ShowcaseArtwork.catalogue[4].year,
                  mediumLabel: 'Anime',
                  rating: ShowcaseArtwork.catalogue[4].rating,
                  assetPath: ShowcaseArtwork.catalogue[4].posterAsset,
                  style: PosterCardStyle.fullBleedScrim,
                  statusMarker: watchlistedIds.contains('frieren')
                      ? PosterStatusMarker.watchlisted
                      : PosterStatusMarker.none,
                  onTap: () => onToggleWatchlist('frieren'),
                ),
              ),
              const SizedBox(
                width: 148,
                child: MoodDiscoveryCard(
                  title: 'Mind-bending sci-fi',
                  eyebrow: '2:3 Collection',
                  assetPath: 'assets/showcase/bladerunner_poster.jpg',
                ),
              ),
              SizedBox(
                width: 276,
                child: LandscapeMediaCard(
                  title: ShowcaseArtwork.catalogue[3].title,
                  subtitle: "S02 · E05 • Trojan's Horse",
                  progress: completedEpisodeIds.contains('severance')
                      ? 1.0
                      : 0.5,
                  progressLabel: '5 of 10 eps',
                  assetPath: ShowcaseArtwork.catalogue[3].backdropAsset,
                  isCompleted: completedEpisodeIds.contains('severance'),
                  onActionTap: () => onToggleEpisodeComplete('severance'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
