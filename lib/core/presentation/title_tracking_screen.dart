import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../application/tracking_providers.dart';
import '../domain/domain.dart';
import 'media_artwork_helper.dart';
import 'quick_action_sheet.dart';
import 'watch_log_sheet.dart';

/// Dedicated Milestone 2 Title Tracking & Viewing History screen (`/work/:workId`).
///
/// Clearly separates a work's current **Collection Status & Personal Rating**
/// from its chronological **Viewing History (`Watch Logs`)** so viewers never
/// confuse status flags with individual watches or rewatches.
class TitleTrackingScreen extends ConsumerWidget {
  const TitleTrackingScreen({super.key, required this.workId});

  final String workId;

  void _navigateBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<TrackedMediaItem?> itemAsync = ref.watch(
      trackedItemByIdProvider(workId),
    );
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    final Size viewport = MediaQuery.sizeOf(context);
    final AfterglowLayoutSize layoutTier = AfterglowSpacing.layoutSizeForWidth(
      viewport.width,
    );
    final double gutter = AfterglowSpacing.screenGutterForWidth(viewport.width);
    final bool preferOriginal =
        ref.watch(userPreferencesProvider).asData?.value.preferOriginalTitles ??
        false;

    return Scaffold(
      backgroundColor: colors.surfaceCanvas,
      appBar: AppBar(
        leadingWidth: 56,
        leading: Padding(
          padding: const EdgeInsets.only(left: AfterglowSpacing.xs),
          child: AfterglowIconButton(
            icon: Icons.arrow_back_rounded,
            semanticLabel: 'Back',
            onPressed: () => _navigateBack(context),
          ),
        ),
        title: Text(
          'Tracking & History',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: type.titleItem,
        ),
        actions: <Widget>[
          if (itemAsync.asData?.value
              case final TrackedMediaItem loaded) ...<Widget>[
            AfterglowIconButton(
              icon: loaded.isFavourite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              semanticLabel: loaded.isFavourite
                  ? 'Remove from favourites'
                  : 'Add to favourites',
              isActive: loaded.isFavourite,
              activeColor: colors.statusDanger,
              onPressed: () => ref
                  .read(trackingActionsProvider)
                  .toggleFavourite(loaded.work),
            ),
            Padding(
              padding: const EdgeInsets.only(right: AfterglowSpacing.xs),
              child: AfterglowIconButton(
                icon: Icons.more_horiz_rounded,
                semanticLabel: 'More tracking options',
                onPressed: () => showAfterglowQuickActionSheet(
                  context,
                  workId: loaded.work.id,
                  isOnDetailScreen: true,
                ),
              ),
            ),
          ],
        ],
      ),
      body: AfterglowFeedbackBannerOverlay(
        layoutTier: layoutTier,
        hasFloatingDock: false,
        child: AfterglowAmbientStage(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: itemAsync.when(
                loading: () => SingleChildScrollView(
                  padding: EdgeInsets.all(gutter),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      AfterglowImage.tonalPlaceholder(
                        aspectRatio: AfterglowAspectRatio.widescreen16x9,
                        borderRadius: AfterglowSpacing.radiusPosterHero,
                        showInnerRim: true,
                      ),
                      SizedBox(height: AfterglowSpacing.md),
                      AfterglowShimmerBlock(height: 140, borderRadius: 18),
                    ],
                  ),
                ),
                error: (Object error, _) => Padding(
                  padding: EdgeInsets.all(gutter),
                  child: AfterglowEmptyStateCard(
                    illustration: AfterglowIllustrationKind.calmNotice,
                    title: 'Unable to load this title',
                    message: error is StorageFailure ? error.userMessage : 'Your local library could not read this record right now.',
                    primaryActionLabel: 'Go Back',
                    onPrimaryAction: () => _navigateBack(context),
                  ),
                ),
                data: (TrackedMediaItem? item) {
                  if (item == null) {
                    return Padding(
                      padding: EdgeInsets.all(gutter),
                      child: AfterglowEmptyStateCard(
                        illustration: AfterglowIllustrationKind.calmNotice,
                        title: 'Title not found in local catalogue',
                        message: 'This title may have been removed or is not cached on this device.',
                        primaryActionLabel: 'Back to Home',
                        onPrimaryAction: () => context.go('/'),
                      ),
                    );
                  }

                  final MediaWork work = item.work;
                  final String primaryTitle = work.primaryTitle(
                    preferOriginalTitles: preferOriginal,
                  );
                  final String? secondaryTitle = work.secondaryTitle(
                    preferOriginalTitles: preferOriginal,
                  );
                  final TrackingActionsController actions = ref.read(
                    trackingActionsProvider,
                  );

                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      gutter,
                      AfterglowSpacing.xs,
                      gutter,
                      AfterglowSpacing.xxl + 48,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        // Unobstructed Cinematic Stage Card
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.surfaceCard,
                            borderRadius: BorderRadius.circular(
                              AfterglowSpacing.radiusPosterHero,
                            ),
                            border: Border.all(
                              color: colors.borderHairline,
                              width: AfterglowSpacing.hairlineWidth,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              AfterglowSpacing.radiusPosterHero,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                if (work.backdropPath != null)
                                  Stack(
                                    children: <Widget>[
                                      MediaArtworkHelper.buildWidescreenBackdrop(
                                        work,
                                        aspectRatio: viewport.width >= 720
                                            ? AfterglowAspectRatio.ultrawide21x9
                                            : AfterglowAspectRatio
                                                  .widescreen16x9,
                                      ),
                                      Positioned(
                                        left: 0,
                                        right: 0,
                                        bottom: 0,
                                        height: 56,
                                        child: IgnorePointer(
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: <Color>[
                                                  colors.surfaceCard.withValues(
                                                    alpha: 0.0,
                                                  ),
                                                  colors.surfaceCard,
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                Padding(
                                  padding: const EdgeInsets.all(
                                    AfterglowSpacing.md,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      SizedBox(
                                        width: viewport.width >= 600 ? 124 : 96,
                                        child:
                                            !AfterglowMotion.isReducedMotion(
                                              context,
                                            )
                                            ? Hero(
                                                tag: 'work_poster_${work.id}',
                                                child:
                                                    MediaArtworkHelper.buildPoster(
                                                      work,
                                                      borderRadius: 14,
                                                      showInnerRim: true,
                                                    ),
                                              )
                                            : MediaArtworkHelper.buildPoster(
                                                work,
                                                borderRadius: 14,
                                                showInnerRim: true,
                                              ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Wrap(
                                              spacing: 6,
                                              runSpacing: 4,
                                              children: <Widget>[
                                                AfterglowBadge(
                                                  label: work.mediumBadgeLabel,
                                                ),
                                                if (work.formattedDuration !=
                                                    null)
                                                  AfterglowBadge(
                                                    label:
                                                        work.formattedDuration!,
                                                  ),
                                                if (item.watchCount > 0)
                                                  AfterglowBadge(
                                                    label:
                                                        'Watched ${item.watchCount}×',
                                                    isBrandAccent:
                                                        item.watchCount > 1,
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              primaryTitle,
                                              style: type.headlineScreen
                                                  .copyWith(fontSize: 22),
                                            ),
                                            if (secondaryTitle !=
                                                null) ...<Widget>[
                                              const SizedBox(height: 2),
                                              Text(
                                                secondaryTitle,
                                                style: type.subtitleOriginal,
                                              ),
                                            ],
                                            const SizedBox(height: 4),
                                            Text(
                                              <String>[
                                                if (work.releaseYear != null)
                                                  '${work.releaseYear}',
                                                if (work.creatorName != null)
                                                  work.creatorName!,
                                              ].join(' • '),
                                              style: type.subtitleOriginal,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (work.synopsis != null &&
                                    work.synopsis!.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      AfterglowSpacing.md,
                                      0,
                                      AfterglowSpacing.md,
                                      AfterglowSpacing.md,
                                    ),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth:
                                            AfterglowSpacing.maxProseWidth,
                                      ),
                                      child: Text(
                                        work.synopsis!,
                                        style: type.bodyProse.copyWith(
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: AfterglowSpacing.lg),

                        // Section A: Collection Status & Personal Rating
                        const AfterglowSectionHeader(
                          title: 'Your status & rating',
                          subtitle: 'Where this title lives in your library right now',
                        ),
                        const SizedBox(height: AfterglowSpacing.xs),
                        AfterglowSurfaceCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Wrap(
                                spacing: AfterglowSpacing.xs,
                                runSpacing: AfterglowSpacing.xs,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: <Widget>[
                                  AfterglowButton(
                                    label: item.watchCount > 0
                                        ? 'Log Rewatch'
                                        : 'Log a Viewing',
                                    icon: Icons.add_task_rounded,
                                    variant:
                                        AfterglowButtonVariant.spotlightPearl,
                                    onPressed: () => showAfterglowWatchLogSheet(
                                      context,
                                      item: item,
                                    ),
                                  ),
                                  if (item.watchCount > 0)
                                    AfterglowBadge(
                                      label: 'Logged ${item.watchCount}×',
                                      isBrandAccent: item.watchCount > 1,
                                    ),
                                ],
                              ),
                              const SizedBox(height: AfterglowSpacing.md),
                              Wrap(
                                spacing: AfterglowSpacing.xs,
                                runSpacing: AfterglowSpacing.xs,
                                children: <Widget>[
                                  for (final TrackingStatus candidate
                                      in TrackingStatus.values)
                                    AfterglowFilterChip(
                                      label: candidate.displayLabel,
                                      selected: item.status == candidate,
                                      onSelected: (_) {
                                        final TrackingStatus? next =
                                            item.status == candidate
                                            ? null
                                            : candidate;
                                        actions.setStatus(work, next);
                                      },
                                    ),
                                ],
                              ),
                              const SizedBox(height: AfterglowSpacing.md),
                              Text(
                                'Personal half-star rating',
                                style: type.labelControl.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: AfterglowSpacing.xs),
                              HalfStarScrubber(
                                rating: item.personalRating,
                                semanticLabel:
                                    'Personal rating for ${work.title}',
                                onChangeCommitted: (HalfStarRating? next) {
                                  actions.setRating(
                                    work,
                                    next,
                                    showBanner: true,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: AfterglowSpacing.lg),

                        // Section B: Viewing History (Logs & Rewatches)
                        AfterglowSectionHeader(
                          title: item.watchCount == 0
                              ? 'Viewing history'
                              : 'Viewing history (${item.watchCount})',
                          subtitle:
                              'Individual watches and rewatches over time',
                          actionLabel: item.watchCount > 0
                              ? 'Log rewatch'
                              : 'Log viewing',
                          onActionTap: () =>
                              showAfterglowWatchLogSheet(context, item: item),
                        ),
                        const SizedBox(height: AfterglowSpacing.xs),

                        if (item.watchLogs.isEmpty)
                          AfterglowEmptyStateCard(
                            illustration:
                                AfterglowIllustrationKind.viewingDiary,
                            title: item.isCompleted
                                ? 'Marked Completed without a logged date'
                                : 'No viewings logged yet',
                            message: item.isCompleted
                                ? 'Add a viewing log anytime if you want to remember the exact day, month, year, or rewatch count.'
                                : 'Record when you watched this—with Exact Day, Month & Year, Year Only, or Watched in Past.',
                            primaryActionLabel: 'Log a Viewing',
                            primaryActionIcon: Icons.add_rounded,
                            onPrimaryAction: () =>
                                showAfterglowWatchLogSheet(context, item: item),
                          )
                        else
                          AfterglowSurfaceCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: <Widget>[
                                for (
                                  int i = 0;
                                  i < item.watchLogs.length;
                                  i++
                                ) ...<Widget>[
                                  _WatchLogHistoryRow(
                                    work: work,
                                    resolved: item.watchLogs[i],
                                    onEdit: () => showAfterglowWatchLogSheet(
                                      context,
                                      item: item,
                                      existingLog: item.watchLogs[i],
                                    ),
                                    onDelete: () =>
                                        actions.deleteViewingLogWithUndo(
                                          work: work,
                                          logId: item.watchLogs[i].log.id,
                                        ),
                                  ),
                                  if (i < item.watchLogs.length - 1)
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      indent: 16,
                                      endIndent: 16,
                                      color: colors.borderHairline,
                                    ),
                                ],
                              ],
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WatchLogHistoryRow extends StatelessWidget {
  const _WatchLogHistoryRow({
    required this.work,
    required this.resolved,
    required this.onEdit,
    required this.onDelete,
  });

  final MediaWork work;
  final ResolvedWatchLog resolved;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    final WatchLog log = resolved.log;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    AfterglowBadge(
                      label: resolved.isRewatch
                          ? 'Rewatch · #${resolved.viewingNumber}'
                          : 'Viewing #${resolved.viewingNumber}',
                      isBrandAccent: resolved.isRewatch,
                    ),
                    if (log.ratingAtLog != null)
                      AfterglowBadge(
                        label: '★ ${log.ratingAtLog!.displayLabel}',
                        foregroundColor: colors.ratingStar,
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  log.watchDate.formatHuman(),
                  style: type.titleItem.copyWith(fontSize: 15.5),
                ),
                Text(
                  log.watchDate.precision.displayLabel,
                  style: type.subtitleOriginal.copyWith(
                    fontSize: 12,
                    color: colors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          AfterglowIconButton(
            icon: Icons.edit_outlined,
            semanticLabel:
                'Edit viewing log ${log.watchDate.formatHuman()} for ${work.title}',
            onPressed: onEdit,
          ),
          AfterglowIconButton(
            icon: Icons.delete_outline_rounded,
            semanticLabel:
                'Delete viewing log ${log.watchDate.formatHuman()} for ${work.title}',
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
