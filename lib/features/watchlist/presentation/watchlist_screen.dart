import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/application/tracking_providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/presentation/media_artwork_helper.dart';
import '../../../core/presentation/quick_action_sheet.dart';
import '../../../core/presentation/watch_log_sheet.dart';
import '../../../design_system/design_system.dart';

enum WatchlistSortOrder {
  recentlySaved('Recent'),
  shortestRuntime('Shortest'),
  releaseYear('Year'),
  titleAsc('Title A–Z');

  const WatchlistSortOrder(this.label);
  final String label;
}

enum WatchlistViewLayout { queueList, posterGrid }

/// Dedicated Watchlist queue (`Tab 3`) supporting runtime/year sorting,
/// consistent media/anime filtering (`M-4`), lazy sliver rendering (`M-8`),
/// Tonight Queue swipe-left removal with `5s Undo` (paired with accessible
/// button equivalents), truthful Movie vs. TV logging (`H-3`), and curated
/// starter picks (`M-8`).
class WatchlistScreen extends ConsumerStatefulWidget {
  const WatchlistScreen({super.key});

  @override
  ConsumerState<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends ConsumerState<WatchlistScreen> {
  String _mediumFilter = 'All';
  WatchlistSortOrder _sortOrder = WatchlistSortOrder.recentlySaved;
  WatchlistViewLayout _viewLayout = WatchlistViewLayout.queueList;

  static const List<String> _filters = <String>[
    'All',
    'Movies',
    'Series',
    'Anime',
    'Under 2h',
  ];

  bool _matchesFilter(TrackedMediaItem item) {
    final MediaWork work = item.work;
    return switch (_mediumFilter) {
      'Movies' => MediaCategoryFilter.movies.matches(work),
      'Series' => MediaCategoryFilter.series.matches(work),
      'Anime' => MediaCategoryFilter.anime.matches(work),
      'Under 2h' => work.isUnderTwoHours,
      _ => true,
    };
  }

  List<TrackedMediaItem> _sortItems(
    List<TrackedMediaItem> input, {
    required bool preferOriginal,
  }) {
    final List<TrackedMediaItem> sorted = List<TrackedMediaItem>.of(input);
    sorted.sort((TrackedMediaItem a, TrackedMediaItem b) {
      switch (_sortOrder) {
        case WatchlistSortOrder.recentlySaved:
          final int aAdded = a.entry?.addedAtMs ?? 0;
          final int bAdded = b.entry?.addedAtMs ?? 0;
          return bAdded.compareTo(aAdded);
        case WatchlistSortOrder.shortestRuntime:
          final int aMin = a.work.runtimeMinutes ?? 9999;
          final int bMin = b.work.runtimeMinutes ?? 9999;
          final int cmp = aMin.compareTo(bMin);
          if (cmp != 0) return cmp;
          return a.work.title.compareTo(b.work.title);
        case WatchlistSortOrder.releaseYear:
          final int aYear = a.work.releaseYear ?? 0;
          final int bYear = b.work.releaseYear ?? 0;
          final int cmp = bYear.compareTo(aYear);
          if (cmp != 0) return cmp;
          return a.work.title.compareTo(b.work.title);
        case WatchlistSortOrder.titleAsc:
          return a.work
              .primaryTitle(preferOriginalTitles: preferOriginal)
              .toLowerCase()
              .compareTo(
                b.work
                    .primaryTitle(preferOriginalTitles: preferOriginal)
                    .toLowerCase(),
              );
      }
    });
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<TrackedMediaItem>> watchlistAsync = ref.watch(
      watchlistItemsProvider,
    );
    final List<TrackedMediaItem> starters = ref.watch(
      watchlistStarterItemsProvider,
    );
    final bool preferOriginal =
        ref.watch(userPreferencesProvider).asData?.value.preferOriginalTitles ??
        false;
    final Size viewport = MediaQuery.sizeOf(context);
    final AfterglowLayoutSize layoutTier = AfterglowSpacing.layoutSizeForWidth(
      viewport.width,
    );
    final double gutter = AfterglowSpacing.screenGutterForWidth(viewport.width);
    final double bottomClearance = layoutTier == AfterglowLayoutSize.compact
        ? AfterglowSpacing.floatingDockClearance
        : AfterglowSpacing.xxl;
    final double contentWidth =
        (viewport.width.clamp(0.0, AfterglowSpacing.maxContentWidth)) -
        (gutter * 2);

    return watchlistAsync.when(
      loading: () => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          gutter,
          AfterglowSpacing.xxs,
          gutter,
          bottomClearance,
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AfterglowShimmerBlock(width: 180, height: 22, borderRadius: 8),
            SizedBox(height: AfterglowSpacing.sm),
            AfterglowShimmerBlock(height: 108, borderRadius: 18),
            SizedBox(height: AfterglowSpacing.sm),
            AfterglowShimmerBlock(height: 108, borderRadius: 18),
          ],
        ),
      ),
      error: (Object error, _) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          gutter,
          AfterglowSpacing.xxs,
          gutter,
          bottomClearance,
        ),
        child: AfterglowEmptyStateCard(
          illustration: AfterglowIllustrationKind.calmNotice,
          title: 'Could not open your Watchlist',
          message: error is StorageFailure
              ? error.userMessage
              : 'Your saved titles could not be read right now.',
          primaryActionLabel: 'Retry',
          onPrimaryAction: () => ref.invalidate(personalLibraryItemsProvider),
        ),
      ),
      data: (List<TrackedMediaItem> allQueued) {
        final TrackingActionsController actions = ref.read(
          trackingActionsProvider,
        );

        // 1. Welcoming First-Time / Empty State with Curated Starters (M-8)
        if (allQueued.isEmpty) {
          return SingleChildScrollView(
            key: const PageStorageKey<String>('watchlist_empty_scroll'),
            padding: EdgeInsets.fromLTRB(
              gutter,
              AfterglowSpacing.xxs,
              gutter,
              bottomClearance,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AfterglowEmptyStateCard(
                  illustration: AfterglowIllustrationKind.watchlistQueue,
                  title: 'Your tonight queue is wide open',
                  message:
                      'Bookmark films, series, and anime you want to watch next. '
                      'Sort by runtime when picking for tonight—everything stays on this device.',
                  primaryActionLabel: 'Explore Tonight',
                  primaryActionIcon: Icons.explore_outlined,
                  onPrimaryAction: () => context.go('/'),
                  secondaryActionLabel: 'Search Catalogue',
                  onSecondaryAction: () => context.go('/search'),
                ),
                if (starters.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AfterglowSpacing.lg),
                  const AfterglowSectionHeader(
                    title: 'Popular starters',
                    subtitle: 'Tap any bookmark to start your Watchlist',
                  ),
                  const SizedBox(height: AfterglowSpacing.xs),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        for (int i = 0; i < starters.length; i++) ...<Widget>[
                          SizedBox(
                            width: 168,
                            child: PosterCard(
                              title: starters[i].work.primaryTitle(
                                preferOriginalTitles: preferOriginal,
                              ),
                              year: starters[i].work.releaseYear,
                              mediumLabel: starters[i].work.mediumBadgeLabel,
                              rating:
                                  starters[i].personalRating?.stars ??
                                  starters[i].work.communityRating,
                              isPersonalRating:
                                  starters[i].personalRating != null,
                              assetPath: starters[i].work.isBundledPoster
                                  ? starters[i].work.posterPath
                                  : null,
                              tmdbPosterPath: !starters[i].work.isBundledPoster
                                  ? starters[i].work.posterPath
                                  : null,
                              statusMarker: MediaArtworkHelper.markerForItem(
                                starters[i],
                              ),
                              bookmarkSemanticLabel:
                                  MediaArtworkHelper.cornerActionLabelForItem(
                                    starters[i],
                                  ),
                              onTap: () =>
                                  context.push('/work/${starters[i].work.id}'),
                              onBookmarkTap: () =>
                                  MediaArtworkHelper.triggerCornerAction(
                                    context,
                                    item: starters[i],
                                    actions: actions,
                                  ),
                              onLongPress: () => showAfterglowQuickActionSheet(
                                context,
                                workId: starters[i].work.id,
                              ),
                            ),
                          ),
                          if (i < starters.length - 1)
                            const SizedBox(width: AfterglowSpacing.railItemGap),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        }

        // 2. Populated Watchlist State (Lazy Sliver Rendering — M-8)
        final List<TrackedMediaItem> filtered = _sortItems(
          allQueued.where(_matchesFilter).toList(),
          preferOriginal: preferOriginal,
        );

        final double textScale =
            MediaQuery.textScalerOf(context).scale(14.0) / 14.0;
        final int gridCols = contentWidth >= 860
            ? 4
            : (contentWidth >= 560 ? 3 : (textScale > 1.65 ? 1 : 2));
        final int gridRowCount = (filtered.length + gridCols - 1) ~/ gridCols;

        return CustomScrollView(
          key: const PageStorageKey<String>('watchlist_scroll'),
          slivers: <Widget>[
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                gutter,
                AfterglowSpacing.xxs,
                gutter,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // Filter Chips (Full-width unclipped horizontal rail)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: <Widget>[
                          for (int i = 0; i < _filters.length; i++) ...<Widget>[
                            AfterglowFilterChip(
                              label: _filters[i] == 'All'
                                  ? 'All (${allQueued.length})'
                                  : _filters[i],
                              selected: _mediumFilter == _filters[i],
                              onSelected: (_) =>
                                  setState(() => _mediumFilter = _filters[i]),
                            ),
                            if (i < _filters.length - 1)
                              const SizedBox(width: AfterglowSpacing.xs),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AfterglowSpacing.xs),
                    // Sort Pills (Runtime / Year / Recent / Title)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: <Widget>[
                          Text(
                            'SORT',
                            style: context.afterglowType.microBadge.copyWith(
                              fontSize: 10,
                              color: context.afterglowColors.textTertiary,
                            ),
                          ),
                          const SizedBox(width: AfterglowSpacing.xs),
                          for (
                            int i = 0;
                            i < WatchlistSortOrder.values.length;
                            i++
                          ) ...<Widget>[
                            AfterglowFilterChip(
                              label: WatchlistSortOrder.values[i].label,
                              selected:
                                  _sortOrder == WatchlistSortOrder.values[i],
                              onSelected: (_) => setState(
                                () => _sortOrder = WatchlistSortOrder.values[i],
                              ),
                            ),
                            if (i < WatchlistSortOrder.values.length - 1)
                              const SizedBox(width: 6),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AfterglowSpacing.md),
                    if (filtered.isNotEmpty) ...<Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Expanded(
                            child: AfterglowSectionHeader(
                              title: 'Queued to watch (${filtered.length})',
                              subtitle:
                                  _viewLayout == WatchlistViewLayout.queueList
                                  ? 'Swipe left to remove or tap check to log a viewing'
                                  : 'Tap any poster to view tracking details or log a watch',
                            ),
                          ),
                          const SizedBox(width: AfterglowSpacing.xs),
                          AfterglowIconButton(
                            icon: _viewLayout == WatchlistViewLayout.queueList
                                ? Icons.grid_view_rounded
                                : Icons.view_agenda_outlined,
                            semanticLabel:
                                _viewLayout == WatchlistViewLayout.queueList
                                ? 'Switch Watchlist to poster grid'
                                : 'Switch Watchlist to tonight queue list',
                            onPressed: () {
                              setState(() {
                                _viewLayout =
                                    _viewLayout == WatchlistViewLayout.queueList
                                    ? WatchlistViewLayout.posterGrid
                                    : WatchlistViewLayout.queueList;
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: AfterglowSpacing.sm),
                    ],
                  ],
                ),
              ),
            ),
            if (filtered.isEmpty)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  0,
                  gutter,
                  bottomClearance,
                ),
                sliver: SliverToBoxAdapter(
                  child: AfterglowEmptyStateCard(
                    illustration: AfterglowIllustrationKind.calmNotice,
                    title: 'No saved titles match "$_mediumFilter"',
                    message:
                        'Your Watchlist has ${allQueued.length} saved ${allQueued.length == 1 ? 'title' : 'titles'} under other filters.',
                    primaryActionLabel: 'Show All Saved',
                    onPrimaryAction: () =>
                        setState(() => _mediumFilter = 'All'),
                  ),
                ),
              )
            else if (_viewLayout == WatchlistViewLayout.posterGrid)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  0,
                  gutter,
                  bottomClearance,
                ),
                sliver: SliverList.separated(
                  itemCount: gridRowCount,
                  separatorBuilder: (_, _) => const SizedBox(
                    height: AfterglowSpacing.posterGridGapVertical,
                  ),
                  itemBuilder: (BuildContext context, int rowIndex) {
                    return _PosterGridRow(
                      items: filtered,
                      rowIndex: rowIndex,
                      cols: gridCols,
                      preferOriginal: preferOriginal,
                      onOpenDetails: (TrackedMediaItem item) =>
                          context.push('/work/${item.work.id}'),
                      onRemove: (TrackedMediaItem item) =>
                          actions.removeFromWatchlistWithUndo(item.work),
                      onQuickActions: (TrackedMediaItem item) =>
                          showAfterglowQuickActionSheet(
                            context,
                            workId: item.work.id,
                          ),
                    );
                  },
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  0,
                  gutter,
                  bottomClearance,
                ),
                sliver: SliverList.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AfterglowSpacing.sm),
                  itemBuilder: (BuildContext context, int index) {
                    final TrackedMediaItem item = filtered[index];
                    return _WatchlistQueueCard(
                      item: item,
                      preferOriginal: preferOriginal,
                      onOpenDetails: () =>
                          context.push('/work/${item.work.id}'),
                      onLogViewing: () =>
                          showAfterglowWatchLogSheet(context, item: item),
                      onRemove: () =>
                          actions.removeFromWatchlistWithUndo(item.work),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _WatchlistQueueCard extends StatelessWidget {
  const _WatchlistQueueCard({
    required this.item,
    required this.preferOriginal,
    required this.onOpenDetails,
    required this.onLogViewing,
    required this.onRemove,
  });

  final TrackedMediaItem item;
  final bool preferOriginal;
  final VoidCallback onOpenDetails;
  final VoidCallback onLogViewing;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    final MediaWork work = item.work;
    final bool isRewatchQueue = item.watchCount > 0;
    final bool isTv = work.mediaType == MediaType.tv;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AfterglowSpacing.radiusCard),
      child: Dismissible(
        key: ValueKey<String>('watchlist_swipe_${work.id}'),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onRemove(),
        background: ColoredBox(
          color: colors.statusDanger.withValues(alpha: 0.20),
          child: Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.bookmark_remove_rounded,
                    size: 20,
                    color: colors.statusDanger,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Remove',
                    style: type.labelControl.copyWith(
                      color: colors.statusDanger,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        child: AfterglowSurfaceCard(
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
          child: Row(
            children: <Widget>[
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onOpenDetails,
                  child: Row(
                    children: <Widget>[
                      SizedBox(
                        width: 62,
                        child: MediaArtworkHelper.buildPoster(
                          work,
                          borderRadius: 12,
                          showInnerRim: true,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: <Widget>[
                                AfterglowBadge(label: work.mediumBadgeLabel),
                                if (work.formattedDuration != null)
                                  AfterglowBadge(
                                    label: work.formattedDuration!,
                                  ),
                                if (isRewatchQueue)
                                  AfterglowBadge(
                                    label: 'Rewatch (${item.watchCount}×)',
                                    isBrandAccent: true,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              work.primaryTitle(
                                preferOriginalTitles: preferOriginal,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: type.cardTitle.copyWith(fontSize: 15.5),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              <String>[
                                if (work.releaseYear != null)
                                  '${work.releaseYear}',
                                if (work.creatorName != null) work.creatorName!,
                              ].join(' • '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: type.subtitleOriginal.copyWith(
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Accessible one-tap Log Viewing button (>= 48x48dp, truthful TV wording — H-3)
              AfterglowIconButton(
                icon: Icons.check_rounded,
                semanticLabel: isTv
                    ? 'Log viewing for ${work.title}'
                    : 'Mark ${work.title} watched and log viewing',
                onPressed: onLogViewing,
              ),
              // Accessible non-gesture Remove from Watchlist button (>= 48x48dp)
              AfterglowIconButton(
                icon: Icons.bookmark_rounded,
                semanticLabel: 'Remove ${work.title} from Watchlist',
                isActive: true,
                onPressed: onRemove,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PosterGridRow extends StatelessWidget {
  const _PosterGridRow({
    required this.items,
    required this.rowIndex,
    required this.cols,
    required this.preferOriginal,
    required this.onOpenDetails,
    required this.onRemove,
    required this.onQuickActions,
  });

  final List<TrackedMediaItem> items;
  final int rowIndex;
  final int cols;
  final bool preferOriginal;
  final ValueChanged<TrackedMediaItem> onOpenDetails;
  final ValueChanged<TrackedMediaItem> onRemove;
  final ValueChanged<TrackedMediaItem> onQuickActions;

  @override
  Widget build(BuildContext context) {
    const double gap = AfterglowSpacing.posterGridGapHorizontal;
    final int start = rowIndex * cols;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int c = 0; c < cols; c++) ...<Widget>[
          Expanded(
            child: start + c < items.length
                ? Builder(
                    builder: (BuildContext context) {
                      final TrackedMediaItem item = items[start + c];
                      return PosterCard(
                        title: item.work.primaryTitle(
                          preferOriginalTitles: preferOriginal,
                        ),
                        year: item.work.releaseYear,
                        mediumLabel:
                            item.work.formattedDuration ??
                            item.work.mediumBadgeLabel,
                        rating:
                            item.personalRating?.stars ??
                            item.work.communityRating,
                        isPersonalRating: item.personalRating != null,
                        isFavourite: item.isFavourite,
                        watchCount: item.watchCount,
                        assetPath: item.work.isBundledPoster
                            ? item.work.posterPath
                            : null,
                        tmdbPosterPath: !item.work.isBundledPoster
                            ? item.work.posterPath
                            : null,
                        statusMarker: PosterStatusMarker.watchlisted,
                        bookmarkSemanticLabel: 'Remove from Watchlist',
                        onTap: () => onOpenDetails(item),
                        onBookmarkTap: () => onRemove(item),
                        onLongPress: () => onQuickActions(item),
                      );
                    },
                  )
                : const SizedBox.shrink(),
          ),
          if (c < cols - 1) const SizedBox(width: gap),
        ],
      ],
    );
  }
}
