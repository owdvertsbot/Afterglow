import 'domain_failure.dart';

/// Approved historical viewing-date precision levels.
///
/// Afterglow never fabricates `'YYYY-01-01'` timestamps when a viewer only
/// remembers the month, year, or that they saw a title sometime in the past.
enum WatchDatePrecision {
  exactDay('exact_day', 'Exact Day'),
  yearMonth('year_month', 'Month & Year'),
  yearOnly('year_only', 'Year Only'),
  unknownPast('unknown_past', 'Watched in Past');

  const WatchDatePrecision(this.storageKey, this.displayLabel);

  final String storageKey;
  final String displayLabel;

  static WatchDatePrecision fromStorageKey(String raw) {
    for (final WatchDatePrecision value in values) {
      if (value.storageKey == raw) {
        return value;
      }
    }
    throw DomainValidationException(
      'Unsupported date precision: $raw',
      field: 'datePrecision',
    );
  }
}

/// Validated, non-fabricated historical watch date.
final class FlexibleWatchDate {
  const FlexibleWatchDate._({
    required this.precision,
    required this.year,
    required this.month,
    required this.day,
  });

  factory FlexibleWatchDate.exactDay({
    required int year,
    required int month,
    required int day,
  }) {
    return FlexibleWatchDate.validated(
      precision: WatchDatePrecision.exactDay,
      year: year,
      month: month,
      day: day,
    );
  }

  factory FlexibleWatchDate.fromDateTime(DateTime date) {
    return FlexibleWatchDate.exactDay(
      year: date.year,
      month: date.month,
      day: date.day,
    );
  }

  factory FlexibleWatchDate.yearMonth({required int year, required int month}) {
    return FlexibleWatchDate.validated(
      precision: WatchDatePrecision.yearMonth,
      year: year,
      month: month,
    );
  }

  factory FlexibleWatchDate.yearOnly({required int year}) {
    return FlexibleWatchDate.validated(
      precision: WatchDatePrecision.yearOnly,
      year: year,
    );
  }

  const FlexibleWatchDate.unknownPast()
    : precision = WatchDatePrecision.unknownPast,
      year = null,
      month = null,
      day = null;

  factory FlexibleWatchDate.validated({
    required WatchDatePrecision precision,
    int? year,
    int? month,
    int? day,
  }) {
    switch (precision) {
      case WatchDatePrecision.exactDay:
        if (year == null || month == null || day == null) {
          throw const DomainValidationException(
            'Please choose a complete day, month, and year.',
            field: 'watchDate',
          );
        }
        _validateYear(year);
        _validateMonth(month);
        final int maxDay = daysInMonth(year, month);
        if (day < 1 || day > maxDay) {
          throw DomainValidationException(
            '${monthFullName(month)} $year has $maxDay days.',
            field: 'watchDate',
          );
        }
        return FlexibleWatchDate._(
          precision: precision,
          year: year,
          month: month,
          day: day,
        );

      case WatchDatePrecision.yearMonth:
        if (year == null || month == null || day != null) {
          throw const DomainValidationException(
            'Month & Year dates must specify a month and year without a day.',
            field: 'watchDate',
          );
        }
        _validateYear(year);
        _validateMonth(month);
        return FlexibleWatchDate._(
          precision: precision,
          year: year,
          month: month,
          day: null,
        );

      case WatchDatePrecision.yearOnly:
        if (year == null || month != null || day != null) {
          throw const DomainValidationException(
            'Year-only dates must specify a year without a month or day.',
            field: 'watchDate',
          );
        }
        _validateYear(year);
        return FlexibleWatchDate._(
          precision: precision,
          year: year,
          month: null,
          day: null,
        );

      case WatchDatePrecision.unknownPast:
        if (year != null || month != null || day != null) {
          throw const DomainValidationException(
            'Past viewings without a date cannot include calendar components.',
            field: 'watchDate',
          );
        }
        return const FlexibleWatchDate.unknownPast();
    }
  }

  /// Earliest surviving motion picture (*Roundhay Garden Scene*, 1888).
  static const int minYear = 1888;
  static const int maxYear = 2100;

  static const List<String> _shortMonths = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _fullMonths = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  final WatchDatePrecision precision;
  final int? year;
  final int? month;
  final int? day;

  static bool isLeapYear(int year) {
    return (year % 4 == 0) && ((year % 100 != 0) || (year % 400 == 0));
  }

