import 'dart:async' show unawaited;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../application/tracking_providers.dart';
import '../domain/domain.dart';
import 'media_artwork_helper.dart';

/// Opens the *Ultraviolet Cinema* modal bottom sheet for recording a new
/// viewing or editing an existing [ResolvedWatchLog].
Future<void> showAfterglowWatchLogSheet(
  BuildContext context, {
  required TrackedMediaItem item,
  ResolvedWatchLog? existingLog,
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
      return WatchLogSheet(item: item, existingLog: existingLog);
    },
  );
}

/// Effortless viewing & rewatch recorder supporting all four approved
/// historical date precisions (`Exact Day`, `Month & Year`, `Year Only`, and
/// `Watched in Past`) without inventing calendar dates.
class WatchLogSheet extends ConsumerStatefulWidget {
  const WatchLogSheet({super.key, required this.item, this.existingLog});

  final TrackedMediaItem item;
  final ResolvedWatchLog? existingLog;

  @override
  ConsumerState<WatchLogSheet> createState() => _WatchLogSheetState();
}

class _WatchLogSheetState extends ConsumerState<WatchLogSheet> {
  late final DateTime _today = DateTime.now();
  late WatchDatePrecision _precision;
  late int _year;
  late int _month;
  late int _day;
  HalfStarRating? _rating;
  bool _manualRewatch = false;
  bool _markCompleted = true;
  bool _syncOverallRating = true;
  bool _submitting = false;
  String? _validationError;

  bool get _isEditing => widget.existingLog != null;

  @override
  void initState() {
    super.initState();
    final ResolvedWatchLog? editing = widget.existingLog;
    if (editing != null) {
      final FlexibleWatchDate date = editing.log.watchDate;
      _precision = date.precision;
      _year = date.year ?? _today.year;
      _month = date.month ?? _today.month;
      _day =
          date.day ??
          _today.day.clamp(1, FlexibleWatchDate.daysInMonth(_year, _month));
      _rating = editing.log.ratingAtLog;
      _manualRewatch = editing.log.isRewatchOverride ?? editing.isRewatch;
      _syncOverallRating = false;
    } else {
      _precision = WatchDatePrecision.exactDay;
      _year = _today.year;
      _month = _today.month;
      _day = _today.day;
      _rating = widget.item.personalRating;
      _manualRewatch = false;
      _markCompleted =
          widget.item.work.mediaType == MediaType.movie ||
          widget.item.isOnWatchlist;
      _syncOverallRating = true;
    }
  }

  void _clampDayIfNeeded() {
    final int maxDay = FlexibleWatchDate.daysInMonth(_year, _month);
    if (_day > maxDay) {
      _day = maxDay;
    }
  }

  void _selectQuickDate(DateTime target) {
    HapticFeedback.selectionClick();
    setState(() {
      _precision = WatchDatePrecision.exactDay;
      _year = target.year;
      _month = target.month;
      _day = target.day;
      _validationError = null;
    });
  }

