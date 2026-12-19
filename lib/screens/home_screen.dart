import 'package:flutter/material.dart';

import '../core/format.dart';
import '../data/curriculum.dart';
import '../data/models.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../state/session_spec.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/math_text.dart';
import 'learn_screen.dart';
import 'placement_screen.dart';
import 'practice_screen.dart';
import 'sprint_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenTab});

  /// Switches the bottom navigation to another tab.
  final ValueChanged<int> onOpenTab;

  String _greeting(AppLocalizations l, DateTime now) {
    final h = now.hour;
    if (h >= 6 && h < 14) return l.greetingMorning;
    if (h >= 14 && h < 21) return l.greetingAfternoon;
    return l.greetingEvening;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = context.palette;
    final l = context.l10n;
    final now = state.now;
    final next = state.nextLesson;
    final due = state.dueTechniques;
    final sprint = state.lastSprint;
    final record = state.sprintRecord(sprint);
    return SafeArea(
      bottom: false,
      child: Constrained(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
          children: [
            Eyebrow(capitalize(longDate(now))),
            const SizedBox(height: 4),
            Text(_greeting(l, now), style: Txt.display(context)),
            const SizedBox(height: 24),
            const _TodayStrip(),
            if (next != null) ...[
              const SizedBox(height: 30),
              _NextLessonPanel(technique: next),
            ],
            const SizedBox(height: 34),
            SectionTitle(l.homeForToday),
            const SizedBox(height: 2),
            // Offered while the user is new; afterwards it lives under Lessons.
            if (!state.placementDone && state.totalStars < 3) ...[
              ListRow(
                leading: IconDot(icon: Icons.flag_rounded, color: p.hue(4)),
                title: l.placementTitle,
                subtitle: l.placementRowSubtitle,
                trailing: Icon(Icons.chevron_right_rounded, color: p.textFaint),
                onTap: () => Navigator.of(context).push(fadeRoute<void>(const PlacementScreen())),
              ),
              const Hairline(indent: 54),
            ],
            if (due.isNotEmpty) ...[
              ListRow(
                leading: IconDot(icon: Icons.autorenew_rounded, color: p.success),
                title: l.homeReviewDue,
                subtitle: due.length == 1 ? l.homeReviewDueOne(due.first.title) : l.dueTodayCount(due.length),
                trailing: Icon(Icons.chevron_right_rounded, color: p.textFaint),
                onTap: () => startSession(context, SessionSpec.review()),
              ),
              const Hairline(indent: 54),
            ],
            ListRow(
              leading: IconDot(icon: Icons.bolt_rounded, color: p.gold),
              title: l.sprintRowTitle(sprint.seconds ~/ 60),
              subtitle: record == null ? sprint.shortSummary : '${l.bestScore(record)} · ${sprint.shortSummary}',
              trailing: Icon(Icons.play_arrow_rounded, color: p.textMuted),
              onTap: () => Navigator.of(context).push(fadeRoute<void>(SprintScreen(config: sprint))),
            ),
            const SizedBox(height: 34),
            _TrickOfTheDay(day: now),
          ],
        ),
      ),
    );
  }
}

/// Today's goal and streak, set on the page without boxes.
class _TodayStrip extends StatelessWidget {
  const _TodayStrip();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = context.palette;
    final l = context.l10n;
    final count = state.todayCorrect;
    final goal = state.dailyGoal;
    final streak = state.currentStreak;
    final done = count >= goal;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                ProgressRing(
                  value: count / goal,
                  size: 52,
                  stroke: 5,
                  color: done ? p.success : p.accent,
                  child: done
                      ? Icon(Icons.check_rounded, color: p.success, size: 24)
                      : Text(
                          fmtPct((count * 100 / goal).floor()),
                          style: Txt.number(context, 11.5, weight: FontWeight.w600, letterSpacing: 0),
                        ),
                ),
                const SizedBox(width: 14),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(children: [
                        TextSpan(text: '$count', style: Txt.figure(context, 24)),
                        TextSpan(text: ' / $goal', style: Txt.number(context, 15, color: p.textFaint)),
                      ]),
                    ),
                    const SizedBox(height: 2),
                    Text(done ? l.goalReached : l.todayCorrect, style: Txt.label(context, 12.5)),
                  ],
                ),
              ],
            ),
          ),
          const Hairline(vertical: true),
          const SizedBox(width: 20),
          Expanded(
            flex: 2,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.local_fire_department_rounded,
                      size: 22,
                      color: streak > 0 ? p.hue(2) : p.textFaint,
                    ),
                    const SizedBox(width: 4),
                    Text('$streak', style: Txt.figure(context, 24)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(l.streakDays(streak), style: Txt.label(context, 12.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The one panel on the page: the next thing to learn.
class _NextLessonPanel extends StatelessWidget {
  const _NextLessonPanel({required this.technique});

  final Technique technique;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = context.palette;
    final l = context.l10n;
    final m = moduleOf(technique);
    final stars = state.starsFor(technique.id);
    final started = stars > 0 || state.progressOf(technique.id).practiced;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
      decoration: BoxDecoration(
        color: p.hueBg(m.hue),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Eyebrow(l.nextLesson, color: p.hue(m.hue)),
              ),
              StarRow(count: stars, size: 14),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              TechniqueBadge(technique, size: 52, background: p.surface),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DisplayText(technique.title, size: 22),
                    const SizedBox(height: 4),
                    Text(l.moduleLabel(m.number, m.title), style: Txt.label(context, 12.5)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(typo(technique.tagline), style: Txt.body(context, 14.5)),
          const SizedBox(height: 18),
          AppButton(
            label: started ? l.continueLesson : l.startLesson,
            icon: Icons.arrow_forward_rounded,
            onPressed: () => openLesson(context, technique),
          ),
        ],
      ),
    );
  }
}

class _TrickOfTheDay extends StatelessWidget {
  const _TrickOfTheDay({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final index = daysBetween(DateTime(2024), day);
    final t = allTechniques[index % allTechniques.length];
    final m = moduleOf(t);
    final ex = t.examples[index % t.examples.length];
    return Pressable(
      onTap: () => openLesson(context, t),
      scale: 0.985,
      semanticLabel: context.l10n.trickOfTheDayLabel(t.title),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(context.l10n.trickOfTheDay),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                children: MathText.spans(
                  solvedSource(ex),
                  accent: TextStyle(color: p.hue(m.hue)),
                  muted: TextStyle(color: p.textFaint),
                  strong: TextStyle(color: p.hue(m.hue), fontWeight: FontWeight.w500),
                ),
              ),
              style: Txt.number(context, 34, weight: FontWeight.w300, letterSpacing: -0.8),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.title, style: Txt.title(context, 15.5)),
                    const SizedBox(height: 2),
                    Text(typo(t.tagline), style: Txt.muted(context, 14)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: p.textFaint),
            ],
          ),
        ],
      ),
    );
  }
}
