import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/afterglow_theme.dart';
import '../tokens/afterglow_colors.dart';
import '../tokens/afterglow_motion.dart';
import '../tokens/afterglow_spacing.dart';

/// Describes a primary top-level navigation destination inside [AdaptiveScaffold].
@immutable
class AfterglowDestination {
  const AfterglowDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Modern entertainment navigation shell adapting cleanly across:
/// - `< 600dp` ([AfterglowLayoutSize.compact]): District-inspired Floating
///   Translucent Stadium Pill Dock hovering above the bottom safe-area edge.
/// - `600..1024dp` ([AfterglowLayoutSize.medium]): Sleek Left Capsule Rail.
/// - `> 1024dp` ([AfterglowLayoutSize.expanded]): Persistent Navigation Sidebar.
class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.appBar,
    this.sidebarHeader,
    this.sidebarFooter,
  }) : assert(destinations.length >= 2, 'Provide at least 2 destinations.');

  final List<AfterglowDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? sidebarHeader;
  final Widget? sidebarFooter;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AfterglowTheme.overlayStyleFor(colors),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final AfterglowLayoutSize layoutSize =
              AfterglowSpacing.layoutSizeForWidth(constraints.maxWidth);

          return switch (layoutSize) {
            AfterglowLayoutSize.compact => Scaffold(
              backgroundColor: colors.surfaceCanvas,
              extendBody: true,
              appBar: appBar,
              body: body,
              bottomNavigationBar: _FloatingStadiumDock(
                destinations: destinations,
                selectedIndex: selectedIndex,
                onSelected: onDestinationSelected,
              ),
            ),
            AfterglowLayoutSize.medium => Scaffold(
              backgroundColor: colors.surfaceCanvas,
              appBar: appBar,
              body: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _MediumCapsuleRail(
                    destinations: destinations,
                    selectedIndex: selectedIndex,
                    onSelected: onDestinationSelected,
                  ),
                  Expanded(child: body),
                ],
              ),
            ),
            AfterglowLayoutSize.expanded => Scaffold(
              backgroundColor: colors.surfaceCanvas,
              body: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _ExpandedSidebar(
                    destinations: destinations,
                    selectedIndex: selectedIndex,
                    onSelected: onDestinationSelected,
                    header: sidebarHeader,
                    footer: sidebarFooter,
                  ),
                  Expanded(
                    child: Scaffold(
                      backgroundColor: Colors.transparent,
                      appBar: appBar,
                      body: body,
                    ),
                  ),
                ],
              ),
            ),
          };
        },
      ),
    );
  }
}

