import 'package:flutter/material.dart';

import '../data/sprint.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../state/session_spec.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'custom_session_screen.dart';
import 'practice_screen.dart';
import 'sprint_screen.dart';

class PracticeHubScreen extends StatelessWidget {
  const PracticeHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Constrained(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
          children: [
            Text(context.l10n.navPractice, style: Txt.display(context)),
            const SizedBox(height: 14),
            const _ReviewRow(),
            const Hairline(indent: 54),
            const _FreePracticeRow(),
            const SizedBox(height: 36),
            const SprintSection(),
          ],
        ),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = context.palette;
    final l = context.l10n;
    final due = state.dueTechniques;
    final practiced = state.hasPracticed;
    final subtitle = due.isNotEmpty
        ? l.dueTodayCount(due.length)
        : practiced
            ? l.reviewUpToDate
            : l.reviewLocked;
    return ListRow(
      leading: IconDot(icon: Icons.autorenew_rounded, color: p.success),
      title: l.review,
      subtitle: subtitle,
      subtitleColor: due.isNotEmpty ? p.success : null,
      trailing: practiced ? Icon(Icons.chevron_right_rounded, color: p.textFaint) : null,
      onTap: practiced ? () => startSession(context, SessionSpec.review()) : null,
    );
  }
}

class _FreePracticeRow extends StatelessWidget {
  const _FreePracticeRow();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ListRow(
      leading: IconDot(icon: Icons.tune_rounded, color: p.hue(3)),
      title: context.l10n.freePractice,
      subtitle: context.l10n.freePracticeSubtitle,
      trailing: Icon(Icons.chevron_right_rounded, color: p.textFaint),
      onTap: () => Navigator.of(context).push(fadeRoute<void>(const CustomSessionScreen())),
    );
  }
}

/// Timed drill: each setting under its own label.
class SprintSection extends StatelessWidget {
  const SprintSection({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = context.palette;
    final l = context.l10n;
    final config = state.lastSprint;
    final record = state.sprintRecord(config);

    void update({Set<SprintOp>? ops, SprintLevel? level, int? seconds}) {
      state.tap();
      state.setLastSprint(SprintConfig(
        ops: ops ?? config.ops,
        level: level ?? config.level,
        seconds: seconds ?? config.seconds,
      ));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          l.sprintTitle,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.emoji_events_outlined, size: 16, color: record == null ? p.textFaint : p.gold),
              const SizedBox(width: 4),
              Text(record == null ? l.noBestScore : l.bestScore(record), style: Txt.label(context, 13)),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(l.sprintInfo, style: Txt.muted(context, 14.5)),
        const SizedBox(height: 22),
        _Setting(
          label: l.operations,
          child: _OpsToggle(
            selected: config.ops,
            onToggle: (op) {
              final ops = {...config.ops};
              if (!ops.remove(op)) ops.add(op);
              if (ops.isNotEmpty) update(ops: ops);
            },
          ),
        ),
        _Setting(
          label: l.level,
          note: config.level.description,
          child: Segmented<SprintLevel>(
            values: SprintLevel.values,
            selected: config.level,
            labelOf: (v) => v.label,
            onChanged: (v) => update(level: v),
          ),
        ),
        _Setting(
          label: l.time,
          child: Segmented<int>(
            values: const [60, 120],
            selected: config.seconds,
            labelOf: (s) => l.minutes(s ~/ 60),
            onChanged: (s) => update(seconds: s),
          ),
        ),
        const SizedBox(height: 6),
        AppButton(
          label: l.start,
          icon: Icons.bolt_rounded,
          onPressed: () => Navigator.of(context).push(fadeRoute<void>(SprintScreen(config: config))),
        ),
      ],
    );
  }
}

/// A label above its control, with an optional note below.
class _Setting extends StatelessWidget {
  const _Setting({required this.label, required this.child, this.note});

  final String label;
  final Widget child;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow(label),
          const SizedBox(height: 8),
          child,
          if (note != null) ...[
            const SizedBox(height: 8),
            Text(note!, style: Txt.label(context, 12.5).copyWith(color: p.textFaint)),
          ],
        ],
      ),
    );
  }
}

/// Multi-select version of the segmented control: one cell per operation.
class _OpsToggle extends StatelessWidget {
  const _OpsToggle({required this.selected, required this.onToggle});

  final Set<SprintOp> selected;
  final ValueChanged<SprintOp> onToggle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: p.surfaceAlt, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          for (final op in SprintOp.values)
            Expanded(
              child: Semantics(
                toggled: selected.contains(op),
                label: op.label,
                child: Pressable(
                  scale: 0.94,
                  onTap: () => onToggle(op),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected.contains(op) ? p.surface : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: selected.contains(op)
                          ? [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 6,
                                offset: const Offset(0, 1),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      op.symbol,
                      style: Txt.number(
                        context,
                        20,
                        weight: FontWeight.w600,
                        color: selected.contains(op) ? p.accent : p.textFaint,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
