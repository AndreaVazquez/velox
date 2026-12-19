import 'package:flutter/material.dart';

import '../core/format.dart';
import '../l10n/l10n.dart';
import '../state/session.dart';
import '../state/session_spec.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/math_text.dart';
import '../widgets/step_list.dart';
import 'lesson_screen.dart';
import 'practice_screen.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({
    super.key,
    required this.spec,
    required this.result,
    required this.outcome,
  });

  final SessionSpec spec;
  final SessionResult result;
  final RecordOutcome outcome;

  bool get _lesson => spec.mode == SessionMode.lesson;

  String _title(AppLocalizations l) {
    if (!_lesson) {
      return spec.mode == SessionMode.review ? l.reviewComplete : l.practiceComplete;
    }
    if (result.passed) return outcome.firstPass ? l.levelPassed : l.wellDone;
    return result.accuracy >= 0.5 ? l.almostThere : l.timeToReview;
  }

  String _subtitle(AppLocalizations l) {
    if (_lesson) return l.resultsLessonSubtitle(spec.technique!.title, spec.level!);
    final techniques = result.attempts.map((a) => a.problem.techniqueId).toSet().length;
    return l.resultsMixSubtitle(l.exercises(result.total), techniques);
  }

  String _message(AppLocalizations l) {
    if (!_lesson) {
      return result.accuracy >= kPassAccuracy ? l.reviewMessageGood : l.reviewMessageWeak;
    }
    final level = spec.level!;
    final target = spec.technique!.targetSeconds[level - 1];
    final fluent = result.avgMs > 0 && result.avgMs <= target * 1000;
    if (!result.passed) return l.notPassedMessage;
    final seconds = '${fmtNum(target)}${kNbsp}s';
    final pace = fluent ? l.paceGood(seconds) : l.paceNext(seconds);
    if (outcome.firstPass && level < 3) return l.starEarned(pace);
    return pace;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = context.l10n;
    final mistakes = result.attempts.where((a) => !a.correct).toList();
    return Scaffold(
      body: SafeArea(
        child: Constrained(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
            children: [
              Center(
                child: _lesson
                    ? _Stars(previous: outcome.previousStars, now: outcome.stars)
                    : ProgressRing(
                        value: result.accuracy,
                        size: 112,
                        stroke: 8,
                        color: p.success,
                        child: Text(
                          fmtPct((result.accuracy * 100).round()),
                          style: Txt.number(context, 26, weight: FontWeight.w600),
                        ),
                      ),
              ),
              const SizedBox(height: 22),
              Text(_title(l), textAlign: TextAlign.center, style: Txt.display(context, 30)),
              const SizedBox(height: 8),
              Text(_subtitle(l), textAlign: TextAlign.center, style: Txt.muted(context, 15)),
              const SizedBox(height: 28),
              _StatsRow(result: result),
              const SizedBox(height: 18),
              Text(typo(_message(l)), textAlign: TextAlign.center, style: Txt.muted(context, 14.5)),
              if (mistakes.isNotEmpty) ...[
                const SizedBox(height: 32),
                SectionTitle(l.toReview),
                const SizedBox(height: 4),
                for (var i = 0; i < mistakes.length; i++) ...[
                  if (i > 0) const Hairline(),
                  _MistakeTile(attempt: mistakes[i]),
                ],
              ],
              const SizedBox(height: 28),
              ..._actions(context),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _actions(BuildContext context) {
    final l = context.l10n;
    void finish() => Navigator.of(context).popUntil((r) => r.isFirst);
    void again() => startSession(context, spec, replace: true);
    const gap = SizedBox(height: 10);
    if (!_lesson) {
      return [
        AppButton(label: l.done, onPressed: finish),
        gap,
        AppButton(label: l.anotherRound, tone: ButtonTone.neutral, onPressed: again),
      ];
    }
    final t = spec.technique!;
    final level = spec.level!;
    if (result.passed && level < 3) {
      return [
        AppButton(
          label: l.nextLevel,
          icon: Icons.arrow_forward_rounded,
          onPressed: () => startSession(context, SessionSpec.lesson(t, level + 1), replace: true),
        ),
        gap,
        AppButton(label: l.repeatLevel(level), tone: ButtonTone.neutral, onPressed: again),
        gap,
        AppButton(label: l.done, tone: ButtonTone.quiet, onPressed: finish),
      ];
    }
    if (result.passed) {
      return [
        AppButton(label: l.done, onPressed: finish),
        gap,
        AppButton(label: l.repeatLevel(level), tone: ButtonTone.neutral, onPressed: again),
      ];
    }
    return [
      AppButton(label: l.tryAgain, onPressed: again),
      gap,
      AppButton(
        label: l.reviewLesson,
        tone: ButtonTone.neutral,
        onPressed: () => Navigator.of(context).pushReplacement(
          fadeRoute<void>(LessonScreen(technique: t)),
        ),
      ),
      gap,
      AppButton(label: l.done, tone: ButtonTone.quiet, onPressed: finish),
    ];
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.previous, required this.now});

  final int previous;
  final int now;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: context.l10n.starsOf(now, 3),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              Padding(
                padding: EdgeInsets.only(bottom: i == 1 ? 14 : 0),
                child: i >= previous && i < now
                    ? TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: Duration(milliseconds: 700 + 160 * (i - previous)),
                        curve: Curves.elasticOut,
                        builder: (context, v, child) => Transform.scale(scale: v, child: child),
                        child: Icon(Icons.star_rounded, size: 58, color: p.gold),
                      )
                    : Icon(Icons.star_rounded, size: 58, color: i < now ? p.gold : p.border),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.result});

  final SessionResult result;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = context.l10n;
    Widget cell(String value, String label) => Expanded(
          child: Column(
            children: [
              Text(typo(value), style: Txt.figure(context, 26)),
              const SizedBox(height: 4),
              Text(label, textAlign: TextAlign.center, style: Txt.label(context, 12.5)),
            ],
          ),
        );
    Widget divider() => Container(width: 1, height: 40, color: p.border);
    return Column(
      children: [
        Row(
          children: [
            cell('${result.clean}/${result.total}', l.statNoHints),
            divider(),
            cell(result.avgMs == 0 ? '—' : fmtSeconds(result.avgMs), l.statAverageTime),
            divider(),
            cell('${result.bestStreak}', l.statBestStreak),
          ],
        ),
        if (result.hinted > 0) ...[
          const SizedBox(height: 14),
          Text(
            l.hintedExtra(result.hinted),
            style: Txt.label(context, 12.5),
          ),
        ],
      ],
    );
  }
}