  static int daysInMonth(int year, int month) {
    return switch (month) {
      1 || 3 || 5 || 7 || 8 || 10 || 12 => 31,
      4 || 6 || 9 || 11 => 30,
      2 => isLeapYear(year) ? 29 : 28,
      _ => throw const DomainValidationException(
        'Choose a valid month between January and December.',
        field: 'month',
      ),
    };
  }

  static String monthShortName(int month) => _shortMonths[month - 1];
  static String monthFullName(int month) => _fullMonths[month - 1];

  static void _validateYear(int year) {
    if (year < minYear || year > maxYear) {
      throw const DomainValidationException(
        'Choose a year between 1888 and 2100.',
        field: 'year',
      );
    }
  }

  static void _validateMonth(int month) {
    if (month < 1 || month > 12) {
      throw const DomainValidationException(
        'Choose a valid month between January and December.',
        field: 'month',
      );
    }
  }

  /// Honest human-readable date string without fabricated components.
  String formatHuman() {
    return switch (precision) {
      WatchDatePrecision.exactDay => '$day ${monthShortName(month!)} $year',
      WatchDatePrecision.yearMonth => '${monthFullName(month!)} $year',
      WatchDatePrecision.yearOnly => '$year',
      WatchDatePrecision.unknownPast => 'Watched in the past',
    };
  }

  /// Compact badge/row label (`'29 Nov 2026'`, `'Nov 2024'`, `'2019'`, `'Past'`).
  String formatCompact() {
    return switch (precision) {
      WatchDatePrecision.exactDay => '$day ${monthShortName(month!)} $year',
      WatchDatePrecision.yearMonth => '${monthShortName(month!)} $year',
      WatchDatePrecision.yearOnly => '$year',
      WatchDatePrecision.unknownPast => 'Watched in past',
    };
  }

  /// Returns `true` if this viewing date lies strictly in the future relative to
  /// the calendar day of [referenceDate] (`M-5`).
  bool isAfterDate(DateTime referenceDate) {
    final int refYear = referenceDate.year;
    final int refMonth = referenceDate.month;
    final int refDay = referenceDate.day;
    return switch (precision) {
      WatchDatePrecision.unknownPast => false,
      WatchDatePrecision.yearOnly => year! > refYear,
      WatchDatePrecision.yearMonth =>
        year! > refYear || (year! == refYear && month! > refMonth),
      WatchDatePrecision.exactDay =>
        year! > refYear ||
            (year! == refYear && month! > refMonth) ||
            (year! == refYear && month! == refMonth && day! > refDay),
    };
  }

  /// Throws a user-friendly [DomainValidationException] when this date lies in
  /// the future relative to [referenceDate] (`M-5`).
  void ensureNotInFuture(DateTime referenceDate) {
    if (!isAfterDate(referenceDate)) {
      return;
    }
    throw switch (precision) {
      WatchDatePrecision.yearOnly => const DomainValidationException(
        'Viewing year cannot be in the future.',
        field: 'watchDate',
      ),
      WatchDatePrecision.yearMonth => const DomainValidationException(
        'Viewing month cannot be in the future.',
        field: 'watchDate',
      ),
      _ => const DomainValidationException(
        'Viewing date cannot be in the future.',
        field: 'watchDate',
      ),
    };
  }

  /// Ascending chronological comparison (oldest `< 0`, newest `> 0`) without
  /// fabricating stored dates:
  /// - `unknownPast` precedes dated entries in ascending historical order.
  /// - Within the same year, `yearOnly` precedes `yearMonth`, which precedes
  ///   `exactDay` within the same month.
  int compareChronologicallyTo(FlexibleWatchDate other) {
    final bool selfUnknown = precision == WatchDatePrecision.unknownPast;
    final bool otherUnknown = other.precision == WatchDatePrecision.unknownPast;
    if (selfUnknown && otherUnknown) {
      return 0;
    }
    if (selfUnknown) {
      return -1;
    }
    if (otherUnknown) {
      return 1;
    }

    final int yearCmp = year!.compareTo(other.year!);
    if (yearCmp != 0) {
      return yearCmp;
    }

    final int selfMonth = month ?? 0;
    final int otherMonth = other.month ?? 0;
    final int monthCmp = selfMonth.compareTo(otherMonth);
    if (monthCmp != 0) {
      return monthCmp;
    }

    final int selfDay = day ?? 0;
    final int otherDay = other.day ?? 0;
    return selfDay.compareTo(otherDay);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FlexibleWatchDate &&
          other.precision == precision &&
          other.year == year &&
          other.month == month &&
          other.day == day);

  @override
  int get hashCode => Object.hash(precision, year, month, day);

  @override
  String toString() => 'FlexibleWatchDate(${formatHuman()})';
}