class _FloatingStadiumDock extends StatelessWidget {
  const _FloatingStadiumDock({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<AfterglowDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final bool isDark = colors.brightness == Brightness.dark;
    final double textScale =
        MediaQuery.textScalerOf(context).scale(12.0) / 12.0;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AfterglowSpacing.lg,
          0,
          AfterglowSpacing.lg,
          12,
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: textScale > 1.35 ? 380 : 332),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  AfterglowSpacing.radiusPill,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: isDark
                        ? const Color(0xA6000000)
                        : const Color(0x1C111118),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(
                  AfterglowSpacing.radiusPill,
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surfaceGlass,
                      borderRadius: BorderRadius.circular(
                        AfterglowSpacing.radiusPill,
                      ),
                      border: Border.all(
                        color: isDark
                            ? const Color(0x28FFFFFF)
                            : const Color(0x1A111118),
                        width: AfterglowSpacing.hairlineWidth,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: Row(
                        children: <Widget>[
                          for (
                            int index = 0;
                            index < destinations.length;
                            index++
                          )
                            Expanded(
                              child: _DockCapsuleItem(
                                destination: destinations[index],
                                selected: index == selectedIndex,
                                index: index,
                                totalCount: destinations.length,
                                onTap: () => onSelected(index),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockCapsuleItem extends StatefulWidget {
  const _DockCapsuleItem({
    required this.destination,
    required this.selected,
    required this.index,
    required this.totalCount,
    required this.onTap,
  });

  final AfterglowDestination destination;
  final bool selected;
  final int index;
  final int totalCount;
  final VoidCallback onTap;

  @override
  State<_DockCapsuleItem> createState() => _DockCapsuleItemState();
}

class _DockCapsuleItemState extends State<_DockCapsuleItem> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final bool isDark = colors.brightness == Brightness.dark;
    final Color activeCapsule = isDark
        ? const Color(0x24FFFFFF)
        : colors.spotlightPill;
    final Color fg = widget.selected
        ? (isDark ? const Color(0xFFFFFFFF) : colors.spotlightOnPill)
        : colors.textSecondary;

    return Semantics(
      button: true,
      selected: widget.selected,
      label:
          '${widget.destination.label}, tab ${widget.index + 1} of ${widget.totalCount}',
      excludeSemantics: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AfterglowSpacing.minTouchTarget,
              minHeight: AfterglowSpacing.minTouchTarget,
            ),
            child: AnimatedContainer(
              duration: AfterglowMotion.resolveDuration(
                context,
                AfterglowMotion.durationFast,
              ),
              curve: AfterglowMotion.curveStandard,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
              decoration: BoxDecoration(
                color: widget.selected ? activeCapsule : Colors.transparent,
                borderRadius: BorderRadius.circular(
                  AfterglowSpacing.radiusPill,
                ),
                border: _focused
                    ? Border.all(
                        color: colors.focusRing,
                        width: AfterglowSpacing.focusRingWidth,
                      )
                    : (widget.selected && isDark
                          ? Border.all(color: const Color(0x2EFFFFFF))
                          : null),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    widget.selected
                        ? widget.destination.selectedIcon
                        : widget.destination.icon,
                    size: 20,
                    color: fg,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: context.afterglowType.labelControl.copyWith(
                      fontSize: 11,
                      height: 14 / 11,
                      letterSpacing: 0.0,
                      fontWeight: widget.selected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MediumCapsuleRail extends StatelessWidget {
  const _MediumCapsuleRail({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<AfterglowDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        border: Border(
          right: BorderSide(
            color: colors.borderHairline,
            width: AfterglowSpacing.hairlineWidth,
          ),
        ),
      ),
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: 92,
          child: Column(
            children: <Widget>[
              const SizedBox(height: AfterglowSpacing.md),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AfterglowSpacing.xs,
                  ),
                  child: Column(
                    children: <Widget>[
                      for (int i = 0; i < destinations.length; i++) ...<Widget>[
                        _DockCapsuleItem(
                          destination: destinations[i],
                          selected: i == selectedIndex,
                          index: i,
                          totalCount: destinations.length,
                          onTap: () => onSelected(i),
                        ),
                        const SizedBox(height: AfterglowSpacing.xs),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpandedSidebar extends StatelessWidget {
  const _ExpandedSidebar({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.header,
    this.footer,
  });

  final List<AfterglowDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget? header;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        border: Border(
          right: BorderSide(
            color: colors.borderHairline,
            width: AfterglowSpacing.hairlineWidth,
          ),
        ),
      ),
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: 244,
          child: Padding(
            padding: const EdgeInsets.all(AfterglowSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (header != null) ...<Widget>[
                  header!,
                  const SizedBox(height: AfterglowSpacing.lg),
                ],
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        for (
                          int i = 0;
                          i < destinations.length;
                          i++
                        ) ...<Widget>[
                          _SidebarItem(
                            destination: destinations[i],
                            selected: i == selectedIndex,
                            index: i,
                            totalCount: destinations.length,
                            onTap: () => onSelected(i),
                          ),
                          const SizedBox(height: 6),
                        ],
                      ],
                    ),
                  ),
                ),
                ?footer,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarItem extends StatefulWidget {
  const _SidebarItem({
    required this.destination,
    required this.selected,
    required this.index,
    required this.totalCount,
    required this.onTap,
  });

  final AfterglowDestination destination;
  final bool selected;
  final int index;
  final int totalCount;
  final VoidCallback onTap;

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;

    return Semantics(
      button: true,
      selected: widget.selected,
      label:
          '${widget.destination.label}, section ${widget.index + 1} of ${widget.totalCount}',
      excludeSemantics: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AfterglowSpacing.minTouchTarget,
            ),
            child: AnimatedContainer(
              duration: AfterglowMotion.resolveDuration(
                context,
                AfterglowMotion.durationFast,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: widget.selected
                    ? colors.spotlightPill
                    : (_hovered ? colors.surfaceCard : Colors.transparent),
                borderRadius: BorderRadius.circular(
                  AfterglowSpacing.radiusPill,
                ),
                border: _focused
                    ? Border.all(
                        color: colors.focusRing,
                        width: AfterglowSpacing.focusRingWidth,
                      )
                    : null,
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    widget.selected
                        ? widget.destination.selectedIcon
                        : widget.destination.icon,
                    size: 20,
                    color: widget.selected
                        ? colors.spotlightOnPill
                        : colors.textSecondary,
                  ),
                  const SizedBox(width: AfterglowSpacing.sm),
                  Expanded(
                    child: Text(
                      widget.destination.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.afterglowType.labelControl.copyWith(
                        color: widget.selected
                            ? colors.spotlightOnPill
                            : colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
