import 'package:flutter/material.dart';

import '../data/curriculum.dart';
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
    final techniques = config.kind == SprintKind.techniques;

    void update(SprintConfig next) {
      state.tap();
      state.setLastSprint(next);
    }

    final noPractice = state.practicedTechniques.isEmpty;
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
          label: l.sprintType,
          child: Segmented<SprintKind>(
            values: SprintKind.values,
            selected: config.kind,
            labelOf: (k) => k == SprintKind.basic ? l.kindBasic : l.techniques,
            onChanged: (k) => update(config.copyWith(kind: k)),
          ),
        ),
        if (!techniques) ...[
          _Setting(
            label: l.operations,
            child: _OpsToggle(
              selected: config.ops,
              onToggle: (op) {
                final ops = {...config.ops};
                if (!ops.remove(op)) ops.add(op);
                if (ops.isNotEmpty) update(config.copyWith(ops: ops));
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
              onChanged: (v) => update(config.copyWith(level: v)),
            ),
          ),
        ] else
          _Setting(
            label: l.whichTechniques,
            note: config.source == kPracticedSource && noPractice ? l.sourcePracticedEmpty : l.sourceNote,
            child: _SourcePicker(
              source: config.source,
              onChanged: (source) => update(config.copyWith(source: source)),
            ),
          ),
        _Setting(
          label: l.time,
          child: Segmented<int>(
            values: const [60, 120, 180],
            selected: config.seconds,
            labelOf: (s) => l.minutes(s ~/ 60),
            onChanged: (s) => update(config.copyWith(seconds: s)),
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
          if (note != null)
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topLeft,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                // The old note fades out in the first half and the new one in
                // the second, so the two texts never overlap.
                switchInCurve: const Interval(0.5, 1, curve: Curves.easeOut),
                switchOutCurve: const Interval(0.5, 1, curve: Curves.easeIn),
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.topLeft,
                  children: [...previous, ?current],
                ),
                child: Padding(
                  key: ValueKey(note),
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(note!, style: Txt.label(context, 12.5).copyWith(color: p.textFaint)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Multi-select toggle: one key per operation. Selected keys are tinted and
/// outlined in the accent colour, so the choice reads at a glance in both themes.
class _OpsToggle extends StatelessWidget {
  const _OpsToggle({required this.selected, required this.onToggle});

  final Set<SprintOp> selected;
  final ValueChanged<SprintOp> onToggle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        for (final (i, op) in SprintOp.values.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              toggled: selected.contains(op),
              label: op.label,
              child: Pressable(
                scale: 0.94,
                onTap: () => onToggle(op),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    // Fade the tint's own alpha: lerping to Colors.transparent (black)
                    // would pass through grey.
                    color: selected.contains(op) ? p.accentSoft : p.accentSoft.withValues(alpha: 0),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected.contains(op) ? p.accent.withValues(alpha: 0.6) : p.border,
                      width: selected.contains(op) ? 1.5 : 1.2,
                    ),
                  ),
                  child: Text(
                    op.symbol,
                    style: Txt.number(
                      context,
                      20,
                      weight: selected.contains(op) ? FontWeight.w600 : FontWeight.w400,
                      color: selected.contains(op) ? p.accent : p.textFaint,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The techniques of a timed drill: the current choice on one row, and the
/// options in a bottom sheet.
class _SourcePicker extends StatelessWidget {
  const _SourcePicker({required this.source, required this.onChanged});

  final String source;
  final ValueChanged<String> onChanged;

  String _label(BuildContext context, String id) {
    final l = context.l10n;
    final m = maybeModule(id);
    return m == null ? l.sourcePracticed : l.moduleLabel(m.number, m.title);
  }

  Future<void> _open(BuildContext context) async {
    final p = context.palette;
    final l = context.l10n;
    final chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: p.bg,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          children: [
            Text(l.whichTechniques, style: Txt.section(c)),
            const SizedBox(height: 6),
            for (final id in [kPracticedSource, for (final m in modules) m.id])
              ListRow(
                leading: _Mark(id: id),
                title: _label(c, id),
                trailing: id == source ? Icon(Icons.check_rounded, color: p.accent) : null,
                onTap: () => Navigator.pop(c, id),
              ),
          ],
        ),
      ),
    );
    if (chosen != null) onChanged(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      scale: 0.98,
      onTap: () => _open(context),
      semanticLabel: _label(context, source),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
        decoration: BoxDecoration(color: p.surfaceAlt, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            _Mark(id: source),
            const SizedBox(width: 12),
            Expanded(child: Text(_label(context, source), style: Txt.title(context, 15))),
            Icon(Icons.unfold_more_rounded, color: p.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}

/// The module number in its colour, or a check mark for practised techniques.
class _Mark extends StatelessWidget {
  const _Mark({required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final m = maybeModule(id);
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: m == null ? p.surface : p.hueBg(m.hue),
        borderRadius: BorderRadius.circular(9),
      ),
      child: m == null
          ? Icon(Icons.done_all_rounded, size: 17, color: p.success)
          : Text(
              '${m.number}',
              style: Txt.number(context, 14, weight: FontWeight.w600, color: p.hue(m.hue), letterSpacing: 0),
            ),
    );
  }
}
