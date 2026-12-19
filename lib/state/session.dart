import 'dart:math';

import '../data/models.dart';
import '../data/sprint.dart';

enum SessionMode { lesson, review, custom, sprint }

/// Share of clean answers (correct and without hints) needed to pass a level.
const double kPassAccuracy = 0.8;

const int kLessonLength = 10;
const int kReviewLength = 12;

class Attempt {
  const Attempt({
    required this.problem,
    required this.given,
    required this.correct,
    required this.hinted,
    required this.ms,
    this.skipped = false,
  });

  final Problem problem;
  final String given;
  final bool correct;
  final bool hinted;
  final bool skipped;
  final int ms;

  bool get clean => correct && !hinted;
}

class SessionResult {
  SessionResult({
    required this.mode,
    required this.attempts,
    required this.elapsedMs,
    this.techniqueId,
    this.level,
    this.sprint,
  });

  final SessionMode mode;
  final List<Attempt> attempts;
  final int elapsedMs;
  final String? techniqueId;
  final int? level;
  final SprintConfig? sprint;

  int get total => attempts.length;
  int get correct => attempts.where((a) => a.correct).length;
  int get clean => attempts.where((a) => a.clean).length;
  int get hinted => attempts.where((a) => a.correct && a.hinted).length;
  int get wrong => attempts.where((a) => !a.correct && !a.skipped).length;
  int get skipped => attempts.where((a) => a.skipped).length;

  double get accuracy => total == 0 ? 0 : clean / total;

  /// Average time of the correct answers, in milliseconds.
  int get avgMs {
    final ok = attempts.where((a) => a.correct).toList();
    if (ok.isEmpty) return 0;
    return ok.fold<int>(0, (s, a) => s + a.ms) ~/ ok.length;
  }

  int get bestStreak {
    var best = 0, run = 0;
    for (final a in attempts) {
      run = a.correct ? run + 1 : 0;
      best = max(best, run);
    }
    return best;
  }

  bool get passed => accuracy >= kPassAccuracy - 1e-9;
}

/// What changed in the stored progress after recording a session.
class RecordOutcome {
  const RecordOutcome({
    this.previousStars = 0,
    this.stars = 0,
    this.previousBest,
    this.firstPass = false,
  });

  final int previousStars;
  final int stars;

  /// Previous sprint record for the same configuration.
  final int? previousBest;
  final bool firstPass;
}
