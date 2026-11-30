/// Domain validation and storage failure types keeping technical database
/// messages strictly isolated from user-facing UI copy.
class DomainValidationException implements Exception {
  const DomainValidationException(this.userMessage, {this.field});

  final String userMessage;
  final String? field;

  @override
  String toString() => 'DomainValidationException($userMessage)';
}

/// Clean failure wrapper returned or thrown by persistence repositories when
/// local storage encounters an unexpected error.
class StorageFailure implements Exception {
  const StorageFailure({required this.userMessage, this.debugCause});

  /// Calm, non-technical message safe to show to ordinary users.
  final String userMessage;

  /// Internal diagnostic object (never displayed directly in the UI).
  final Object? debugCause;

  @override
  String toString() => 'StorageFailure($userMessage)';
}
