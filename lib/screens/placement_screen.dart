import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/format.dart';
import '../data/curriculum.dart';
import '../data/models.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/keypad.dart';
import '../widgets/math_text.dart';
import '../widgets/practice_widgets.dart';
import 'lesson_screen.dart';

/// The level every placement question is asked at.
const kPlacementLevel = 2;

/// Misses in a row after which the rest of a module is skipped.
const kPlacementMissesToSkip = 2;

enum PlacementOutcome { known, slow, missed, notAsked }

/// A correct answer counts as known when it comes within one and a half
/// times the fluent pace for the level.
int placementLimitMs(Technique t) => (t.targetSeconds[kPlacementLevel - 1] * 1500).round();

enum _Stage { intro, asking, done }

enum _Phase { answering, correct, wrong }

/// One question per technique not yet passed. Answers that are right and
/// quick let the user skip the lesson; the rest stay as they were.
class PlacementScreen extends StatefulWidget {
  const PlacementScreen({super.key});

  @override
  State<PlacementScreen> createState() => PlacementScreenState();
}

class PlacementScreenState extends State<PlacementScreen> with SingleTickerProviderStateMixin {
  final _rng = Random();
  final _watch = Stopwatch();
  final _focus = FocusNode(debugLabel: 'placement');
  final Map<String, PlacementOutcome> _outcomes = {};
  final Map<String, int> _knownMs = {};
  late final List<Technique> _queue = [
    for (final t in allTechniques)
      if (AppScope.read(context).starsFor(t.id) == 0 && !AppScope.read(context).progressOf(t.id).placed) t,
  ];
  late final AnimationController _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  _Stage _stage = _Stage.intro;
  _Phase _phase = _Phase.answering;
  int _index = 0;
  int _missesInModule = 0;
  String _input = '';
  Problem? _problem;
  Timer? _advance;

  @visibleForTesting
  Problem? get currentProblem => _problem;

  Technique get _technique => _queue[_index];

