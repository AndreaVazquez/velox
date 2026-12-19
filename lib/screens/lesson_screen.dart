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
import '../widgets/step_list.dart';
import 'practice_screen.dart';

enum _Kind { intro, rule, example, why, practice }

class _Page {
  const _Page(this.kind, [this.example]);

  final _Kind kind;
  final int? example;
}

/// A lesson told in short pages: the idea, the rule, two worked examples
/// walked through one step at a time, why it works and the choice of level.
class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.technique});

  final Technique technique;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late final List<_Page> _pages = [
    const _Page(_Kind.intro),
    const _Page(_Kind.rule),
    for (var i = 0; i < widget.technique.examples.length; i++) _Page(_Kind.example, i),
    const _Page(_Kind.why),
    const _Page(_Kind.practice),
  ];
  final _controller = PageController();
  final Map<int, int> _revealed = {};
  int _page = 0;
  int? _level;

  Technique get t => widget.technique;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page) => _controller.animateToPage(
        page,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );

  int _selectedLevel(AppState state) => _level ?? state.progressOf(t.id).suggestedLevel;

  int _shown(int example) => _revealed[example] ?? 0;

  void _advance() {
    final state = AppScope.read(context);
    state.tap();
    final page = _pages[_page];
    if (page.kind == _Kind.example) {
      final ex = page.example!;
      if (_shown(ex) < t.examples[ex].steps.length) {
        setState(() => _revealed[ex] = _shown(ex) + 1);
        return;
      }
    }
    if (_page < _pages.length - 1) {
      _goTo(_page + 1);
    } else {
      startSession(context, SessionSpec.lesson(t, _selectedLevel(state)));
    }
  }

  bool get _canGoBack {
    final page = _pages[_page];
    return _page > 0 || (page.kind == _Kind.example && _shown(page.example!) > 0);
  }

  void _back() {
    AppScope.read(context).tap();
    final page = _pages[_page];
    if (page.kind == _Kind.example && _shown(page.example!) > 0) {
      setState(() => _revealed[page.example!] = _shown(page.example!) - 1);
    } else if (_page > 0) {
      _goTo(_page - 1);
    }
  }

  String _buttonLabel(AppState state) {
    final l = context.l10n;
    final page = _pages[_page];
    switch (page.kind) {
      case _Kind.example:
        final ex = page.example!;
        final steps = t.examples[ex].steps.length;
        if (_shown(ex) == 0) return l.lessonShowFirstStep;
        if (_shown(ex) < steps) return l.lessonNextStep;
        return ex < t.examples.length - 1 ? l.lessonNextExample : l.continueAction;
      case _Kind.practice:
        return l.startLevel(_selectedLevel(state));
      default:
        return l.continueAction;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = context.palette;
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
                      icon: Icons.close_rounded,
                      tooltip: context.l10n.close,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 16),
                    Expanded(child: _Segments(count: _pages.length, current: _page)),
                    const SizedBox(width: 10),
                    if (_page < _pages.length - 1)
                      TextButton(
                        onPressed: () => _goTo(_pages.length - 1),
                        style: TextButton.styleFrom(foregroundColor: p.textMuted),
                        child: Text(context.l10n.practiceAction),
                      )
                    else
                      const SizedBox(width: 8),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  // The buttons drive the lesson, so no step can be skipped by a swipe.
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (context, i) => _buildPage(context, state, _pages[i]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Row(
                  children: [
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      child: _canGoBack
                          ? Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: _BackButton(onTap: _back),
                            )
                          : const SizedBox.shrink(),
                    ),
                    Expanded(child: AppButton(label: _buttonLabel(state), onPressed: _advance)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPage(BuildContext context, AppState state, _Page page) {
    final child = switch (page.kind) {
      _Kind.intro => _IntroPage(technique: t),
      _Kind.rule => _RulePage(technique: t),
      _Kind.example => _ExamplePage(
          index: page.example!,
          total: t.examples.length,
          problem: t.examples[page.example!],
          revealed: _shown(page.example!),
          onJump: (n) {
            state.tap();
            setState(() => _revealed[page.example!] = n);
          },
        ),
      _Kind.why => _WhyPage(technique: t),
      _Kind.practice => _PracticePage(
          technique: t,
          selected: _selectedLevel(state),
          onSelect: (l) {
            state.tap();
            setState(() => _level = l);
          },
        ),
    };
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: child,
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Tooltip(
      message: context.l10n.back,
      child: Pressable(
        onTap: onTap,
        scale: 0.94,
        semanticLabel: context.l10n.back,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(color: p.surfaceAlt, borderRadius: BorderRadius.circular(18)),
          child: Icon(Icons.arrow_back_rounded, color: p.text),
        ),
      ),
    );
  }
}

class _Segments extends StatelessWidget {
  const _Segments({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: context.l10n.pageOf(current + 1, count),
      child: Row(
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: 5),
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                height: 5,
                decoration: BoxDecoration(
                  color: i <= current ? p.accent : p.surfaceAlt,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Problem and answer as one line, coloured like its module.
Widget _equation(BuildContext context, Problem problem, {required bool solved, required Color answer, double size = 44}) {
  final p = context.palette;
  return FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text.rich(
      TextSpan(
        children: MathText.spans(
          solved ? solvedSource(problem) : pendingSource(problem),
          accent: TextStyle(color: solved ? answer : p.accent, fontWeight: FontWeight.w500),
          muted: TextStyle(color: p.textFaint),
          strong: TextStyle(color: answer, fontWeight: FontWeight.w500),
        ),
      ),
      style: Txt.number(context, size, weight: FontWeight.w300, letterSpacing: -1.1),
    ),
  );
}

class _IntroPage extends StatelessWidget {
  const _IntroPage({required this.technique});

  final Technique technique;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final m = moduleOf(technique);
    final ex = technique.examples.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            TechniqueBadge(technique, size: 40),
            const SizedBox(width: 12),
            Expanded(child: Eyebrow(context.l10n.moduleLabel(m.number, m.title))),
          ],
        ),
        const SizedBox(height: 20),
        DisplayText(technique.title, size: 30),
        const SizedBox(height: 8),
        Text(typo(technique.tagline), style: Txt.muted(context, 16)),
        const SizedBox(height: 26),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 22),
          decoration: BoxDecoration(color: p.hueBg(m.hue), borderRadius: BorderRadius.circular(24)),
          child: Center(child: _equation(context, ex, solved: true, answer: p.hue(m.hue), size: 40)),
        ),
        const SizedBox(height: 26),
        Text(typo(technique.intro), style: Txt.body(context, 16.5)),
        const SizedBox(height: 28),
        Text(context.l10n.sources, style: Txt.title(context, 15)),
        const SizedBox(height: 10),
        for (final s in technique.sources)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(Icons.bookmark_outline_rounded, size: 16, color: p.textFaint),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(s, style: Txt.label(context, 13))),
              ],
            ),
          ),
      ],
    );
  }
}

