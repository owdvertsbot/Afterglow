import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/application/tracking_providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/presentation/media_artwork_helper.dart';
import '../../../core/presentation/quick_action_sheet.dart';
import '../../../core/presentation/watch_log_sheet.dart';
import '../../../design_system/design_system.dart';

enum LibrarySectionTab { collection, viewingLogs }

enum LibraryCollectionLayout { posterGrid, detailedList }

enum LibrarySortOrder {
  recentActivity('Recent'),
  highestRated('Top Rated'),
  releaseYear('Year'),
  titleAsc('Title A–Z');

  const LibrarySortOrder(this.label);
  final String label;
}

/// Personal Library & Viewing Logs screen (`Tab 4`).
///
/// Combines a responsive `2:3` Poster Grid / Detailed List collection (with
/// status & medium filters and sorting) with a dedicated chronological Viewing
/// Logs diary so status tracking and individual watch logs stay unmistakable.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  LibrarySectionTab _section = LibrarySectionTab.collection;
  LibraryCollectionLayout _layout = LibraryCollectionLayout.posterGrid;
  String _statusFilter = 'All';
  String _mediumFilter = 'All Media';
  LibrarySortOrder _sortOrder = LibrarySortOrder.recentActivity;

  static const List<String> _statusFilters = <String>[
    'All',
    'Completed',
    'Watching',
    'Watchlist',
    'Favourites',
    'Paused',
    'Dropped',
  ];

  static const List<String> _mediumFilters = <String>[
    'All Media',
    'Movies',
    'Series',
  ];

  bool _matchesCollectionFilters(TrackedMediaItem item) {
    final bool statusMatch = switch (_statusFilter) {
      'Completed' => item.hasBeenWatched,
      'Watching' => item.isWatching,
      'Watchlist' => item.isOnWatchlist,
      'Favourites' => item.isFavourite,
      'Paused' => item.status == TrackingStatus.paused,
      'Dropped' => item.status == TrackingStatus.dropped,
      _ => true,
    };
    if (!statusMatch) return false;

    return switch (_mediumFilter) {
      'Movies' => item.work.mediaType == MediaType.movie,
      'Series' => item.work.mediaType == MediaType.tv,
      _ => true,
    };
  }

  List<TrackedMediaItem> _sortLibraryItems(
    List<TrackedMediaItem> items, {
    required bool preferOriginal,
  }) {
    final List<TrackedMediaItem> copy = List<TrackedMediaItem>.of(items);
    copy.sort((TrackedMediaItem a, TrackedMediaItem b) {
      switch (_sortOrder) {
        case LibrarySortOrder.recentActivity:
          return b.lastActivityMs.compareTo(a.lastActivityMs);
        case LibrarySortOrder.highestRated:
          final int aSteps = a.personalRating?.steps ?? 0;
          final int bSteps = b.personalRating?.steps ?? 0;
          final int cmp = bSteps.compareTo(aSteps);
          if (cmp != 0) return cmp;
          return b.lastActivityMs.compareTo(a.lastActivityMs);
        case LibrarySortOrder.releaseYear:
          final int aYear = a.work.releaseYear ?? 0;
          final int bYear = b.work.releaseYear ?? 0;
          final int cmp = bYear.compareTo(aYear);
          if (cmp != 0) return cmp;
          return a.work.title.compareTo(b.work.title);
        case LibrarySortOrder.titleAsc:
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
    return copy;
  }

  Future<void> _openSortSheet(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      backgroundColor: colors.surfaceSheet,
      barrierColor: const Color(0xB8050508),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AfterglowSpacing.radiusSheet),
        ),
      ),
      builder: (BuildContext sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AfterglowSpacing.md,
            AfterglowSpacing.sm,
            AfterglowSpacing.md,
            AfterglowSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.textTertiary.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(
                      AfterglowSpacing.radiusPill,
                    ),
                  ),
                  child: const SizedBox(width: 40, height: 4),
                ),
              ),
              const SizedBox(height: AfterglowSpacing.md),
              Text('Sort collection by', style: type.sectionTitle),
              const SizedBox(height: AfterglowSpacing.sm),
              Wrap(
                spacing: AfterglowSpacing.xs,
                runSpacing: AfterglowSpacing.xs,
                children: <Widget>[
                  for (final LibrarySortOrder order in LibrarySortOrder.values)
                    AfterglowFilterChip(
                      label: order.label,
                      selected: _sortOrder == order,
                      onSelected: (_) {
                        setState(() => _sortOrder = order);
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<TrackedMediaItem>> libraryAsync = ref.watch(
      personalLibraryItemsProvider,
    );
    final AsyncValue<List<WatchDiaryItem>> diaryAsync = ref.watch(
      watchDiaryItemsProvider,
    );
    final LibrarySummaryCounts counts = ref.watch(librarySummaryCountsProvider);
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

    return SingleChildScrollView(
      key: const PageStorageKey<String>('library_scroll'),
      padding: EdgeInsets.fromLTRB(
        gutter,
        AfterglowSpacing.xxs,
        gutter,
        bottomClearance,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Top Mode Switch (Collection vs. Viewing Logs) + Grid/List Toggle
          Row(
            children: <Widget>[
              Expanded(
                child: Wrap(
                  spacing: AfterglowSpacing.xs,
                  runSpacing: AfterglowSpacing.xs,
                  children: <Widget>[
                    AfterglowFilterChip(
                      label: 'Collection (${counts.totalTracked})',
                      selected: _section == LibrarySectionTab.collection,
                      onSelected: (_) => setState(
                        () => _section = LibrarySectionTab.collection,
                      ),
                    ),
                    AfterglowFilterChip(
                      label: 'Viewing Logs (${counts.watchLogs})',
                      selected: _section == LibrarySectionTab.viewingLogs,
                      onSelected: (_) => setState(
                        () => _section = LibrarySectionTab.viewingLogs,
                      ),
                    ),
                  ],
                ),
              ),
              if (_section == LibrarySectionTab.collection &&
                  counts.totalTracked > 0)
                AfterglowIconButton(
                  icon: _layout == LibraryCollectionLayout.posterGrid
                      ? Icons.view_list_rounded
                      : Icons.grid_view_rounded,
                  semanticLabel: _layout == LibraryCollectionLayout.posterGrid
                      ? 'Switch Library to detailed list view'
                      : 'Switch Library to poster grid view',
                  onPressed: () {
                    setState(() {
                      _layout = _layout == LibraryCollectionLayout.posterGrid
                          ? LibraryCollectionLayout.detailedList
                          : LibraryCollectionLayout.posterGrid;
                    });
                  },
                ),
            ],
          ),

          const SizedBox(height: AfterglowSpacing.md),

          if (_section == LibrarySectionTab.collection)
            _buildCollectionBody(
              context,
              libraryAsync: libraryAsync,
              preferOriginal: preferOriginal,
            )
          else
            _buildViewingLogsBody(
              context,
              diaryAsync: diaryAsync,
              preferOriginal: preferOriginal,
            ),
        ],
      ),
    );
  }

  Widget _buildCollectionBody(
    BuildContext context, {
    required AsyncValue<List<TrackedMediaItem>> libraryAsync,
    required bool preferOriginal,
  }) {
    return libraryAsync.when(
      loading: () => const Column(
        children: <Widget>[
          AfterglowShimmerBlock(height: 180, borderRadius: 18),
          SizedBox(height: AfterglowSpacing.sm),
          AfterglowShimmerBlock(height: 180, borderRadius: 18),
        ],
      ),
      error: (Object error, _) => AfterglowEmptyStateCard(
        illustration: AfterglowIllustrationKind.calmNotice,
        title: 'Could not load your Library',
        message: error is StorageFailure
            ? error.userMessage
            : 'Your local collection could not be read right now.',
        primaryActionLabel: 'Retry',
        onPrimaryAction: () => ref.invalidate(trackedCatalogueProvider),
      ),
      data: (List<TrackedMediaItem> allLibraryItems) {
        if (allLibraryItems.isEmpty) {
          return AfterglowEmptyStateCard(
            illustration: AfterglowIllustrationKind.personalLibrary,
            title: 'Your personal library starts here',
            message:
                'Rate films from 0.5 to 5 stars, mark favourites, track series progress, '
                'and record viewings locally—with no account required.',
            primaryActionLabel: 'Browse Home',
            primaryActionIcon: Icons.home_rounded,
            onPrimaryAction: () => context.go('/'),
            secondaryActionLabel: 'Search Titles',
            onSecondaryAction: () => context.go('/search'),
          );
        }

        final List<TrackedMediaItem> filtered = _sortLibraryItems(
          allLibraryItems.where(_matchesCollectionFilters).toList(),
          preferOriginal: preferOriginal,
        );
        final TrackingActionsController actions = ref.read(
          trackingActionsProvider,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Status Filters
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  for (int i = 0; i < _statusFilters.length; i++) ...<Widget>[
                    AfterglowFilterChip(
                      label: _statusFilters[i],
                      selected: _statusFilter == _statusFilters[i],
                      onSelected: (_) =>
                          setState(() => _statusFilter = _statusFilters[i]),
                    ),
                    if (i < _statusFilters.length - 1)
                      const SizedBox(width: AfterglowSpacing.xs),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AfterglowSpacing.xs),

            // Medium Filter Strip (fits cleanly without clipping)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  for (int i = 0; i < _mediumFilters.length; i++) ...<Widget>[
                    AfterglowFilterChip(
                      label: _mediumFilters[i],
                      selected: _mediumFilter == _mediumFilters[i],
                      onSelected: (_) =>
                          setState(() => _mediumFilter = _mediumFilters[i]),
                    ),
                    if (i < _mediumFilters.length - 1) const SizedBox(width: 6),
                  ],
                ],
              ),
            ),

            const SizedBox(height: AfterglowSpacing.sm),

            // Editorial Count + Unclipped Sort Trigger
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '${filtered.length} ${filtered.length == 1 ? 'title' : 'titles'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.afterglowType.sectionTitle.copyWith(
                      fontSize: 17,
                    ),
                  ),
                ),
                const SizedBox(width: AfterglowSpacing.xs),
                AfterglowFilterChip(
                  label: 'Sort: ${_sortOrder.label}',
                  selected: false,
                  onSelected: (_) => _openSortSheet(context),
                ),
              ],
            ),

            const SizedBox(height: AfterglowSpacing.sm),

            if (filtered.isEmpty)
              AfterglowEmptyStateCard(
                illustration: AfterglowIllustrationKind.calmNotice,
                title: 'No matching titles in your Library',
                message:
                    'Clear active status or medium filters to view all ${allLibraryItems.length} tracked titles.',
                primaryActionLabel: 'Reset Filters',
                onPrimaryAction: () => setState(() {
                  _statusFilter = 'All';
                  _mediumFilter = 'All Media';
                }),
              )
            else if (_layout == LibraryCollectionLayout.posterGrid)
              _LibraryPosterGrid(
                items: filtered,
                preferOriginal: preferOriginal,
                onOpenDetails: (TrackedMediaItem item) =>
                    context.push('/work/${item.work.id}'),
                onQuickActions: (TrackedMediaItem item) =>
                    showAfterglowQuickActionSheet(
                      context,
                      workId: item.work.id,
                    ),
                onToggleWatchlist: (TrackedMediaItem item) =>
                    actions.toggleWatchlist(item.work),
              )
            else
              AfterglowSurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: <Widget>[
                    for (int i = 0; i < filtered.length; i++) ...<Widget>[
                      _LibraryDetailedListRow(
                        item: filtered[i],
                        preferOriginal: preferOriginal,
                        onOpenDetails: () =>
                            context.push('/work/${filtered[i].work.id}'),
                        onLogViewing: () => showAfterglowWatchLogSheet(
                          context,
                          item: filtered[i],
                        ),
                        onQuickActions: () => showAfterglowQuickActionSheet(
                          context,
                          workId: filtered[i].work.id,
                        ),
                      ),
                      if (i < filtered.length - 1)
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 84,
                          endIndent: 14,
                          color: context.afterglowColors.borderHairline,
                        ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildViewingLogsBody(
    BuildContext context, {
    required AsyncValue<List<WatchDiaryItem>> diaryAsync,
    required bool preferOriginal,
  }) {
    final TrackingActionsController actions = ref.read(trackingActionsProvider);
    final AsyncValue<List<TrackedMediaItem>> catalogueAsync = ref.watch(
      trackedCatalogueProvider,
    );

    return diaryAsync.when(
      loading: () => const AfterglowShimmerBlock(height: 160, borderRadius: 18),
      error: (Object error, _) => AfterglowEmptyStateCard(
        illustration: AfterglowIllustrationKind.calmNotice,
        title: 'Could not read viewing logs',
        message: error is StorageFailure
            ? error.userMessage
            : 'Unable to open your viewing diary right now.',
        primaryActionLabel: 'Retry',
        onPrimaryAction: () => ref.invalidate(trackedCatalogueProvider),
      ),
      data: (List<WatchDiaryItem> logs) {
        if (logs.isEmpty) {
          return AfterglowEmptyStateCard(
            illustration: AfterglowIllustrationKind.viewingDiary,
            title: 'No viewing logs recorded yet',
            message:
                'Log films and series as you watch them—whether today, a specific month, '
                'a year you remember, or sometime in the past.',
            primaryActionLabel: 'Find a Title to Log',
            primaryActionIcon: Icons.search_rounded,
            onPrimaryAction: () => context.go('/search'),
          );
        }

        final Map<String, TrackedMediaItem> itemByWorkId =
            <String, TrackedMediaItem>{
              for (final TrackedMediaItem t
                  in catalogueAsync.asData?.value ?? const <TrackedMediaItem>[])
                t.work.id: t,
            };

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AfterglowSectionHeader(
              title: 'Viewing diary (${logs.length})',
              subtitle: 'Chronological watches and rewatches with honest dates',
            ),
            const SizedBox(height: AfterglowSpacing.sm),
            AfterglowSurfaceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: <Widget>[
                  for (int i = 0; i < logs.length; i++) ...<Widget>[
                    _ViewingDiaryRow(
                      diaryItem: logs[i],
                      preferOriginal: preferOriginal,
                      onOpenWork: () =>
                          context.push('/work/${logs[i].work.id}'),
                      onEdit: () {
                        final TrackedMediaItem? parentItem =
                            itemByWorkId[logs[i].work.id];
                        if (parentItem != null) {
                          showAfterglowWatchLogSheet(
                            context,
                            item: parentItem,
                            existingLog: logs[i].resolvedLog,
                          );
                        }
                      },
                      onDelete: () => actions.deleteViewingLogWithUndo(
                        work: logs[i].work,
                        logId: logs[i].resolvedLog.log.id,
                      ),
                    ),
                    if (i < logs.length - 1)
                      Divider(
                        height: 1,
                        thickness: 1,
                        indent: 80,
                        endIndent: 14,
                        color: context.afterglowColors.borderHairline,
                      ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LibraryPosterGrid extends StatelessWidget {
  const _LibraryPosterGrid({
    required this.items,
    required this.preferOriginal,
    required this.onOpenDetails,
    required this.onQuickActions,
    required this.onToggleWatchlist,
  });

  final List<TrackedMediaItem> items;
  final bool preferOriginal;
  final ValueChanged<TrackedMediaItem> onOpenDetails;
  final ValueChanged<TrackedMediaItem> onQuickActions;
  final ValueChanged<TrackedMediaItem> onToggleWatchlist;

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
            for (final TrackedMediaItem item in items)
              SizedBox(
                width: cardWidth,
                child: PosterCard(
                  title: item.work.primaryTitle(
                    preferOriginalTitles: preferOriginal,
                  ),
                  year: item.work.releaseYear,
                  mediumLabel: item.work.mediumBadgeLabel,
                  // In Personal Library, show only the viewer's own personal
                  // rating so unrated library titles are immediately obvious!
                  rating: item.personalRating?.stars,
                  isPersonalRating: item.personalRating != null,
                  isFavourite: item.isFavourite,
                  watchCount: item.watchCount,
                  assetPath: item.work.isBundledPoster
                      ? item.work.posterPath
                      : null,
                  tmdbPosterPath: !item.work.isBundledPoster
                      ? item.work.posterPath
                      : null,
                  heroTag: 'work_poster_${item.work.id}',
                  statusMarker: MediaArtworkHelper.markerForItem(item),
                  onTap: () => onOpenDetails(item),
                  onLongPress: () => onQuickActions(item),
                  onBookmarkTap: item.isOnWatchlist
                      ? () => onToggleWatchlist(item)
                      : () => onQuickActions(item),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _LibraryDetailedListRow extends StatelessWidget {
  const _LibraryDetailedListRow({
    required this.item,
    required this.preferOriginal,
    required this.onOpenDetails,
    required this.onLogViewing,
    required this.onQuickActions,
  });

  final TrackedMediaItem item;
  final bool preferOriginal;
  final VoidCallback onOpenDetails;
  final VoidCallback onLogViewing;
  final VoidCallback onQuickActions;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    final MediaWork work = item.work;
    final ResolvedWatchLog? latestLog = item.latestWatchLog;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 11, 6, 11),
      child: Row(
        children: <Widget>[
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onOpenDetails,
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 56,
                    child: MediaArtworkHelper.buildPoster(
                      work,
                      borderRadius: 10,
                      showInnerRim: true,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                work.primaryTitle(
                                  preferOriginalTitles: preferOriginal,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: type.titleItem.copyWith(fontSize: 15.5),
                              ),
                            ),
                            if (item.isFavourite) ...<Widget>[
                              const SizedBox(width: 6),
                              Icon(
                                Icons.favorite_rounded,
                                size: 14,
                                color: colors.statusDanger,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          <String>[
                            if (work.releaseYear != null) '${work.releaseYear}',
                            work.mediumBadgeLabel,
                            if (work.formattedDuration != null)
                              work.formattedDuration!,
                          ].join(' • '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.subtitleOriginal.copyWith(fontSize: 12.5),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: <Widget>[
                            if (item.status != null)
                              AfterglowBadge(label: item.status!.displayLabel),
                            if (item.personalRating != null)
                              AfterglowBadge(
                                label: '★ ${item.personalRating!.displayLabel}',
                                foregroundColor: colors.ratingStar,
                              ),
                            if (latestLog != null)
                              AfterglowBadge(
                                label: item.watchCount > 1
                                    ? '${item.watchCount}× · ${latestLog.log.watchDate.formatCompact()}'
                                    : latestLog.log.watchDate.formatCompact(),
                                isBrandAccent: item.watchCount > 1,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          AfterglowIconButton(
            icon: Icons.add_task_rounded,
            semanticLabel: 'Log viewing for ${work.title}',
            onPressed: onLogViewing,
          ),
          AfterglowIconButton(
            icon: Icons.more_horiz_rounded,
            semanticLabel: 'More actions for ${work.title}',
            onPressed: onQuickActions,
          ),
        ],
      ),
    );
  }
}

class _ViewingDiaryRow extends StatelessWidget {
  const _ViewingDiaryRow({
    required this.diaryItem,
    required this.preferOriginal,
    required this.onOpenWork,
    required this.onEdit,
    required this.onDelete,
  });

  final WatchDiaryItem diaryItem;
  final bool preferOriginal;
  final VoidCallback onOpenWork;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    final MediaWork work = diaryItem.work;
    final ResolvedWatchLog resolved = diaryItem.resolvedLog;
    final WatchLog log = resolved.log;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      child: Row(
        children: <Widget>[
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onOpenWork,
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 50,
                    child: MediaArtworkHelper.buildPoster(
                      work,
                      borderRadius: 9,
                      showInnerRim: true,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          work.primaryTitle(
                            preferOriginalTitles: preferOriginal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.titleItem.copyWith(fontSize: 15),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          log.watchDate.formatHuman(),
                          style: type.subtitleOriginal.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: <Widget>[
                            AfterglowBadge(
                              label: resolved.isRewatch
                                  ? 'Rewatch · #${resolved.viewingNumber}'
                                  : 'First Watch',
                              isBrandAccent: resolved.isRewatch,
                            ),
                            if (log.ratingAtLog != null)
                              AfterglowBadge(
                                label: '★ ${log.ratingAtLog!.displayLabel}',
                                foregroundColor: colors.ratingStar,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          AfterglowIconButton(
            icon: Icons.edit_outlined,
            semanticLabel: 'Edit viewing log for ${work.title}',
            onPressed: onEdit,
          ),
          AfterglowIconButton(
            icon: Icons.delete_outline_rounded,
            semanticLabel: 'Delete viewing log for ${work.title}',
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
