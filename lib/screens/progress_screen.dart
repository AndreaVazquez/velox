import 'package:flutter/material.dart';

import '../core/format.dart';
import '../data/curriculum.dart';
import '../data/models.dart';
import '../data/sprint.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../state/session.dart';
import '../theme/app_theme.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import 'learn_screen.dart';
import 'settings_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l = context.l10n;
    return SafeArea(
      bottom: false,
      child: Constrained(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
          children: [
            Row(
              children: [
                Expanded(child: Text(l.navProgress, style: Txt.display(context))),
                RoundIconButton(
                  icon: Icons.settings_outlined,
                  tooltip: l.settings,
                  onTap: () => Navigator.of(context).push(
                    fadeRoute<void>(const SettingsScreen()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            const _Figures(),
            const SizedBox(height: 40),
            SectionTitle(
              l.activity,
              trailing: Text(l.lastWeeks(16), style: Txt.label(context, 13)),
            ),
            const SizedBox(height: 16),
            ActivityHeatmap(
              counts: state.dailyCorrect,
              today: state.now,
              goal: state.dailyGoal,
            ),
            const SizedBox(height: 40),
            const _SprintSection(),
            const SizedBox(height: 40),
            SectionTitle(
              l.techniques,
              trailing: Text(l.starsAndNextReview, style: Txt.label(context, 13)),
            ),
            const SizedBox(height: 6),
            for (var i = 0; i < allTechniques.length; i++) ...[
              if (i > 0) Hairline(indent: 52, key: ValueKey('h$i')),
              _TechniqueProgressRow(technique: allTechniques[i]),
            ],
          ],
        ),
      ),
    );
  }
}

/// Four headline figures in a 2 × 2 grid divided by hairlines.
class _Figures extends StatelessWidget {
  const _Figures();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = context.palette;
    final l = context.l10n;
    final answered = state.totalAnswered;
    final accuracy = answered == 0 ? null : (state.totalCorrect * 100 / answered).round();
    Widget pair(Widget a, Widget b) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: a),
              const Hairline(vertical: true),
              const SizedBox(width: 20),
              Expanded(child: b),
            ],
          ),
        );
    return Column(
      children: [
        pair(
          Figure(
            label: l.streak,
            value: '${state.currentStreak}',
            note: l.bestStreakDays(state.bestStreak),
            icon: Icons.local_fire_department_rounded,
            iconColor: state.currentStreak > 0 ? p.hue(2) : null,
          ),
          Figure(
            label: l.correctTotal,
            value: fmtInt(state.totalCorrect),
            note: l.outOfExercises(fmtInt(answered)),
            icon: Icons.check_circle_outline_rounded,
          ),
        ),
        const SizedBox(height: 18),
        const Hairline(),
        const SizedBox(height: 18),
        pair(
          Figure(
            label: l.accuracy,
            value: accuracy == null ? '—' : fmtPct(accuracy),
            note: l.withOrWithoutHints,
            icon: Icons.track_changes_rounded,
          ),
          Figure(
            label: l.averageTime,
            value: state.averageMs == 0 ? '—' : fmtSeconds(state.averageMs),
            note: l.perCorrectAnswer,
            icon: Icons.schedule_rounded,
          ),
        ),
      ],
    );
  }
}

class _SprintSection extends StatelessWidget {
  const _SprintSection();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l = context.l10n;
    final sprints = state.history.where((h) => h.mode == SessionMode.sprint && h.sprintKey != null);
    // Prefer the current configuration; otherwise the one played most.
    var key = state.lastSprint.key;
    if (!sprints.any((h) => h.sprintKey == key) && sprints.isNotEmpty) {
      final counts = <String, int>{};
      for (final h in sprints) {
        counts[h.sprintKey!] = (counts[h.sprintKey!] ?? 0) + 1;
      }
      key = counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
    }
    final entries = state.sprintHistory(key);
    final recent = entries.length > 20 ? entries.sublist(entries.length - 20) : entries;
    final config = SprintConfig.fromKey(key);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(l.sprintTitle, subtitle: config == null ? null : l.sprintChartSubtitle(config.summary)),
        const SizedBox(height: 16),
        if (recent.length < 2)
          Text(
            recent.isEmpty ? l.sprintChartEmpty : l.sprintChartOneMore,
            style: Txt.muted(context, 14),
          )
        else
          SprintTrendChart(points: [for (final h in recent) TrendPoint(h.at, h.correct)]),
      ],
    );
  }
}

class _TechniqueProgressRow extends StatelessWidget {
  const _TechniqueProgressRow({required this.technique});

  final Technique technique;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = context.palette;
    final l = context.l10n;
    final progress = state.progressOf(technique.id);
    final days = state.daysUntilReview(technique.id);
    final String detail;
    if (!progress.practiced) {
      detail = l.notPracticed;
    } else {
      final when = switch (days) {
        null => '',
        0 => ' · ${l.reviewToday}',
        1 => ' · ${l.reviewTomorrow}',
        _ => ' · ${l.reviewInDays(days)}',
      };
      detail = '${fmtPct((progress.accuracy * 100).round())} · ${fmtSeconds(progress.avgMs)}$when';
    }
    return ListRow(
      padding: const EdgeInsets.symmetric(vertical: 11),
      leading: TechniqueBadge(technique, size: 38),
      title: technique.title,
      subtitle: detail,
      subtitleColor: days == 0 ? p.success : null,
      trailing: StarRow(count: progress.stars, size: 13),
      onTap: () => openLesson(context, technique),
    );
  }
}
