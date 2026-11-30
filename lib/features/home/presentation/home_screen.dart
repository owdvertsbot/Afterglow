import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/application/tracking_providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/presentation/media_artwork_helper.dart';
import '../../../core/presentation/quick_action_sheet.dart';
import '../../../core/presentation/watch_log_sheet.dart';
import '../../../design_system/design_system.dart';

/// Primary `Home` Discovery & *Currently Watching* screen wired to curated
/// discovery providers (`M-7` / `M-8`) and live local SQLite tracking state.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _spotlightIndex = 0;
  String _selectedCategory = 'For You';

  static const List<String> _categories = <String>[
    'For You',
    'Movies',
    'Series',
    'Anime',
    'Under 2h',
  ];

  bool _matchesCategory(MediaWork work) {
    return switch (_selectedCategory) {
      'Movies' => MediaCategoryFilter.movies.matches(work),
      'Series' => MediaCategoryFilter.series.matches(work),
      'Anime' => MediaCategoryFilter.anime.matches(work),
      'Under 2h' => work.isUnderTwoHours,
      _ => true,
    };
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<HomeDiscoveryData> discoveryAsync = ref.watch(
      homeDiscoveryDataProvider,
    );
    final bool preferOriginal =
        ref.watch(userPreferencesProvider).asData?.value.preferOriginalTitles ??
        false;
    final Size mediaSize = MediaQuery.sizeOf(context);
    final AfterglowLayoutSize layoutTier = AfterglowSpacing.layoutSizeForWidth(
      mediaSize.width,
    );
    final double gutter = AfterglowSpacing.screenGutterForWidth(
      mediaSize.width,
    );
    final double bottomClearance = layoutTier == AfterglowLayoutSize.compact
        ? AfterglowSpacing.floatingDockClearance
        : AfterglowSpacing.xxl;

    return discoveryAsync.when(
      loading: () =>
          _HomeLoadingView(gutter: gutter, bottomClearance: bottomClearance),
      error: (Object error, _) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          gutter,
          AfterglowSpacing.md,
          gutter,
          bottomClearance,
        ),
        child: AfterglowEmptyStateCard(
          illustration: AfterglowIllustrationKind.calmNotice,
          title: 'Could not load your cinema stage',
          message: error is StorageFailure
              ? error.userMessage
              : 'Your local library could not be opened right now.',
          primaryActionLabel: 'Retry',
          onPrimaryAction: () {
            ref.invalidate(discoveryFeedProvider);
            ref.invalidate(trackedOverlayMapProvider);
            ref.invalidate(personalLibraryItemsProvider);
          },
        ),
      ),
      data: (HomeDiscoveryData discovery) {
        final List<TrackedMediaItem> allItems = discovery.curatedItems;
        if (allItems.isEmpty) {
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              gutter,
              AfterglowSpacing.md,
              gutter,
              bottomClearance,
            ),
            child: AfterglowEmptyStateCard(
              illustration: AfterglowIllustrationKind.personalLibrary,
              title: 'No titles cached yet',
              message:
                  'Your local catalogue is currently empty on this device.',
              primaryActionLabel: 'Open Library',
              onPrimaryAction: () => context.go('/library'),
            ),
          );
        }

        final List<TrackedMediaItem> effectiveSpotlights =
            discovery.spotlightItems.isNotEmpty
            ? discovery.spotlightItems
            : allItems.take(3).toList(growable: false);
        final TrackedMediaItem activeSpotlight =
            effectiveSpotlights[_spotlightIndex % effectiveSpotlights.length];

        final List<TrackedMediaItem> watchingNow =
            discovery.currentlyWatchingItems;
        final List<TrackedMediaItem> filtered = allItems
            .where((TrackedMediaItem item) => _matchesCategory(item.work))
            .toList(growable: false);
        final List<TrackedMediaItem> acclaimList = allItems.reversed
            .take(6)
            .toList(growable: false);

        final TrackingActionsController actions = ref.read(
          trackingActionsProvider,
        );

        return SingleChildScrollView(
          key: const PageStorageKey<String>('home_scroll'),
          padding: EdgeInsets.only(
            top: AfterglowSpacing.xxs,
            bottom: bottomClearance,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // 1. Category Filter Pills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: gutter),
                child: Row(
                  children: <Widget>[
                    for (int i = 0; i < _categories.length; i++) ...<Widget>[
                      AfterglowFilterChip(
                        label: _categories[i],
                        selected: _selectedCategory == _categories[i],
                        onSelected: (_) =>
                            setState(() => _selectedCategory = _categories[i]),
                      ),
                      if (i < _categories.length - 1)
                        const SizedBox(width: AfterglowSpacing.xs),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AfterglowSpacing.sm),

              // 2. Integrated 16:9 Hero Spotlight Stage
              Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter),
                child: const AfterglowPremiereDivider(
                  label: 'In The Spotlight',
                ),
              ),
              const SizedBox(height: AfterglowSpacing.sm),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter),
                child: _HomeSpotlightCard(
                  item: activeSpotlight,
                  spotlights: effectiveSpotlights,
                  activeIndex: _spotlightIndex,
                  preferOriginal: preferOriginal,
                  isWide: mediaSize.width >= 760,
                  onSelectSlide: (int i) => setState(() => _spotlightIndex = i),
                  onOpenDetails: () =>
                      context.push('/work/${activeSpotlight.work.id}'),
                  onToggleWatchlist: () =>
                      actions.toggleWatchlist(activeSpotlight.work),
                  onOpenWatchLog: () => showAfterglowWatchLogSheet(
                    context,
                    item: activeSpotlight,
                  ),
                ),
              ),

              // 3. Live Currently Watching Rail (no fabricated progress percentage — H-3)
              if (watchingNow.isNotEmpty) ...<Widget>[
                const SizedBox(height: AfterglowSpacing.lg),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: gutter),
                  child: AfterglowSectionHeader(
                    title: 'Currently watching',
                    actionLabel: 'Library',
                    onActionTap: () => context.go('/library'),
                  ),
                ),
                const SizedBox(height: AfterglowSpacing.xs),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: gutter),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      for (int i = 0; i < watchingNow.length; i++) ...<Widget>[
                        SizedBox(
                          width: 268,
                          child: LandscapeMediaCard(
                            title: watchingNow[i].work.primaryTitle(
                              preferOriginalTitles: preferOriginal,
                            ),
                            subtitle: <String>[
                              watchingNow[i].work.mediumBadgeLabel,
                              if (watchingNow[i].work.formattedDuration != null)
                                watchingNow[i].work.formattedDuration!,
                              if (watchingNow[i].watchCount > 0)
                                'Logged ${watchingNow[i].watchCount}×',
                            ].join(' • '),
                            progress: null,
                            progressLabel: 'Watching',
                            assetPath: watchingNow[i].work.isBundledBackdrop
                                ? watchingNow[i].work.backdropPath
                                : (watchingNow[i].work.isBundledPoster
                                      ? watchingNow[i].work.posterPath
                                      : null),
                            isCompleted: false,
                            actionSemanticLabel:
                                'Log viewing for ${watchingNow[i].work.title}',
                            onTap: () =>
                                context.push('/work/${watchingNow[i].work.id}'),
                            onActionTap: () => showAfterglowWatchLogSheet(
                              context,
                              item: watchingNow[i],
                            ),
                          ),
                        ),
                        if (i < watchingNow.length - 1)
                          const SizedBox(width: AfterglowSpacing.railItemGap),
                      ],
                    ],
                  ),
                ),
              ],

              // 4. Trending This Week (Portrait 2:3 Posters)
              const SizedBox(height: AfterglowSpacing.lg),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter),
                child: AfterglowSectionHeader(
                  title: _selectedCategory == 'For You'
                      ? 'Trending this week'
                      : '$_selectedCategory picks',
                  actionLabel: 'Search',
                  onActionTap: () => context.go('/search'),
                ),
              ),
              const SizedBox(height: AfterglowSpacing.xs),
              if (filtered.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: gutter),
                  child: AfterglowEmptyStateCard(
                    illustration: AfterglowIllustrationKind.calmNotice,
                    title: 'No matches in $_selectedCategory',
                    message: 'Switch back to For You to browse every title.',
                    primaryActionLabel: 'Show All',
                    onPrimaryAction: () =>
                        setState(() => _selectedCategory = 'For You'),
                  ),
                )
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: gutter),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      for (int i = 0; i < filtered.length; i++) ...<Widget>[
                        Builder(
                          builder: (BuildContext context) {
                            final TrackedMediaItem item = filtered[i];
                            final HalfStarRating? userRating =
                                item.personalRating;
                            return SizedBox(
                              width: 170,
                              child: PosterCard(
                                title: item.work.primaryTitle(
                                  preferOriginalTitles: preferOriginal,
                                ),
                                year: item.work.releaseYear,
                                mediumLabel: item.work.mediumBadgeLabel,
                                rating:
                                    userRating?.stars ??
                                    item.work.communityRating,
                                isPersonalRating: userRating != null,
                                isFavourite: item.isFavourite,
                                watchCount: item.watchCount,
                                assetPath: item.work.isBundledPoster
                                    ? item.work.posterPath
                                    : null,
                                tmdbPosterPath: !item.work.isBundledPoster
                                    ? item.work.posterPath
                                    : null,
                                heroTag: 'work_poster_${item.work.id}',
                                style: PosterCardStyle.integratedFooter,
                                statusMarker: MediaArtworkHelper.markerForItem(
                                  item,
                                ),
                                bookmarkSemanticLabel:
                                    MediaArtworkHelper.cornerActionLabelForItem(
                                      item,
                                    ),
                                onTap: () =>
                                    context.push('/work/${item.work.id}'),
                                onLongPress: () =>
                                    showAfterglowQuickActionSheet(
                                      context,
                                      workId: item.work.id,
                                    ),
                                onBookmarkTap: () =>
                                    MediaArtworkHelper.triggerCornerAction(
                                      context,
                                      item: item,
                                      actions: actions,
                                    ),
                              ),
                            );
                          },
                        ),
                        if (i < filtered.length - 1)
                          const SizedBox(width: AfterglowSpacing.railItemGap),
                      ],
                    ],
                  ),
                ),

              // 5. Curated Mood Collections
              const SizedBox(height: AfterglowSpacing.lg),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter),
                child: AfterglowSectionHeader(
                  title: "What's the mood?",
                  actionLabel: 'Browse',
                  onActionTap: () => context.go('/search'),
                ),
              ),
              const SizedBox(height: AfterglowSpacing.xs),
              _HomeMoodCollectionsRail(
                gutter: gutter,
                viewportWidth: mediaSize.width,
                onSelectQuery: (String q) =>
                    context.go('/search?q=${Uri.encodeComponent(q)}'),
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
                          title: acclaimList[i].work.primaryTitle(
                            preferOriginalTitles: preferOriginal,
                          ),
                          year: acclaimList[i].work.releaseYear,
                          mediumLabel: acclaimList[i].work.mediumBadgeLabel,
                          rating:
                              acclaimList[i].personalRating?.stars ??
                              acclaimList[i].work.communityRating,
                          isPersonalRating:
                              acclaimList[i].personalRating != null,
                          watchCount: acclaimList[i].watchCount,
                          assetPath: acclaimList[i].work.isBundledPoster
                              ? acclaimList[i].work.posterPath
                              : null,
                          tmdbPosterPath: !acclaimList[i].work.isBundledPoster
                              ? acclaimList[i].work.posterPath
                              : null,
                          style: PosterCardStyle.fullBleedScrim,
                          statusMarker: MediaArtworkHelper.markerForItem(
                            acclaimList[i],
                          ),
                          onTap: () =>
                              context.push('/work/${acclaimList[i].work.id}'),
                          onLongPress: () => showAfterglowQuickActionSheet(
                            context,
                            workId: acclaimList[i].work.id,
                          ),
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
      },
    );
  }
}