  @override
  void dispose() {
    _advance?.cancel();
    _shake.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _start() {
    AppScope.read(context).tap();
    setState(() => _stage = _Stage.asking);
    _ask();
  }

  void _ask() {
    _problem = _technique.generate(_rng, kPlacementLevel);
    _input = '';
    _phase = _Phase.answering;
    _watch
      ..reset()
      ..start();
    _focus.requestFocus();
  }

  void _onKey(String key) {
    if (_phase != _Phase.answering) return;
    final p = _problem!;
    AppScope.read(context).tap();
    setState(() {
      if (key == kDeleteKey) {
        if (_input.isNotEmpty) _input = _input.substring(0, _input.length - 1);
      } else if (key == ',') {
        if (p.decimalInput && !_input.contains(',')) _input = _input.isEmpty ? '0,' : '$_input,';
      } else if (_input.replaceAll(',', '').length < 10) {
        _input = _input == '0' ? key : '$_input$key';
      }
    });
    final value = parseTyped(_input);
    if (value != null && !_input.endsWith(',') && sameValue(value, p.answer)) _resolve(correct: true);
  }

  void _submit() {
    if (_phase != _Phase.answering || _input.isEmpty) return;
    final value = parseTyped(_input);
    _resolve(correct: value != null && sameValue(value, _problem!.answer));
  }

  void _dontKnow() {
    if (_phase != _Phase.answering) return;
    AppScope.read(context).tap();
    _watch.stop();
    _record(PlacementOutcome.missed);
    _next();
  }

  void _resolve({required bool correct}) {
    _watch.stop();
    final state = AppScope.read(context);
    final ms = _watch.elapsedMilliseconds;
    if (correct) {
      state.success();
      final known = ms <= placementLimitMs(_technique);
      _record(known ? PlacementOutcome.known : PlacementOutcome.slow);
      if (known) _knownMs[_technique.id] = ms;
      setState(() => _phase = _Phase.correct);
      _advance = Timer(const Duration(milliseconds: 600), _next);
    } else {
      state.failure();
      _shake.forward(from: 0);
      _record(PlacementOutcome.missed);
      setState(() => _phase = _Phase.wrong);
      _advance = Timer(const Duration(milliseconds: 1600), _next);
    }
  }

  void _record(PlacementOutcome outcome) {
    _outcomes[_technique.id] = outcome;
    _missesInModule = outcome == PlacementOutcome.missed ? _missesInModule + 1 : 0;
  }

  void _next() {
    _advance?.cancel();
    if (!mounted) return;
    final module = _technique.moduleId;
    var next = _index + 1;
    if (_missesInModule >= kPlacementMissesToSkip) {
      // The rest of this module is probably new too: move on to the next one.
      while (next < _queue.length && _queue[next].moduleId == module) {
        _outcomes[_queue[next].id] = PlacementOutcome.notAsked;
        next++;
      }
    }
    if (next < _queue.length && _queue[next].moduleId != module) _missesInModule = 0;
    if (next >= _queue.length) {
      AppScope.read(context).recordPlacement(Map.of(_knownMs));
      setState(() => _stage = _Stage.done);
      return;
    }
    setState(() {
      _index = next;
      _ask();
    });
  }

  Future<void> _confirmExit() async {
    if (_stage != _Stage.asking) {
      Navigator.of(context).pop();
      return;
    }
    final l = context.l10n;
    final leave = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.leavePlacementTitle),
        content: Text(l.leavePlacementBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.keepGoing)),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(l.leave)),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      _confirmExit();
      return KeyEventResult.handled;
    }
    if (_stage != _Stage.asking) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.backspace) {
      _onKey(kDeleteKey);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter) {
      _submit();
      return KeyEventResult.handled;
    }
    final ch = event.character;
    if (ch != null && ch.length == 1) {
      if ('0123456789'.contains(ch)) {
        _onKey(ch);
        return KeyEventResult.handled;
      }
      if (ch == ',' || ch == '.') {
        _onKey(',');
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _stage != _Stage.asking,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        body: SafeArea(
          child: Focus(
            focusNode: _focus,
            autofocus: true,
            onKeyEvent: _onKeyEvent,
            child: Constrained(
              maxWidth: 520,
              child: switch (_stage) {
                _Stage.intro => _intro(context),
                _Stage.asking => _asking(context),
                _Stage.done => _PlacementResults(outcomes: _outcomes, queue: _queue),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _intro(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: RoundIconButton(icon: Icons.close_rounded, tooltip: l.close, onTap: _confirmExit),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            children: [
              Align(alignment: Alignment.centerLeft, child: IconDot(icon: Icons.flag_rounded, color: p.hue(4))),
              const SizedBox(height: 18),
              Text(l.placementTitle, style: Txt.display(context)),
              const SizedBox(height: 14),
              if (_queue.isEmpty)
                Text(l.placementNoneLeft, style: Txt.body(context, 16.5))
              else ...[
                Text(l.placementIntro, style: Txt.body(context, 16.5)),
                const SizedBox(height: 12),
                Text(l.placementIntroSkip, style: Txt.muted(context, 15)),
                const SizedBox(height: 20),
                Text(l.placementMaxQuestions(_queue.length), style: Txt.label(context, 13.5)),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: _queue.isEmpty
              ? AppButton(label: l.done, onPressed: () => Navigator.of(context).pop())
              : AppButton(label: l.start, icon: Icons.arrow_forward_rounded, onPressed: _start),
        ),
      ],
    );
  }

  Widget _asking(BuildContext context) {
    final l = context.l10n;
    final problem = _problem!;
    final m = moduleOf(_technique);
    final done = _index + (_phase == _Phase.answering ? 0 : 1);
    return LayoutBuilder(
      builder: (context, box) {
        final keyHeight = (box.maxHeight * 0.074).clamp(46.0, 62.0);
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 20, 0),
              child: Row(
                children: [
                  RoundIconButton(icon: Icons.close_rounded, tooltip: l.leave, onTap: _confirmExit),
                  const SizedBox(width: 16),
                  Expanded(child: ThinProgressBar(value: done / _queue.length)),
                  const SizedBox(width: 14),
                  ElapsedLabel(watch: _watch),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, area) => SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: area.maxHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 16),
                        Eyebrow(l.moduleLabel(m.number, m.title)),
                        if (problem.prompt != null) ...[
                          const SizedBox(height: 10),
                          Text(typo(problem.prompt!), textAlign: TextAlign.center, style: Txt.muted(context, 15)),
                        ],
                        const SizedBox(height: 14),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 240),
                          child: Shake(
                            key: ValueKey(_index),
                            animation: _shake,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: MathText(
                                problem.question,
                                textAlign: TextAlign.center,
                                style: Txt.number(context, 54, weight: FontWeight.w300, letterSpacing: -1.2),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        AnswerField(
                          input: _input,
                          suffix: problem.suffix,
                          correctText: problem.answerText,
                          state: switch (_phase) {
                            _Phase.answering => AnswerState.typing,
                            _Phase.correct => AnswerState.correct,
                            _Phase.wrong => AnswerState.wrong,
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      PillAction(
                        label: l.dontKnow,
                        icon: Icons.redo_rounded,
                        onTap: _phase == _Phase.answering ? _dontKnow : null,
                      ),
                      const Spacer(),
                      PillAction(
                        label: l.check,
                        icon: Icons.check_rounded,
                        accent: true,
                        onTap: _phase == _Phase.answering && _input.isNotEmpty ? _submit : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Keypad(
                    onKey: _onKey,
                    decimal: problem.decimalInput,
                    enabled: _phase == _Phase.answering,
                    keyHeight: keyHeight,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PlacementResults extends StatelessWidget {
  const _PlacementResults({required this.outcomes, required this.queue});

  final Map<String, PlacementOutcome> outcomes;
  final List<Technique> queue;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = context.palette;
    final l = context.l10n;
    final known = outcomes.values.where((o) => o == PlacementOutcome.known).length;
    final next = state.nextLesson;
    final message = next == null
        ? l.placementAllKnown
        : known == 0
        ? l.placementStartFromScratch(next.title)
        : l.placementStartAt(next.title);
    final tested = {for (final t in queue) t.moduleId};
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            children: [
              Text(l.placementResultTitle, style: Txt.display(context, 30)),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('$known', style: Txt.figure(context, 56, color: known > 0 ? p.success : p.text)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(l.placementKnownLabel(known), style: Txt.muted(context, 16))),
                ],
              ),
              const SizedBox(height: 12),
              Text(typo(message), style: Txt.body(context, 15.5)),
              for (final m in modules)
                if (tested.contains(m.id)) ...[
                  const SizedBox(height: 26),
                  Eyebrow(l.moduleLabel(m.number, m.title), color: p.hue(m.hue)),
                  const SizedBox(height: 4),
                  for (final t in m.techniques)
                    if (outcomes.containsKey(t.id)) _OutcomeRow(technique: t, outcome: outcomes[t.id]!),
                ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (next != null) ...[
                AppButton(
                  label: l.startLesson,
                  icon: Icons.arrow_forward_rounded,
                  onPressed: () =>
                      Navigator.of(context).pushReplacement(fadeRoute<void>(LessonScreen(technique: next))),
                ),
                const SizedBox(height: 10),
              ],
              AppButton(
                label: l.done,
                tone: next == null ? ButtonTone.accent : ButtonTone.neutral,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OutcomeRow extends StatelessWidget {
  const _OutcomeRow({required this.technique, required this.outcome});

  final Technique technique;
  final PlacementOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = context.l10n;
    final (icon, color, label) = switch (outcome) {
      PlacementOutcome.known => (Icons.check_circle_rounded, p.success, l.statusKnown),
      PlacementOutcome.slow => (Icons.schedule_rounded, p.gold, l.statusSlow),
      PlacementOutcome.missed => (Icons.radio_button_unchecked_rounded, p.textFaint, l.statusMissed),
      PlacementOutcome.notAsked => (Icons.remove_rounded, p.border, l.statusNotAsked),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          Expanded(child: Text(technique.title, style: Txt.title(context, 15))),
          const SizedBox(width: 8),
          Text(label, style: Txt.label(context, 12.5)),
        ],
      ),
    );
  }
}