class _RulePage extends StatelessWidget {
  const _RulePage({required this.technique});

  final Technique technique;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.theRule, style: Txt.display(context, 28)),
        const SizedBox(height: 22),
        for (var i = 0; i < technique.rule.length; i++)
          Appear(
            delay: Duration(milliseconds: 90 * i),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                border: Border(
                  top: i == 0 ? BorderSide(color: p.border) : BorderSide.none,
                  bottom: BorderSide(color: p.border),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 34,
                    child: Text(
                      '${i + 1}',
                      style: Txt.number(context, 30, weight: FontWeight.w300, color: p.accent)
                          .copyWith(height: 1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(typo(technique.rule[i]), style: Txt.body(context, 16.5)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 22),
        Text(context.l10n.rulePageNext, style: Txt.muted(context, 14.5)),
      ],
    );
  }
}

/// A worked example on a "board": one step at a time, large, with its
/// explanation; the full recap appears at the end.
class _ExamplePage extends StatelessWidget {
  const _ExamplePage({
    required this.index,
    required this.total,
    required this.problem,
    required this.revealed,
    required this.onJump,
  });

  final int index;
  final int total;
  final Problem problem;
  final int revealed;
  final ValueChanged<int> onJump;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final steps = problem.steps;
    final finished = revealed >= steps.length;
    final current = revealed == 0 ? null : steps[revealed - 1];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow(context.l10n.exampleOf(index + 1, total)),
        const SizedBox(height: 14),
        if (problem.prompt != null) ...[
          Text(typo(problem.prompt!), style: Txt.muted(context, 15)),
          const SizedBox(height: 6),
        ],
        _equation(context, problem, solved: finished, answer: p.success),
        const SizedBox(height: 22),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 184),
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
          decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(24)),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(
                position: Tween(begin: const Offset(0.04, 0), end: Offset.zero).animate(a),
                child: child,
              ),
            ),
            layoutBuilder: (currentChild, previous) => Stack(
              alignment: Alignment.topLeft,
              children: [...previous, ?currentChild],
            ),
            child: KeyedSubtree(
              key: ValueKey(revealed),
              child: current == null
                  ? const _BoardIntro()
                  : _BoardStep(step: current, number: revealed, total: steps.length),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _StepPips(count: steps.length, current: revealed, onTap: onJump),
        if (finished) ...[
          const SizedBox(height: 30),
          Eyebrow(context.l10n.allSteps),
          const SizedBox(height: 14),
          Appear(child: StepList(steps: steps, mathSize: 16, animate: false)),
        ],
      ],
    );
  }
}

class _BoardIntro extends StatelessWidget {
  const _BoardIntro();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.boardTry, style: Txt.title(context, 17)),
          const SizedBox(height: 6),
          Text(context.l10n.boardThen, style: Txt.muted(context, 14.5)),
        ],
      ),
    );
  }
}

class _BoardStep extends StatelessWidget {
  const _BoardStep({required this.step, required this.number, required this.total});

