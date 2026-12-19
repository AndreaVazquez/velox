import 'dart:math';

import 'package:flutter/material.dart';

import '../data/curriculum.dart';
import '../data/models.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../state/session_spec.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'practice_screen.dart';

/// Lets the user mix any techniques into one interleaved session.
class CustomSessionScreen extends StatefulWidget {
  const CustomSessionScreen({super.key});

  @override
  State<CustomSessionScreen> createState() => _CustomSessionScreenState();
}

class _CustomSessionScreenState extends State<CustomSessionScreen> {
  final Set<String> _selected = {};
  int _level = 0; // 0 = the level each technique is at.
  int _count = 10;
  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) return;
    _seeded = true;
    _selected.addAll(AppScope.read(context).practicedTechniques.map((t) => t.id));
  }

  void _toggle(Technique t) {
    AppScope.read(context).tap();
    setState(() {
      if (!_selected.remove(t.id)) _selected.add(t.id);
    });
  }

  void _start() {
    final state = AppScope.read(context);
    final items = [
      for (final t in allTechniques)
        if (_selected.contains(t.id))
          (t, _level == 0 ? max(1, state.progressOf(t.id).suggestedLevel) : _level),
    ];
    startSession(context, SessionSpec.custom(items, _count), replace: true);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = context.l10n;
    final state = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: Constrained(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Row(
                  children: [
                    RoundIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: l.back,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => setState(() {
                        if (_selected.length == allTechniques.length) {
                          _selected.clear();
                        } else {
                          _selected.addAll(allTechniques.map((t) => t.id));
                        }
                      }),
                      style: TextButton.styleFrom(foregroundColor: p.textMuted),
                      child: Text(
                        _selected.length == allTechniques.length ? l.none : l.all,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                  children: [
                    Text(l.freePractice, style: Txt.display(context)),
                    const SizedBox(height: 6),
                    Text(l.freePracticeInfo, style: Txt.label(context, 14)),
                    for (final m in modules) ...[
                      const SizedBox(height: 24),
                      Eyebrow('${m.number} · ${m.title}', color: p.hue(m.hue)),
                      const SizedBox(height: 10),
                      for (final t in m.techniques)
                        _TechniqueRow(
                          technique: t,
                          stars: state.starsFor(t.id),
                          selected: _selected.contains(t.id),
                          onTap: () => _toggle(t),
                        ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                decoration: BoxDecoration(
                  color: p.bg,
                  border: Border(top: BorderSide(color: p.border)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Segmented<int>(
                      values: const [0, 1, 2, 3],
                      selected: _level,
                      labelOf: (v) => v == 0 ? l.myLevel : l.levelN(v),
                      onChanged: (v) => setState(() => _level = v),
                    ),
                    const SizedBox(height: 10),
                    Segmented<int>(
                      values: const [10, 20, 30],
                      selected: _count,
                      labelOf: l.exercises,
                      onChanged: (c) => setState(() => _count = c),
                    ),
                    const SizedBox(height: 12),
                    AppButton(
                      label: _selected.isEmpty ? l.chooseAtLeastOne : l.startWithTechniques(_selected.length),
                      onPressed: _selected.isEmpty ? null : _start,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TechniqueRow extends StatelessWidget {
  const _TechniqueRow({
    required this.technique,
    required this.stars,
    required this.selected,
    required this.onTap,
  });

  final Technique technique;
  final int stars;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      semanticLabel: technique.title,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            TechniqueBadge(technique, size: 38),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(technique.title, style: Txt.title(context, 14.5)),
                  const SizedBox(height: 2),
                  StarRow(count: stars, size: 12),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: selected ? p.accent : p.accent.withValues(alpha: 0),
                shape: BoxShape.circle,
                border: Border.all(color: selected ? p.accent : p.border, width: 1.6),
              ),
              child: selected ? Icon(Icons.check_rounded, size: 16, color: p.onAccent) : null,
            ),
          ],
        ),
      ),
    );
  }
}
