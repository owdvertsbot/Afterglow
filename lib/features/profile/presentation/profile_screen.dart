import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/application/tracking_providers.dart';
import '../../../core/domain/domain.dart';
import '../../../design_system/design_system.dart';

/// Personal Cinema Profile & Local Preferences screen (`/profile`), opened
/// from the top-right `AfterglowAvatarButton`.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _navigateBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final LibrarySummaryCounts counts = ref.watch(librarySummaryCountsProvider);
    final UserPreferences prefs =
        ref.watch(userPreferencesProvider).asData?.value ??
        const UserPreferences();
    final TrackingActionsController actions = ref.read(trackingActionsProvider);
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    final Size viewport = MediaQuery.sizeOf(context);
    final AfterglowLayoutSize layoutTier = AfterglowSpacing.layoutSizeForWidth(
      viewport.width,
    );
    final double gutter = AfterglowSpacing.screenGutterForWidth(viewport.width);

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
        title: Text('Profile & Preferences', style: type.titleItem),
      ),
      body: AfterglowFeedbackBannerOverlay(
        layoutTier: layoutTier,
        child: AfterglowAmbientStage(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  AfterglowSpacing.xs,
                  gutter,
                  AfterglowSpacing.xxl,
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
                            spacing: AfterglowSpacing.sm,
                            runSpacing: AfterglowSpacing.xs,
                            children: <Widget>[
                              _StatMetricTile(
                                label: 'Completed',
                                value: '${counts.completed}',
                              ),
                              _StatMetricTile(
                                label: 'Watchlist',
                                value: '${counts.watchlist}',
                              ),
                              _StatMetricTile(
                                label: 'Favourites',
                                value: '${counts.favourites}',
                              ),
                              _StatMetricTile(
                                label: 'Viewing Logs',
                                value: '${counts.watchLogs}',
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
                            selected:
                                prefs.themePreference ==
                                AppThemePreference.dark,
                            onSelected: (_) => actions.setThemePreference(
                              AppThemePreference.dark,
                            ),
                          ),
                          AfterglowFilterChip(
                            label: 'Daylight Iris',
                            leadingIcon: Icons.wb_sunny_rounded,
                            selected:
                                prefs.themePreference ==
                                AppThemePreference.light,
                            onSelected: (_) => actions.setThemePreference(
                              AppThemePreference.light,
                            ),
                          ),
                          AfterglowFilterChip(
                            label: 'System',
                            selected:
                                prefs.themePreference ==
                                AppThemePreference.system,
                            onSelected: (_) => actions.setThemePreference(
                              AppThemePreference.system,
                            ),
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
                                selected: prefs.preferOriginalTitles,
                                onSelected: actions.setPreferOriginalTitles,
                              ),
                              AfterglowFilterChip(
                                label: 'Veil unwatched episode spoilers',
                                selected: prefs.hideUnwatchedEpisodeSpoilers,
                                onSelected:
                                    actions.setHideUnwatchedEpisodeSpoilers,
                              ),
                            ],
                          ),
                          const SizedBox(height: AfterglowSpacing.sm),
                          Text(
                            'Your library, ratings, and viewing logs are saved privately in '
                            'local storage on this device.',
                            style: type.subtitleOriginal.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AfterglowSpacing.md),
                          AfterglowButton(
                            label: 'Inspect Design System Studio',
                            icon: Icons.tune_rounded,
                            variant: AfterglowButtonVariant.tonal,
                            onPressed: () => context.push('/design-studio'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatMetricTile extends StatelessWidget {
  const _StatMetricTile({required this.label, required this.value});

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
