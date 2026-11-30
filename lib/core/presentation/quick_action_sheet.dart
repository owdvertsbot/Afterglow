import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../application/tracking_providers.dart';
import '../domain/domain.dart';
import 'media_artwork_helper.dart';
import 'watch_log_sheet.dart';

sealed class _QuickSheetFollowUp {
  const _QuickSheetFollowUp();
}

final class _OpenWatchLogFollowUp extends _QuickSheetFollowUp {
  const _OpenWatchLogFollowUp(this.item);
  final TrackedMediaItem item;
}

final class _OpenDetailsFollowUp extends _QuickSheetFollowUp {
  const _OpenDetailsFollowUp(this.workId);
  final String workId;
}

/// Opens the quick-action bottom sheet on long-press or `•••` tap, sequencing
/// any follow-up modal or route push on [callerContext] after dismissal (`M-6`).
Future<void> showAfterglowQuickActionSheet(
  BuildContext callerContext, {
  required String workId,
  bool isOnDetailScreen = false,
}) async {
  final AfterglowColors colors = callerContext.afterglowColors;
  final _QuickSheetFollowUp? followUp =
      await showModalBottomSheet<_QuickSheetFollowUp>(
        context: callerContext,
        useRootNavigator: true,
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
          return QuickActionSheet(
            workId: workId,
            isOnDetailScreen: isOnDetailScreen,
          );
        },
      );

  if (!callerContext.mounted || followUp == null) {
    return;
  }

  switch (followUp) {
    case _OpenWatchLogFollowUp(:final TrackedMediaItem item):
      await showAfterglowWatchLogSheet(callerContext, item: item);
    case _OpenDetailsFollowUp(:final String workId):
      await callerContext.push('/work/$workId');
  }
}

/// Fast tactile quick-action sheet for changing tracking status, favouriting,
/// scrubbing a `0.5–5.0★` rating (`H-1`), removing active Collection membership
/// without destroying viewing history (`H-2`), or logging a viewing (`M-6`).
class QuickActionSheet extends ConsumerWidget {
  const QuickActionSheet({
    super.key,
    required this.workId,
    this.isOnDetailScreen = false,
  });

  final String workId;
  final bool isOnDetailScreen;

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

          // Primary Quick Actions: Log Viewing & Open Details (hidden when already on detail screen)
          Wrap(
            spacing: AfterglowSpacing.xs,
            runSpacing: AfterglowSpacing.xs,
            children: <Widget>[
              AfterglowButton(
                label: item.watchCount > 0 ? 'Log Rewatch' : 'Log a Viewing',
                icon: Icons.add_task_rounded,
                variant: AfterglowButtonVariant.spotlightPearl,
                onPressed: () {
                  Navigator.of(context).pop(_OpenWatchLogFollowUp(item));
                },
              ),
              if (!isOnDetailScreen)
                AfterglowButton(
                  label: 'History & Details',
                  icon: Icons.open_in_new_rounded,
                  variant: AfterglowButtonVariant.tonal,
                  onPressed: () {
                    Navigator.of(context).pop(_OpenDetailsFollowUp(work.id));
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
            onChangeCommitted: (HalfStarRating? next) {
              actions.setRating(work, next, showBanner: true);
            },
          ),

          if (item.isInCollection) ...<Widget>[
            const SizedBox(height: AfterglowSpacing.md),
            Align(
              alignment: Alignment.centerLeft,
              child: AfterglowButton(
                label: 'Remove from Collection',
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