  Future<void> _openCalendarPicker() async {
    final DateTime initial = DateTime(
      _year.clamp(FlexibleWatchDate.minYear, _today.year + 1),
      _month,
      _day.clamp(1, FlexibleWatchDate.daysInMonth(_year, _month)),
    );
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(_today) ? _today : initial,
      firstDate: DateTime(FlexibleWatchDate.minYear),
      lastDate: DateTime(_today.year + 1, 12, 31),
    );
    if (picked != null && mounted) {
      _selectQuickDate(picked);
    }
  }

  FlexibleWatchDate _buildSelectedWatchDate() {
    return switch (_precision) {
      WatchDatePrecision.exactDay => FlexibleWatchDate.exactDay(
        year: _year,
        month: _month,
        day: _day,
      ),
      WatchDatePrecision.yearMonth => FlexibleWatchDate.yearMonth(
        year: _year,
        month: _month,
      ),
      WatchDatePrecision.yearOnly => FlexibleWatchDate.yearOnly(year: _year),
      WatchDatePrecision.unknownPast => const FlexibleWatchDate.unknownPast(),
    };
  }

  Future<void> _handleSave() async {
    if (_submitting) {
      return;
    }
    final FlexibleWatchDate validatedDate;
    try {
      validatedDate = _buildSelectedWatchDate();
    } on DomainValidationException catch (e) {
      setState(() => _validationError = e.userMessage);
      return;
    }

    setState(() {
      _submitting = true;
      _validationError = null;
    });

    try {
      final TrackingActionsController actions = ref.read(
        trackingActionsProvider,
      );
      final bool hasPriorLogs = _isEditing
          ? widget.existingLog!.viewingNumber > 1
          : widget.item.watchCount > 0;
      final bool? rewatchOverride = hasPriorLogs
          ? null
          : (_manualRewatch ? true : null);

      if (_isEditing) {
        final WatchLog? updated = await actions.updateViewingLog(
          work: widget.item.work,
          logId: widget.existingLog!.log.id,
          watchDate: validatedDate,
          ratingAtLog: _rating,
          isRewatchOverride: rewatchOverride,
          syncOverallRating: _syncOverallRating,
        );
        if (updated != null && mounted) {
          unawaited(HapticFeedback.lightImpact());
          Navigator.of(context).pop();
        }
      } else {
        final WatchLog? created = await actions.logViewing(
          work: widget.item.work,
          watchDate: validatedDate,
          rating: _rating,
          updateOverallRating: _syncOverallRating && _rating != null,
          isRewatchOverride: rewatchOverride,
          markCompletedIfQueued: _markCompleted,
        );
        if (created != null && mounted) {
          unawaited(HapticFeedback.lightImpact());
          Navigator.of(context).pop();
        }
      }
    } on DomainValidationException catch (e) {
      if (mounted) {
        setState(() => _validationError = e.userMessage);
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _handleDeleteExisting() async {
    if (!_isEditing || _submitting) {
      return;
    }
    setState(() => _submitting = true);
    try {
      await ref
          .read(trackingActionsProvider)
          .deleteViewingLogWithUndo(
            work: widget.item.work,
            logId: widget.existingLog!.log.id,
          );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;
    final MediaWork work = widget.item.work;
    final bool preferOriginal =
        ref.watch(userPreferencesProvider).asData?.value.preferOriginalTitles ??
        false;
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final int nextViewingNumber = _isEditing
        ? widget.existingLog!.viewingNumber
        : widget.item.watchCount + 1;
    final bool autoRewatch = nextViewingNumber > 1;
    final bool effectiveRewatch = autoRewatch || _manualRewatch;

    final FlexibleWatchDate previewDate = _buildSelectedWatchDate();

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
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
            // Top sheet handle + Accessible Close action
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
                  semanticLabel: 'Close viewing log sheet',
                  onPressed: _submitting
                      ? null
                      : () => Navigator.of(context).pop(),
                ),
              ],
            ),

            // Title Context Header
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: <Widget>[
                          AfterglowBadge(
                            label: _isEditing
                                ? 'Edit Viewing #$nextViewingNumber'
                                : (effectiveRewatch
                                      ? 'Rewatch · Viewing #$nextViewingNumber'
                                      : 'Log Viewing'),
                            isBrandAccent: effectiveRewatch,
                          ),
                          AfterglowBadge(label: work.mediumBadgeLabel),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        work.primaryTitle(preferOriginalTitles: preferOriginal),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: type.sectionTitle.copyWith(fontSize: 18),
                      ),
                      if (work.releaseYear != null)
                        Text(
                          '${work.releaseYear}${work.formattedDuration != null ? ' • ${work.formattedDuration}' : ''}',
                          style: type.subtitleOriginal,
                        ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: AfterglowSpacing.lg),

            // 1. Date Precision Mode Selector
            Text('When did you watch it?', style: type.titleItem),
            const SizedBox(height: AfterglowSpacing.xs),
            Wrap(
              spacing: AfterglowSpacing.xs,
              runSpacing: AfterglowSpacing.xs,
              children: <Widget>[
                for (final WatchDatePrecision mode in WatchDatePrecision.values)
                  AfterglowFilterChip(
                    label: mode.displayLabel,
                    selected: _precision == mode,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _precision = mode;
                        _clampDayIfNeeded();
                        _validationError = null;
                      });
                    },
                  ),
              ],
            ),

            const SizedBox(height: AfterglowSpacing.sm),

            // Adaptive Date Controls per Precision
            AfterglowSurfaceCard(
              tone: AfterglowSurfaceTone.card,
              padding: const EdgeInsets.all(AfterglowSpacing.md),
              child: switch (_precision) {
                WatchDatePrecision.exactDay => _ExactDayControls(
                  today: _today,
                  year: _year,
                  month: _month,
                  day: _day,
                  previewText: previewDate.formatHuman(),
                  onSelectToday: () => _selectQuickDate(_today),
                  onSelectYesterday: () => _selectQuickDate(
                    _today.subtract(const Duration(days: 1)),
                  ),
                  onOpenCalendar: _openCalendarPicker,
                  onYearChanged: (int nextYear) {
                    setState(() {
                      _year = nextYear;
                      _clampDayIfNeeded();
                    });
                  },
                  onMonthChanged: (int nextMonth) {
                    setState(() {
                      _month = nextMonth;
                      _clampDayIfNeeded();
                    });
                  },
                  onDayChanged: (int nextDay) {
                    setState(() => _day = nextDay);
                  },
                ),
                WatchDatePrecision.yearMonth => _YearMonthControls(
                  currentYear: _today.year,
                  year: _year,
                  month: _month,
                  previewText: previewDate.formatHuman(),
                  onYearChanged: (int nextYear) =>
                      setState(() => _year = nextYear),
                  onMonthChanged: (int nextMonth) =>
                      setState(() => _month = nextMonth),
                ),
                WatchDatePrecision.yearOnly => _YearOnlyControls(
                  currentYear: _today.year,
                  year: _year,
                  releaseYear: work.releaseYear,
                  onYearChanged: (int nextYear) =>
                      setState(() => _year = nextYear),
                ),
                WatchDatePrecision.unknownPast => Row(
                  children: <Widget>[
                    Icon(
                      Icons.history_rounded,
                      size: 22,
                      color: colors.accentHighlight,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Recorded as "${previewDate.formatHuman()}" — keeps your '
                        'viewing count accurate without inventing a calendar date.',
                        style: type.bodyProse.copyWith(
                          fontSize: 13.5,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              },
            ),

            const SizedBox(height: AfterglowSpacing.lg),

            // 2. Half-Star Rating on Viewing
            Text('Your rating', style: type.titleItem),
            const SizedBox(height: AfterglowSpacing.xs),
            HalfStarScrubber(
              rating: _rating,
              semanticLabel: 'Rating for ${work.title}',
              onChanged: (HalfStarRating? next) {
                setState(() => _rating = next);
              },
            ),

            const SizedBox(height: AfterglowSpacing.md),

            // 3. Rewatch & Status Coordination
            Wrap(
              spacing: AfterglowSpacing.xs,
              runSpacing: AfterglowSpacing.xs,
              children: <Widget>[
                if (!autoRewatch)
                  AfterglowFilterChip(
                    label: 'Seen before (Rewatch)',
                    leadingIcon: Icons.replay_rounded,
                    selected: _manualRewatch,
                    onSelected: (bool next) =>
                        setState(() => _manualRewatch = next),
                  ),
                if (!_isEditing && widget.item.isOnWatchlist)
                  AfterglowFilterChip(
                    label: 'Move Watchlist → Completed',
                    selected: _markCompleted,
                    onSelected: (bool next) =>
                        setState(() => _markCompleted = next),
                  ),
                if (_isEditing && _rating != null)
                  AfterglowFilterChip(
                    label: 'Update overall title rating',
                    selected: _syncOverallRating,
                    onSelected: (bool next) =>
                        setState(() => _syncOverallRating = next),
                  ),
              ],
            ),

            if (_validationError != null) ...<Widget>[
              const SizedBox(height: AfterglowSpacing.sm),
              AfterglowSurfaceCard(
                tone: AfterglowSurfaceTone.subtle,
                borderRadius: AfterglowSpacing.radiusCompactTile,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.error_outline_rounded,
                      size: 18,
                      color: colors.statusDanger,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _validationError!,
                        style: type.subtitleOriginal.copyWith(
                          color: colors.statusDanger,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: AfterglowSpacing.lg),

            // Primary Save + Optional Delete Actions
            Wrap(
              spacing: AfterglowSpacing.sm,
              runSpacing: AfterglowSpacing.xs,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                AfterglowButton(
                  label: _submitting
                      ? 'Saving…'
                      : (_isEditing ? 'Save Changes' : 'Save Viewing'),
                  icon: Icons.check_rounded,
                  variant: AfterglowButtonVariant.spotlightPearl,
                  onPressed: _submitting ? null : _handleSave,
                ),
                if (_isEditing)
                  AfterglowButton(
                    label: 'Delete Log',
                    icon: Icons.delete_outline_rounded,
                    variant: AfterglowButtonVariant.outline,
                    onPressed: _submitting ? null : _handleDeleteExisting,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ExactDayControls extends StatelessWidget {
  const _ExactDayControls({
    required this.today,
    required this.year,
    required this.month,
    required this.day,
    required this.previewText,
    required this.onSelectToday,
    required this.onSelectYesterday,
    required this.onOpenCalendar,
    required this.onYearChanged,
    required this.onMonthChanged,
    required this.onDayChanged,
  });

  final DateTime today;
  final int year;
  final int month;
  final int day;
  final String previewText;
  final VoidCallback onSelectToday;
  final VoidCallback onSelectYesterday;
  final VoidCallback onOpenCalendar;
  final ValueChanged<int> onYearChanged;
  final ValueChanged<int> onMonthChanged;
  final ValueChanged<int> onDayChanged;

  @override
  Widget build(BuildContext context) {
    final DateTime yesterday = today.subtract(const Duration(days: 1));
    final bool isToday =
        year == today.year && month == today.month && day == today.day;
    final bool isYesterday =
        year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
    final int maxDays = FlexibleWatchDate.daysInMonth(year, month);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: AfterglowSpacing.xs,
          runSpacing: AfterglowSpacing.xs,
          children: <Widget>[
            AfterglowFilterChip(
              label: 'Today',
              selected: isToday,
              onSelected: (_) => onSelectToday(),
            ),
            AfterglowFilterChip(
              label: 'Yesterday',
              selected: isYesterday,
              onSelected: (_) => onSelectYesterday(),
            ),
            AfterglowButton(
              label: previewText,
              icon: Icons.calendar_month_rounded,
              variant: AfterglowButtonVariant.tonal,
              semanticLabel: 'Pick exact date, currently $previewText',
              onPressed: onOpenCalendar,
            ),
          ],
        ),
        const SizedBox(height: AfterglowSpacing.sm),
        Wrap(
          spacing: AfterglowSpacing.xs,
          runSpacing: AfterglowSpacing.xs,
          children: <Widget>[
            _StepperPill(
              label: 'Day $day',
              semanticLabel: 'Watched day',
              onDecrement: day > 1 ? () => onDayChanged(day - 1) : null,
              onIncrement: day < maxDays ? () => onDayChanged(day + 1) : null,
            ),
            _StepperPill(
              label: FlexibleWatchDate.monthShortName(month),
              semanticLabel: 'Watched month',
              onDecrement: month > 1 ? () => onMonthChanged(month - 1) : null,
              onIncrement: month < 12 ? () => onMonthChanged(month + 1) : null,
            ),
            _StepperPill(
              label: '$year',
              semanticLabel: 'Watched year',
              onDecrement: year > FlexibleWatchDate.minYear
                  ? () => onYearChanged(year - 1)
                  : null,
              onIncrement: year < today.year + 1
                  ? () => onYearChanged(year + 1)
                  : null,
            ),
          ],
        ),
      ],
    );
  }
}

class _YearMonthControls extends StatelessWidget {
  const _YearMonthControls({
    required this.currentYear,
    required this.year,
    required this.month,
    required this.previewText,
    required this.onYearChanged,
    required this.onMonthChanged,
  });

  final int currentYear;
  final int year;
  final int month;
  final String previewText;
  final ValueChanged<int> onYearChanged;
  final ValueChanged<int> onMonthChanged;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Flexible(
              child: Text(previewText, style: context.afterglowType.cardTitle),
            ),
            _StepperPill(
              label: '$year',
              semanticLabel: 'Watched year',
              onDecrement: year > FlexibleWatchDate.minYear
                  ? () => onYearChanged(year - 1)
                  : null,
              onIncrement: year < currentYear + 1
                  ? () => onYearChanged(year + 1)
                  : null,
            ),
          ],
        ),
        const SizedBox(height: AfterglowSpacing.sm),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: <Widget>[
            for (int m = 1; m <= 12; m++)
              AfterglowFilterChip(
                label: FlexibleWatchDate.monthShortName(m),
                selected: month == m,
                onSelected: (_) => onMonthChanged(m),
              ),
          ],
        ),
        const SizedBox(height: AfterglowSpacing.xs),
        Text(
          'Saved with month & year precision only.',
          style: context.afterglowType.subtitleOriginal.copyWith(
            fontSize: 12,
            color: colors.textTertiary,
          ),
        ),
      ],
    );
  }
}

