import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/application/tracking_providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/presentation/media_artwork_helper.dart';
import '../../../core/presentation/quick_action_sheet.dart';
import '../../../design_system/design_system.dart';

/// Instant local-first Search screen (`0ms` local catalogue + personal library
/// matching ahead of Milestone 3's debounced TMDB Edge Gateway).
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialQuery,
  );
  late String _query = widget.initialQuery;
  String _selectedFilter = 'All';

  static const List<String> _filters = <String>[
    'All',
    'Movies',
    'Series',
    'Anime',
    'In Library',
    'Watchlist',
  ];

  static const List<String> _quickQueries = <String>[
    'Dune',
    'Severance',
    'Anime',
    'Nolan',
    'Miyazaki',
  ];

  @override
  void didUpdateWidget(covariant SearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialQuery != oldWidget.initialQuery &&
        widget.initialQuery != _query) {
      _controller.text = widget.initialQuery;
      _query = widget.initialQuery;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyQuery(String next) {
    _controller.text = next;
    _controller.selection = TextSelection.collapsed(offset: next.length);
    setState(() => _query = next);
  }

  bool _matchesItem(TrackedMediaItem item, String normalizedQuery) {
    final MediaWork work = item.work;
    final bool categoryOk = switch (_selectedFilter) {
      'Movies' => MediaCategoryFilter.movies.matches(work),
      'Series' => MediaCategoryFilter.series.matches(work),
      'Anime' => MediaCategoryFilter.anime.matches(work),
      'In Library' => item.isInCollection,
      'Watchlist' => item.isOnWatchlist,
      _ => true,
    };
    if (!categoryOk) {
      return false;
    }
    if (normalizedQuery.isEmpty) {
      return true;
    }
    return work.title.toLowerCase().contains(normalizedQuery) ||
        (work.originalTitle?.toLowerCase().contains(normalizedQuery) ??
            false) ||
        (work.creatorName?.toLowerCase().contains(normalizedQuery) ?? false) ||
        work.mediumBadgeLabel.toLowerCase().contains(normalizedQuery) ||
        work.genres.any(
          (String g) => g.toLowerCase().contains(normalizedQuery),
        );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<TrackedMediaItem>> catalogueAsync = ref.watch(
      trackedCatalogueProvider,
    );
    final bool preferOriginal =
        ref.watch(userPreferencesProvider).asData?.value.preferOriginalTitles ??
        false;
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    final Size viewport = MediaQuery.sizeOf(context);
    final AfterglowLayoutSize layoutTier = AfterglowSpacing.layoutSizeForWidth(
      viewport.width,
    );
    final double gutter = AfterglowSpacing.screenGutterForWidth(viewport.width);
    final double bottomClearance = layoutTier == AfterglowLayoutSize.compact
        ? AfterglowSpacing.floatingDockClearance
        : AfterglowSpacing.xxl;

    final String normalizedQuery = _query.trim().toLowerCase();

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          gutter,
          AfterglowSpacing.xxs,
          gutter,
          bottomClearance,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Architectural Pill Search Input
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceCard,
                borderRadius: BorderRadius.circular(
                  AfterglowSpacing.radiusPill,
                ),
                border: Border.all(
                  color: colors.borderHairline,
                  width: AfterglowSpacing.hairlineWidth,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 16,
                  right: 4,
                  top: 2,
                  bottom: 2,
                ),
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
                        controller: _controller,
                        onChanged: (String value) =>
                            setState(() => _query = value),
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => FocusScope.of(context).unfocus(),
                        style: type.bodyProse,
                        decoration: InputDecoration(
                          filled: false,
                          border: InputBorder.none,
                          hintText: 'Search movies, series, original titles, directors…',
                          hintStyle: type.bodyProse.copyWith(
                            color: colors.textTertiary,
                          ),
                        ),
                      ),
                    ),
                    if (_query.isNotEmpty)
                      AfterglowIconButton(
                        icon: Icons.close_rounded,
                        semanticLabel: 'Clear search query',
                        onPressed: () => _applyQuery(''),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AfterglowSpacing.sm),

            // Category & Library Scope Filters
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  for (int i = 0; i < _filters.length; i++) ...<Widget>[
                    AfterglowFilterChip(
                      label: _filters[i],
                      selected: _selectedFilter == _filters[i],
                      onSelected: (_) =>
                          setState(() => _selectedFilter = _filters[i]),
                    ),
                    if (i < _filters.length - 1)
                      const SizedBox(width: AfterglowSpacing.xs),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AfterglowSpacing.xs),

            // Accessible Quick-Query Suggestions
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  Text(
                    'SUGGESTED',
                    style: type.microBadge.copyWith(
                      fontSize: 10,
                      color: colors.textTertiary,
                    ),
                  ),
                  const SizedBox(width: AfterglowSpacing.xs),
                  for (int i = 0; i < _quickQueries.length; i++) ...<Widget>[
                    Semantics(
                      button: true,
                      label: 'Search ${_quickQueries[i]}',
                      excludeSemantics: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _applyQuery(_quickQueries[i]),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: AfterglowSpacing.minTouchTarget,
                          ),
                          child: Center(
                            child: AfterglowBadge(label: _quickQueries[i]),
                          ),
                        ),
                      ),
                    ),
                    if (i < _quickQueries.length - 1) const SizedBox(width: 6),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AfterglowSpacing.sm),

            catalogueAsync.when(
              loading: () => const Column(
                children: <Widget>[
                  AfterglowShimmerBlock(height: 84, borderRadius: 18),
                  SizedBox(height: AfterglowSpacing.sm),
                  AfterglowShimmerBlock(height: 84, borderRadius: 18),
                ],
              ),
              error: (Object error, _) => AfterglowEmptyStateCard(
                illustration: AfterglowIllustrationKind.calmNotice,
                title: 'Search is temporarily unavailable',
                message: error is StorageFailure
                    ? error.userMessage
                    : 'Unable to search your local catalogue right now.',
                primaryActionLabel: 'Retry',
                onPrimaryAction: () => ref.invalidate(trackedCatalogueProvider),
              ),
              data: (List<TrackedMediaItem> allItems) {
                final List<TrackedMediaItem> matches = allItems
                    .where(
                      (TrackedMediaItem item) =>
                          _matchesItem(item, normalizedQuery),
                    )
                    .toList(growable: false);

                if (matches.isEmpty) {
                  return AfterglowEmptyStateCard(
                    illustration: AfterglowIllustrationKind.calmNotice,
                    title: _query.trim().isEmpty
                        ? 'Nothing in $_selectedFilter yet'
                        : 'No matches for "${_query.trim()}"',
                    message: 'Try searching by original title, director, genre, or resetting active filters.',
                    primaryActionLabel: 'Reset Search',
                    onPrimaryAction: () {
                      setState(() => _selectedFilter = 'All');
                      _applyQuery('');
                    },
                  );
                }

                final TrackingActionsController actions = ref.read(
                  trackingActionsProvider,
                );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    AfterglowSectionHeader(
                      title: normalizedQuery.isEmpty
                          ? 'Catalogue on this device (${matches.length})'
                          : '${matches.length} ${matches.length == 1 ? 'match' : 'matches'}',
                    ),
                    const SizedBox(height: AfterglowSpacing.xs),
                    AfterglowSurfaceCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: <Widget>[
                          for (int i = 0; i < matches.length; i++) ...<Widget>[
                            _SearchResultRow(
                              item: matches[i],
                              preferOriginal: preferOriginal,
                              onOpenDetails: () =>
                                  context.push('/work/${matches[i].work.id}'),
                              onToggleWatchlist: () =>
                                  actions.toggleWatchlist(matches[i].work),
                              onOpenQuickActions: () =>
                                  showAfterglowQuickActionSheet(
                                    context,
                                    workId: matches[i].work.id,
                                  ),
                            ),
                            if (i < matches.length - 1)
                              Divider(
                                height: 1,
                                thickness: 1,
                                indent: 82,
                                endIndent: 14,
                                color: colors.borderHairline,
                              ),
                          ],
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResultRow extends StatelessWidget {
  const _SearchResultRow({
    required this.item,
    required this.preferOriginal,
    required this.onOpenDetails,
    required this.onToggleWatchlist,
    required this.onOpenQuickActions,
  });

  final TrackedMediaItem item;
  final bool preferOriginal;
  final VoidCallback onOpenDetails;
  final VoidCallback onToggleWatchlist;
  final VoidCallback onOpenQuickActions;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    final MediaWork work = item.work;
    final HalfStarRating? personalRating = item.personalRating;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      child: Row(
        children: <Widget>[
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onOpenDetails,
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 54,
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
                        Text(
                          work.primaryTitle(
                            preferOriginalTitles: preferOriginal,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: type.titleItem.copyWith(
                            fontSize: 15.5,
                            height: 20 / 15.5,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          <String>[
                            if (work.releaseYear != null) '${work.releaseYear}',
                            work.mediumBadgeLabel,
                            if (work.creatorName != null) work.creatorName!,
                          ].join(' • '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.subtitleOriginal.copyWith(fontSize: 12.5),
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            if (personalRating != null)
                              AfterglowBadge(
                                label: 'Your ★ ${personalRating.displayLabel}',
                                foregroundColor: colors.ratingStar,
                              )
                            else if (work.communityRating != null)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    Icons.star_rounded,
                                    size: 13,
                                    color: colors.ratingStarIcon,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    work.communityRating!.toStringAsFixed(1),
                                    style: type.metaTabular.copyWith(
                                      fontSize: 11.5,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            if (item.status != null && !item.isOnWatchlist)
                              AfterglowBadge(label: item.status!.displayLabel),
                            if (item.watchCount > 0)
                              AfterglowBadge(
                                label: 'Logged ${item.watchCount}×',
                              ),
                            if (work.formattedDuration != null)
                              Text(
                                work.formattedDuration!,
                                style: type.subtitleOriginal.copyWith(
                                  fontSize: 12,
                                  color: colors.textTertiary,
                                ),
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
            icon: item.isOnWatchlist
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded,
            semanticLabel: item.isOnWatchlist
                ? 'Remove ${work.title} from Watchlist'
                : 'Save ${work.title} to Watchlist',
            isActive: item.isOnWatchlist,
            onPressed: onToggleWatchlist,
          ),
          AfterglowIconButton(
            icon: Icons.more_horiz_rounded,
            semanticLabel: 'Quick actions for ${work.title}',
            onPressed: onOpenQuickActions,
          ),
        ],
      ),
    );
  }
}
