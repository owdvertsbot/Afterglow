import 'domain_failure.dart';

/// Exact personal half-star rating (`0.5★` to `5.0★`) backed by integer steps
/// `1..10` (`1 = 0.5★`, `2 = 1.0★`, ..., `10 = 5.0★`) so floating-point drift
/// can never corrupt stored ratings.
final class HalfStarRating implements Comparable<HalfStarRating> {
  const HalfStarRating._(this.steps);

  factory HalfStarRating.fromSteps(int steps) {
    if (steps < minSteps || steps > maxSteps) {
      throw const DomainValidationException(
        'Ratings must be between 0.5 and 5.0 stars.',
        field: 'rating',
      );
    }
    return HalfStarRating._(steps);
  }

  factory HalfStarRating.fromStars(double stars) {
    final double doubled = stars * 2.0;
    final int roundedSteps = doubled.round();
    if ((doubled - roundedSteps).abs() > 1e-6 ||
        roundedSteps < minSteps ||
        roundedSteps > maxSteps) {
      throw const DomainValidationException(
        'Ratings must use half-star increments between 0.5 and 5.0.',
        field: 'rating',
      );
    }
    return HalfStarRating._(roundedSteps);
  }

  static HalfStarRating? tryFromSteps(int? steps) {
    if (steps == null || steps < minSteps || steps > maxSteps) {
      return null;
    }
    return HalfStarRating._(steps);
  }

  static const int minSteps = 1;
  static const int maxSteps = 10;

  /// Integer step `1..10`.
  final int steps;

  /// Star value `0.5..5.0`.
  double get stars => steps / 2.0;

  /// Whether this rating lands on a half star (`0.5, 1.5, 2.5, 3.5, 4.5`).
  bool get hasHalfStar => steps.isOdd;

  /// Number of fully filled stars (`0..5`).
  int get fullStarCount => steps ~/ 2;

  /// Fixed-width tabular display (`'0.5'` .. `'5.0'`).
  String get displayLabel => stars.toStringAsFixed(1);

  /// Screen-reader friendly description (`'4.5 of 5 stars'`, `'5 of 5 stars'`).
  String get accessibleLabel {
    final String numeric = hasHalfStar ? displayLabel : '$fullStarCount';
    return '$numeric of 5 stars';
  }

  HalfStarRating increment() {
    if (steps >= maxSteps) {
      return this;
    }
    return HalfStarRating._(steps + 1);
  }

  HalfStarRating? decrementOrClear() {
    if (steps <= minSteps) {
      return null;
    }
    return HalfStarRating._(steps - 1);
  }

  HalfStarRating decrementClamped() {
    if (steps <= minSteps) {
      return this;
    }
    return HalfStarRating._(steps - 1);
  }

  @override
  int compareTo(HalfStarRating other) => steps.compareTo(other.steps);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HalfStarRating && other.steps == steps);

  @override
  int get hashCode => steps.hashCode;

  @override
  String toString() => 'HalfStarRating($displayLabel★, steps: $steps)';
}