class _YearOnlyControls extends StatelessWidget {
  const _YearOnlyControls({
    required this.currentYear,
    required this.year,
    required this.releaseYear,
    required this.onYearChanged,
  });

  final int currentYear;
  final int year;
  final int? releaseYear;
  final ValueChanged<int> onYearChanged;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final List<int> quickYears = <int>{
      currentYear,
      currentYear - 1,
      currentYear - 2,
      ?releaseYear,
    }.toList()..sort((int a, int b) => b.compareTo(a));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _StepperPill(
          label: 'Year $year',
          semanticLabel: 'Watched year',
          onDecrement: year > FlexibleWatchDate.minYear
              ? () => onYearChanged(year - 1)
              : null,
          onIncrement: year < currentYear + 1
              ? () => onYearChanged(year + 1)
              : null,
        ),
        const SizedBox(height: AfterglowSpacing.sm),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: <Widget>[
            for (final int candidate in quickYears)
              AfterglowFilterChip(
                label: candidate == releaseYear && candidate != currentYear
                    ? '$candidate (Release)'
                    : '$candidate',
                selected: year == candidate,
                onSelected: (_) => onYearChanged(candidate),
              ),
          ],
        ),
        const SizedBox(height: AfterglowSpacing.xs),
        Text(
          'Saved as $year without fabricating a month or day.',
          style: context.afterglowType.subtitleOriginal.copyWith(
            fontSize: 12,
            color: colors.textTertiary,
          ),
        ),
      ],
    );
  }
}

