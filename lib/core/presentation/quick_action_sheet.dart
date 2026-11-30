import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../application/tracking_providers.dart';
import '../domain/domain.dart';
import 'media_artwork_helper.dart';
import 'watch_log_sheet.dart';

/// Opens the quick-action bottom sheet on long-press or `•••` tap.
Future<void> showAfterglowQuickActionSheet(
  BuildContext context, {
  required String workId,
}) {
  final AfterglowColors colors = context.afterglowColors;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: colors.surfaceSheet,
    barrierColor: const Color(0xB8050508),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AfterglowSpacing.radiusSheet),
      ),
    ),
    builder: (BuildContext sheetContext) {
      return QuickActionSheet(workId: workId);
    },
  );
}

/// Fast tactile quick-action sheet for changing tracking status, favouriting,
/// scrubbing a `0.5–5.0★` rating, or logging a viewing without leaving context.
class QuickActionSheet extends ConsumerWidget {
  const QuickActionSheet({super.key, required this.workId});

  final String workId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<TrackedMediaItem?> itemAsync = ref.watch(
      trackedItemByIdProvider(workId),
    );
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    final bool preferOriginal =
        ref.watch(userPreferencesProvider).asData?.value.preferOriginalTitles ??
        false;

    final TrackedMediaItem? item = itemAsync.asData?.value;
    if (item == null) {
      return const SizedBox(height: 180);
    }

    final MediaWork work = item.work;
    final TrackingActionsController actions = ref.read(trackingActionsProvider);

    return SingleChildScrollView(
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
          Row(
            children: <Widget>[
              const SizedBox(width: AfterglowSpacing.minTouchTarget),
              Expanded(
                child: Center(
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
              ),
              AfterglowIconButton(
                icon: Icons.close_rounded,
                semanticLabel: 'Close quick actions',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          Row(
            children: <Widget>[
              SizedBox(
                width: 52,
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
                      work.primaryTitle(preferOriginalTitles: preferOriginal),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: type.sectionTitle.copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      <String>[
                        if (work.releaseYear != null) '${work.releaseYear}',
                        work.mediumBadgeLabel,
                        if (work.formattedDuration != null)
                          work.formattedDuration!,
                        if (item.watchCount > 0) 'Logged ${item.watchCount}×',
                      ].join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.subtitleOriginal,
                    ),
                  ],
                ),
              ),
              AfterglowIconButton(
                icon: item.isFavourite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                semanticLabel: item.isFavourite
                    ? 'Remove ${work.title} from favourites'
                    : 'Mark ${work.title} as favourite',
                isActive: item.isFavourite,
                activeColor: colors.statusDanger,
                onPressed: () => actions.toggleFavourite(work),
              ),
            ],
          ),

          const SizedBox(height: AfterglowSpacing.md),

          // Primary Quick Actions: Log Viewing & Open Details
          Wrap(
            spacing: AfterglowSpacing.xs,
            runSpacing: AfterglowSpacing.xs,
            children: <Widget>[
              AfterglowButton(
                label: item.watchCount > 0 ? 'Log Rewatch' : 'Log a Viewing',
                icon: Icons.add_task_rounded,
                variant: AfterglowButtonVariant.spotlightPearl,
                onPressed: () {
                  Navigator.of(context).pop();
                  showAfterglowWatchLogSheet(context, item: item);
                },
              ),
              AfterglowButton(
                label: 'History & Details',
                icon: Icons.open_in_new_rounded,
                variant: AfterglowButtonVariant.tonal,
                onPressed: () {
                  Navigator.of(context).pop();
                  context.push('/work/${work.id}');
                },
              ),
            ],
          ),

          const SizedBox(height: AfterglowSpacing.lg),
          Text('Collection status', style: type.titleItem),
          const SizedBox(height: AfterglowSpacing.xs),
          Wrap(
            spacing: AfterglowSpacing.xs,
            runSpacing: AfterglowSpacing.xs,
            children: <Widget>[
              for (final TrackingStatus candidate in TrackingStatus.values)
                AfterglowFilterChip(
                  label: candidate.displayLabel,
                  selected: item.status == candidate,
                  onSelected: (_) {
                    final TrackingStatus? next = item.status == candidate
                        ? null
                        : candidate;
                    actions.setStatus(work, next);
                  },
                ),
            ],
          ),

          const SizedBox(height: AfterglowSpacing.lg),
          Text('Personal rating', style: type.titleItem),
          const SizedBox(height: AfterglowSpacing.xs),
          HalfStarScrubber(
            rating: item.personalRating,
            semanticLabel: 'Personal rating for ${work.title}',
            onChanged: (HalfStarRating? next) {
              actions.setRating(work, next);
            },
          ),

          if (item.entry != null &&
              item.entry!.isActiveInCollection) ...<Widget>[
            const SizedBox(height: AfterglowSpacing.md),
            Align(
              alignment: Alignment.centerLeft,
              child: AfterglowButton(
                label: 'Remove from Library',
                icon: Icons.delete_outline_rounded,
                variant: AfterglowButtonVariant.outline,
                onPressed: () {
                  Navigator.of(context).pop();
                  actions.removeFromLibraryWithUndo(work);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
