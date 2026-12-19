import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/format.dart';
import '../data/models.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../state/session.dart';
import '../state/session_spec.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/keypad.dart';
import '../widgets/math_text.dart';
import '../widgets/practice_widgets.dart';
import '../widgets/step_list.dart';
import 'results_screen.dart';

/// Builds the problems for [spec] and opens the practice screen.
void startSession(BuildContext context, SessionSpec spec, {bool replace = false}) {
  final problems = spec.build(Random(), AppScope.read(context));
  if (problems.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.noTechniquesYet)),
    );
    return;
  }
  final route = fadeRoute<void>(PracticeScreen(spec: spec, problems: problems));
  final nav = Navigator.of(context);
  replace ? nav.pushReplacement(route) : nav.push(route);
}

enum _Phase { answering, correct, wrong }

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key, required this.spec, required this.problems});

  final SessionSpec spec;
  final List<Problem> problems;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> with SingleTickerProviderStateMixin {
  int _index = 0;
  String _input = '';
  _Phase _phase = _Phase.answering;
  int _hints = 0;
  final _attempts = <Attempt>[];
  final _problemWatch = Stopwatch()..start();
  final _sessionWatch = Stopwatch()..start();
  final _focus = FocusNode(debugLabel: 'practice');
  final _scroll = ScrollController();
  Timer? _advance;
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  Problem get _problem => widget.problems[_index];
  AppState get _state => AppScope.read(context);

  @override
  void dispose() {
    _advance?.cancel();
    _shake.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onKey(String key) {
    if (_phase != _Phase.answering) return;
    _state.tap();
    setState(() {
      if (key == kDeleteKey) {
        if (_input.isNotEmpty) _input = _input.substring(0, _input.length - 1);
      } else if (key == ',') {
        if (_problem.decimalInput && !_input.contains(',')) {
          _input = _input.isEmpty ? '0,' : '$_input,';
        }
      } else if (_input.replaceAll(',', '').length < 10) {
        _input = _input == '0' ? key : '$_input$key';
      }
    });
    final value = parseTyped(_input);
    if (value != null && !_input.endsWith(',') && sameValue(value, _problem.answer)) {
      _resolve(correct: true);
    }
  }

  void _submit() {
    if (_phase != _Phase.answering || _input.isEmpty) return;
    final value = parseTyped(_input);
    _resolve(correct: value != null && sameValue(value, _problem.answer));
  }

  void _resolve({required bool correct}) {
    _problemWatch.stop();
    _attempts.add(Attempt(
      problem: _problem,
      given: _input,
      correct: correct,
      hinted: _hints > 0,
      ms: _problemWatch.elapsedMilliseconds,
    ));
    setState(() => _phase = correct ? _Phase.correct : _Phase.wrong);
    if (correct) {
      _state.success();
      _advance = Timer(const Duration(milliseconds: 650), _next);
    } else {
      _state.failure();
      _shake.forward(from: 0);
    }
  }

  void _showHint() {
    if (_phase != _Phase.answering || _hints >= _problem.steps.length) return;
    _state.tap();
    setState(() => _hints++);
    // Once the new step is laid out, bring it into view.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _next() {
    _advance?.cancel();
    if (!mounted) return;
    if (_index + 1 >= widget.problems.length) {
      _finish();
      return;
    }
    setState(() {
      _index++;
      _input = '';
      _hints = 0;
      _phase = _Phase.answering;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _problemWatch
      ..reset()
      ..start();
    _focus.requestFocus();
  }

  void _finish() {
    _sessionWatch.stop();
    final spec = widget.spec;
    final result = SessionResult(
      mode: spec.mode,
      attempts: List.of(_attempts),
      elapsedMs: _sessionWatch.elapsedMilliseconds,
      techniqueId: spec.technique?.id,
      level: spec.level,
    );
    final outcome = _state.recordSession(result);
    Navigator.of(context).pushReplacement(
      fadeRoute<void>(ResultsScreen(spec: spec, result: result, outcome: outcome)),
    );
  }

  Future<void> _confirmExit() async {
    if (_attempts.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    final l = context.l10n;
    final leave = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.leaveSessionTitle),
        content: Text(l.leaveSessionBody),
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
    final enter = key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter;
    if (_phase == _Phase.wrong) {
      if (enter || key == LogicalKeyboardKey.space) {
        _next();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    if (key == LogicalKeyboardKey.escape) {
      _confirmExit();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.backspace) {
      _onKey(kDeleteKey);
      return KeyEventResult.handled;
    }
    if (enter) {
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
      if (ch == '?' || ch.toLowerCase() == 'h') {
        _showHint();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  String get _eyebrow {
    final l = context.l10n;
    final current = _index + 1;
    final total = widget.problems.length;
    return switch (widget.spec.mode) {
      SessionMode.lesson => l.progressLesson(widget.spec.level!, current, total),
      SessionMode.review => l.progressReview(current, total),
      _ => l.progressCustom(current, total),
    };
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.problems.length;
    final done = _index + (_phase == _Phase.answering ? 0 : 1);
    return PopScope(
      canPop: false,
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
              child: LayoutBuilder(
                builder: (context, box) {
                  final keyHeight = (box.maxHeight * 0.074).clamp(46.0, 62.0);
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 20, 0),
                        child: Row(
                          children: [
                            RoundIconButton(
                              icon: Icons.close_rounded,
                              tooltip: context.l10n.leave,
                              onTap: _confirmExit,
                            ),
                            const SizedBox(width: 16),
                            Expanded(child: ThinProgressBar(value: done / total)),
                            const SizedBox(width: 14),
                            ElapsedLabel(watch: _problemWatch),
                          ],
                        ),
                      ),
                      Expanded(child: _problemArea(context)),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, a) => FadeTransition(
                          opacity: a,
                          child: SizeTransition(sizeFactor: a, axisAlignment: -1, child: child),
                        ),
                        child: _phase == _Phase.wrong
                            ? _solutionPanel(context, keyHeight)
                            : _inputPanel(context, keyHeight),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _problemArea(BuildContext context) {
    final problem = _problem;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        controller: _scroll,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              Eyebrow(_eyebrow),
              if (problem.prompt != null) ...[
                const SizedBox(height: 10),
                Text(
                  typo(problem.prompt!),
                  textAlign: TextAlign.center,
                  style: Txt.muted(context, 15),
                ),
              ],
              const SizedBox(height: 14),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.96, end: 1.0).animate(a),
                    child: child,
                  ),
                ),
                child: Shake(
                  key: ValueKey(_index),
                  animation: _shake,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Semantics(
                      label: MathText.plain(problem.question),
                      child: ExcludeSemantics(
                        child: MathText(
                          problem.question,
                          textAlign: TextAlign.center,
                          style: Txt.number(context, 54, weight: FontWeight.w300, letterSpacing: -1.2),
                        ),
                      ),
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
              if (_hints > 0 && _phase != _Phase.wrong) ...[
                const SizedBox(height: 26),
                const Hairline(),
                const SizedBox(height: 18),
                StepList(steps: problem.steps, visible: _hints, mathSize: 17),
              ],
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputPanel(BuildContext context, double keyHeight) {
    final steps = _problem.steps.length;
    final l = context.l10n;
    final hintLabel = _hints == 0 ? l.hint : l.hintCount(_hints, steps);
    return Padding(
      key: const ValueKey('input'),
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              PillAction(
                label: hintLabel,
                icon: Icons.lightbulb_outline_rounded,
                onTap: _phase == _Phase.answering && _hints < steps ? _showHint : null,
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
            decimal: _problem.decimalInput,
            enabled: _phase == _Phase.answering,
            keyHeight: keyHeight,
          ),
        ],
      ),
    );
  }

  Widget _solutionPanel(BuildContext context, double keyHeight) {
    final p = context.palette;
    return Container(
      key: const ValueKey('solution'),
      width: double.infinity,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: p.border)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.auto_stories_outlined, size: 20, color: p.accent),
              const SizedBox(width: 8),
              Text(context.l10n.solution, style: Txt.title(context, 16)),
            ],
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: keyHeight * 4 + 30),
            child: SingleChildScrollView(
              child: StepList(steps: _problem.steps, mathSize: 17),
            ),
          ),
          const SizedBox(height: 16),
          AppButton(label: context.l10n.continueAction, onPressed: _next),
        ],
      ),
    );
  }
}