class _HomeSpotlightCard extends StatelessWidget {
  const _HomeSpotlightCard({
    required this.item,
    required this.spotlights,
    required this.activeIndex,
    required this.preferOriginal,
    required this.isWide,
    required this.onSelectSlide,
    required this.onOpenDetails,
    required this.onToggleWatchlist,
    required this.onOpenWatchLog,
  });

  final TrackedMediaItem item;
  final List<TrackedMediaItem> spotlights;
  final int activeIndex;
  final bool preferOriginal;
  final bool isWide;
  final ValueChanged<int> onSelectSlide;
  final VoidCallback onOpenDetails;
  final VoidCallback onToggleWatchlist;
  final VoidCallback onOpenWatchLog;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    final bool isLight = colors.brightness == Brightness.light;
    final MediaWork work = item.work;
    final HalfStarRating? personalRating = item.personalRating;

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
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onOpenDetails,
              child: Stack(
                children: <Widget>[
                  MediaArtworkHelper.buildWidescreenBackdrop(
                    work,
                    aspectRatio: isWide
                        ? AfterglowAspectRatio.ultrawide21x9
                        : AfterglowAspectRatio.widescreen16x9,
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
                          <String>[
                            if (work.releaseYear != null) '${work.releaseYear}',
                            if (work.genreAndDurationSummary.isNotEmpty)
                              work.genreAndDurationSummary,
                            if (work.creatorName != null) work.creatorName!,
                          ].join(' • ').toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.microBadge.copyWith(
                            fontSize: 10.5,
                            letterSpacing: 0.9,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      if (personalRating != null ||
                          work.communityRating != null) ...<Widget>[
                        const SizedBox(width: AfterglowSpacing.xs),
                        Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: colors.ratingStarIcon,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          personalRating?.displayLabel ??
                              work.communityRating!.toStringAsFixed(1),
                          style: type.metaTabular.copyWith(
                            color: personalRating != null
                                ? colors.ratingStar
                                : colors.textPrimary,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onOpenDetails,
                    child: Text(
                      work.primaryTitle(preferOriginalTitles: preferOriginal),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: type.displayTitle.copyWith(
                        fontSize: isWide ? 30 : 25,
                        height: isWide ? 36 / 30 : 30 / 25,
                      ),
                    ),
                  ),
                  if (work.synopsis != null) ...<Widget>[
                    const SizedBox(height: 4),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: Text(
                        work.synopsis!,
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
                              label: item.isOnWatchlist
                                  ? 'In Watchlist'
                                  : 'Watchlist',
                              icon: item.isOnWatchlist
                                  ? Icons.bookmark_added_rounded
                                  : Icons.add_rounded,
                              variant: AfterglowButtonVariant.spotlightPearl,
                              onPressed: onToggleWatchlist,
                            ),
                            AfterglowButton(
                              label: item.watchCount > 0
                                  ? 'Watched ${item.watchCount}×'
                                  : (personalRating != null
                                        ? 'Rated ${personalRating.displayLabel}★'
                                        : 'Log / Rate'),
                              icon: item.watchCount > 0
                                  ? Icons.check_circle_outline_rounded
                                  : Icons.star_outline_rounded,
                              variant: AfterglowButtonVariant.tonal,
                              onPressed: onOpenWatchLog,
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
                                label:
                                    'Show spotlight ${spotlights[i].work.title}',
                                excludeSemantics: true,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => onSelectSlide(i),
                                  child: SizedBox(
                                    width: AfterglowSpacing.minTouchTarget,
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

class _HomeMoodCollectionsRail extends StatelessWidget {
  const _HomeMoodCollectionsRail({
    required this.gutter,
    required this.viewportWidth,
    required this.onSelectQuery,
  });

  final double gutter;
  final double viewportWidth;
  final ValueChanged<String> onSelectQuery;

  static const List<(String, String, String, String)> _collections =
      <(String, String, String, String)>[
        (
          'Mind-bending sci-fi',
          'Sci-Fi picks',
          'Sci-Fi',
          'assets/showcase/bladerunner_poster.jpg',
        ),
        (
          'Masterpiece anime',
          'Japanese & global',
          'Anime',
          'assets/showcase/frieren_poster.jpg',
        ),
        (
          'High-tension worlds',
          'Series & thrillers',
          'Thriller',
          'assets/showcase/arcane_poster.jpg',
        ),
        (
          'Director spotlights',
          'Auteur cinema',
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
                  onTap: () => onSelectQuery(_collections[i].$3),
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
                onTap: () => onSelectQuery(_collections[i].$3),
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

class _HomeLoadingView extends StatelessWidget {
  const _HomeLoadingView({required this.gutter, required this.bottomClearance});

  final double gutter;
  final double bottomClearance;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        gutter,
        AfterglowSpacing.sm,
        gutter,
        bottomClearance,
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AfterglowImage.tonalPlaceholder(
            aspectRatio: AfterglowAspectRatio.widescreen16x9,
            borderRadius: AfterglowSpacing.radiusPosterHero,
            showInnerRim: true,
          ),
          SizedBox(height: AfterglowSpacing.lg),
          AfterglowShimmerBlock(width: 180, height: 22, borderRadius: 8),
          SizedBox(height: AfterglowSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: AfterglowImage.tonalPlaceholder(
                  borderRadius: AfterglowSpacing.radiusCard,
                  showInnerRim: true,
                ),
              ),
              SizedBox(width: AfterglowSpacing.railItemGap),
              Expanded(
                child: AfterglowImage.tonalPlaceholder(
                  borderRadius: AfterglowSpacing.radiusCard,
                  showInnerRim: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