class _StepperPill extends StatelessWidget {
  const _StepperPill({
    required this.label,
    required this.semanticLabel,
    required this.onDecrement,
    required this.onIncrement,
  });

  final String label;
  final String semanticLabel;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AfterglowSpacing.radiusPill),
        border: Border.all(
          color: colors.borderHairline,
          width: AfterglowSpacing.hairlineWidth,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Semantics(
            button: true,
            enabled: onDecrement != null,
            label: 'Previous $semanticLabel',
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onDecrement == null
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      onDecrement!();
                    },
              child: SizedBox(
                width: AfterglowSpacing.minTouchTarget,
                height: AfterglowSpacing.minTouchTarget,
                child: Icon(
                  Icons.remove_rounded,
                  size: 18,
                  color: onDecrement != null
                      ? colors.textPrimary
                      : colors.textTertiary.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              label,
              style: context.afterglowType.metaTabular.copyWith(
                fontSize: 13,
                color: colors.textPrimary,
              ),
            ),
          ),
          Semantics(
            button: true,
            enabled: onIncrement != null,
            label: 'Next $semanticLabel',
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onIncrement == null
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      onIncrement!();
                    },
              child: SizedBox(
                width: AfterglowSpacing.minTouchTarget,
                height: AfterglowSpacing.minTouchTarget,
                child: Icon(
                  Icons.add_rounded,
                  size: 18,
                  color: onIncrement != null
                      ? colors.textPrimary
                      : colors.textTertiary.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