class _MistakeTile extends StatefulWidget {
  const _MistakeTile({required this.attempt});

  final Attempt attempt;

  @override
  State<_MistakeTile> createState() => _MistakeTileState();
}

class _MistakeTileState extends State<_MistakeTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final a = widget.attempt;
    return Pressable(
      scale: 0.985,
      onTap: () => setState(() => _open = !_open),
      semanticLabel: context.l10n.seeSolutionOf(MathText.plain(a.problem.question)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MathText(
                      a.problem.question,
                      style: Txt.number(context, 19, weight: FontWeight.w500),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      a.given.isEmpty ? context.l10n.noAnswer : context.l10n.youAnswered(fmtTyped(a.given)),
                      style: Txt.label(context, 12.5).copyWith(color: p.error),
                    ),
                  ],
                ),
              ),
              Text(
                typo(a.problem.answerText),
                style: Txt.number(context, 17, weight: FontWeight.w600, color: p.success),
              ),
              const SizedBox(width: 4),
              AnimatedRotation(
                turns: _open ? 0.5 : 0,
                duration: const Duration(milliseconds: 200),
                child: Icon(Icons.expand_more_rounded, color: p.textFaint),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _open
                ? Padding(
                    padding: const EdgeInsets.only(top: 16, right: 6),
                    child: StepList(steps: a.problem.steps, mathSize: 16, animate: false),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
      ),
    );
  }
}
