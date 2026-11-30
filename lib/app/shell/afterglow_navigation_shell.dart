import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/application/tracking_providers.dart';
import '../../core/domain/domain.dart';
import '../../design_system/design_system.dart';

/// Primary 4-tab *Ultraviolet Cinema* shell (`Home`, `Search`, `Watchlist`,
/// `Library`) with top-right `Profile` avatar and Predictive-Back-friendly tab
/// return behaviour.
class AfterglowNavigationShell extends ConsumerWidget {
  const AfterglowNavigationShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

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

  void _selectBranch(int index) {
    HapticFeedback.selectionClick();
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    final bool isDark = colors.brightness == Brightness.dark;
    final Size viewport = MediaQuery.sizeOf(context);
    final AfterglowLayoutSize layoutTier = AfterglowSpacing.layoutSizeForWidth(
      viewport.width,
    );
    final bool hasExpandedSidebar = layoutTier == AfterglowLayoutSize.expanded;

    final String expandedTitle = switch (navigationShell.currentIndex) {
      0 => 'Tonight on Afterglow',
      1 => 'Search Cinema & TV',
      2 => 'Your Watchlist',
      _ => 'Personal Library',
    };

    return PopScope(
      canPop: navigationShell.currentIndex == 0,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop && navigationShell.currentIndex != 0) {
          navigationShell.goBranch(0);
        }
      },
      child: AdaptiveScaffold(
        destinations: _destinations,
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _selectBranch,
        appBar: AppBar(
          titleSpacing: AfterglowSpacing.screenGutterForWidth(viewport.width),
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
              icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              semanticLabel: isDark
                  ? 'Switch to Daylight Iris light theme'
                  : 'Switch to Night Premiere dark theme',
              onPressed: () {
                ref
                    .read(trackingActionsProvider)
                    .setThemePreference(
                      isDark
                          ? AppThemePreference.light
                          : AppThemePreference.dark,
                    );
              },
            ),
            Padding(
              padding: const EdgeInsets.only(right: AfterglowSpacing.xs),
              child: AfterglowAvatarButton(
                semanticLabel: 'Open profile',
                onPressed: () => context.push('/profile'),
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
                  isDark ? 'NIGHT PREMIERE • LOCAL' : 'DAYLIGHT IRIS • LOCAL',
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
        body: AfterglowFeedbackBannerOverlay(
          layoutTier: layoutTier,
          child: AfterglowAmbientStage(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AfterglowSpacing.maxContentWidth,
                ),
                child: navigationShell,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
