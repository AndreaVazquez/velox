import 'dart:math';

import '../data/models.dart';
import '../l10n/lang.dart';
import 'app_state.dart';
import 'session.dart';
import 'session_builder.dart';

/// Describes how to build a practice session, so it can be repeated.
class SessionSpec {
  const SessionSpec._(
    this.mode, {
    this.technique,
    this.level,
    this.items = const [],
    this.count = kLessonLength,
  });

  factory SessionSpec.lesson(Technique t, int level) =>
      SessionSpec._(SessionMode.lesson, technique: t, level: level);

  factory SessionSpec.review() => const SessionSpec._(SessionMode.review, count: kReviewLength);

  factory SessionSpec.custom(List<(Technique, int)> items, int count) =>
      SessionSpec._(SessionMode.custom, items: items, count: count);

  final SessionMode mode;
  final Technique? technique;
  final int? level;
  final List<(Technique, int)> items;
  final int count;

  String get label => switch (mode) {
        SessionMode.lesson => technique!.title,
        SessionMode.review => tr('Repaso', 'Review'),
        SessionMode.custom => tr('Entrenamiento', 'Practice'),
        SessionMode.sprint => tr('Contrarreloj', 'Timed drill'),
      };

  List<Problem> build(Random r, AppState state) => switch (mode) {
        SessionMode.lesson => buildLessonSession(r, technique!, level!),
        SessionMode.review => state.buildReview(r, count: count),
        SessionMode.custom => buildMixedSession(r, items, count),
        SessionMode.sprint => const [],
      };
}
