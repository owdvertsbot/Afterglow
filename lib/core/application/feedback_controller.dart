import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tone of a transient confirmation, undo, or calm error banner.
enum FeedbackBannerTone { confirmation, undoable, error }

/// Immutable state for the floating *Ultraviolet Cinema* feedback & `5s Undo` bar.
final class FeedbackBannerMessage {
  const FeedbackBannerMessage({
    required this.id,
    required this.message,
    required this.tone,
    this.undoLabel = 'Undo',
    this.onUndo,
  });

  final int id;
  final String message;
  final FeedbackBannerTone tone;
  final String undoLabel;
  final Future<void> Function()? onUndo;
}

/// Manages transient action confirmations and `5s Undo` recovery banners
/// without overlapping the Floating Stadium Dock.
class FeedbackBannerNotifier extends Notifier<FeedbackBannerMessage?> {
  Timer? _dismissTimer;
  int _nextId = 1;
  bool _undoInProgress = false;

  static const Duration undoWindow = Duration(seconds: 5);
  static const Duration confirmationWindow = Duration(milliseconds: 2800);

  @override
  FeedbackBannerMessage? build() {
    ref.onDispose(() {
      _dismissTimer?.cancel();
    });
    return null;
  }

  void showConfirmation(String message) {
    _schedule(
      FeedbackBannerMessage(
        id: _nextId++,
        message: message,
        tone: FeedbackBannerTone.confirmation,
      ),
      duration: confirmationWindow,
    );
  }

  void showUndoable({
    required String message,
    required Future<void> Function() onUndo,
    String undoLabel = 'Undo',
  }) {
    _schedule(
      FeedbackBannerMessage(
        id: _nextId++,
        message: message,
        tone: FeedbackBannerTone.undoable,
        undoLabel: undoLabel,
        onUndo: onUndo,
      ),
      duration: undoWindow,
    );
  }

  void showError(String userMessage) {
    _schedule(
      FeedbackBannerMessage(
        id: _nextId++,
        message: userMessage,
        tone: FeedbackBannerTone.error,
      ),
      duration: undoWindow,
    );
  }

  Future<void> triggerUndo() async {
    final FeedbackBannerMessage? current = state;
    if (current == null || current.onUndo == null || _undoInProgress) {
      return;
    }
    _undoInProgress = true;
    _dismissTimer?.cancel();
    state = null;
    try {
      await current.onUndo!();
    } finally {
      _undoInProgress = false;
    }
  }

  void dismiss() {
    _dismissTimer?.cancel();
    state = null;
  }

  void _schedule(FeedbackBannerMessage next, {required Duration duration}) {
    _dismissTimer?.cancel();
    state = next;
    final int scheduledId = next.id;
    _dismissTimer = Timer(duration, () {
      if (state?.id == scheduledId) {
        state = null;
      }
    });
  }
}

final NotifierProvider<FeedbackBannerNotifier, FeedbackBannerMessage?>
feedbackBannerProvider =
    NotifierProvider<FeedbackBannerNotifier, FeedbackBannerMessage?>(
      FeedbackBannerNotifier.new,
    );