  final SolutionStep step;
  final int number;
  final int total;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.stepOf(number, total), style: Txt.eyebrow(context, color: p.accent)),
          const SizedBox(height: 10),
          Text(typo(step.text), style: Txt.body(context, 17).copyWith(height: 1.45)),
          if (step.math != null) ...[
            const SizedBox(height: 16),
            MathText(step.math!, style: Txt.number(context, 28, letterSpacing: -0.6)),
          ],
        ],
      ),
    );
  }
}

class _StepPips extends StatelessWidget {
  const _StepPips({required this.count, required this.current, required this.onTap});

  final int count;
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: current == 0 ? context.l10n.noStepsShown : context.l10n.stepOf(current, count),
      child: Row(
        children: [
          for (var i = 0; i < count; i++)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTap(i + 1),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOut,
                  width: i == current - 1 ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i < current ? p.accent : p.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WhyPage extends StatelessWidget {
  const _WhyPage({required this.technique});

  final Technique technique;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.whyItWorks, style: Txt.display(context, 28)),
        const SizedBox(height: 16),
        Text(typo(technique.why), style: Txt.body(context, 16.5)),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          decoration: BoxDecoration(color: p.surfaceAlt, borderRadius: BorderRadius.circular(18)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final line in technique.whyMath)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: MathText(line, style: Txt.number(context, 19, letterSpacing: -0.3)),
                  ),
                ),
            ],
          ),
        ),
        if (technique.tip != null) ...[
          const SizedBox(height: 26),
          Container(
            padding: const EdgeInsets.only(left: 16, top: 2, bottom: 2),
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: p.accent, width: 3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.tip, style: Txt.title(context, 15).copyWith(color: p.accent)),
                const SizedBox(height: 4),
                Text(typo(technique.tip!), style: Txt.body(context, 15)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PracticePage extends StatelessWidget {
  const _PracticePage({
    required this.technique,
    required this.selected,
    required this.onSelect,
  });

  final Technique technique;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final progress = state.progressOf(technique.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.chooseLevel, style: Txt.display(context, 28)),
        const SizedBox(height: 10),
        Text(context.l10n.chooseLevelInfo, style: Txt.muted(context, 15)),
        const SizedBox(height: 18),
        for (var level = 1; level <= 3; level++) ...[
          if (level > 1) const Hairline(indent: 52),
          _LevelRow(
            technique: technique,
            level: level,
            best: progress.best[level],
            selected: selected == level,
            suggested: progress.suggestedLevel == level,
            onTap: () => onSelect(level),
          ),
        ],
      ],
    );
  }
}

class _LevelRow extends StatelessWidget {
  const _LevelRow({
    required this.technique,
    required this.level,
    required this.best,
    required this.selected,
    required this.suggested,
    required this.onTap,
  });

  final Technique technique;
  final int level;
  final LevelBest? best;
  final bool selected;
  final bool suggested;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = context.l10n;
    final passed = best?.passed ?? false;
    final target = technique.targetSeconds[level - 1];
    final detail = best == null
        ? l.levelPace('${fmtNum(target)}${kNbsp}s')
        : l.levelBest(fmtPct((best!.accuracy * 100).round()), fmtSeconds(best!.avgMs));
    final upNext = suggested && !passed;
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      semanticLabel: [
        l.levelLabel(level, technique.levels[level - 1]),
        if (upNext) l.levelUpNext,
      ].join('. '),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 6),
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: passed ? p.gold.withValues(alpha: 0.16) : p.surfaceAlt,
                shape: BoxShape.circle,
              ),
              child: passed
                  ? Icon(Icons.star_rounded, color: p.gold, size: 22)
                  : Text('$level', style: Txt.number(context, 16, weight: FontWeight.w600)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 22,
                    child: Row(
                      children: [
                        Text(l.levelN(level), style: Txt.label(context, 13).copyWith(fontWeight: FontWeight.w600)),
                        if (upNext) ...[
                          const SizedBox(width: 8),
                          _UpNextTag(label: l.levelUpNext),
                        ],
                      ],
                    ),
                  ),
                  Text(typo(technique.levels[level - 1]), style: Txt.title(context, 16)),
                  const SizedBox(height: 4),
                  Text(typo(detail), style: Txt.label(context, 12.5)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(top: 18),
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: selected ? p.accent : p.border, width: selected ? 2 : 1.6),
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: selected ? 12 : 0,
                height: selected ? 12 : 0,
                decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Marks the level the lesson suggests next.
class _UpNextTag extends StatelessWidget {
  const _UpNextTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 2, 8, 2),
      decoration: BoxDecoration(color: p.accentSoft, borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.arrow_forward_rounded, size: 12, color: p.accent),
          const SizedBox(width: 3),
          Text(
            label,
            style: Txt.label(context, 11.5).copyWith(color: p.accent, fontWeight: FontWeight.w600, height: 1.3),
          ),
        ],
      ),
    );
  }
}
