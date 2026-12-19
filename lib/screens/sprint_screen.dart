import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../core/format.dart';
import '../data/models.dart';
import '../data/sprint.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../state/session.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/keypad.dart';
import '../widgets/math_text.dart';
import '../widgets/practice_widgets.dart';
import '../widgets/step_list.dart';

enum _Stage { countdown, running, done }

/// Timed drill: as many correct answers as possible before time runs out.
class SprintScreen extends StatefulWidget {
  const SprintScreen({super.key, required this.config});

  final SprintConfig config;

  @override
  State<SprintScreen> createState() => SprintScreenState();
}

class SprintScreenState extends State<SprintScreen> with SingleTickerProviderStateMixin {
  final _rng = Random();
  final _attempts = <Attempt>[];
  final _focus = FocusNode(debugLabel: 'sprint');
  Timer? _countdownTimer;

  /// Frame-synchronised clock: accurate on device and driven by fake time in tests.
  late final Ticker _ticker = createTicker(_onTick);
  int _elapsedMs = 0;
  int _paintedMs = 0;
  int _problemStartMs = 0;
  _Stage _stage = _Stage.countdown;
  int _countdown = 3;
  /// Techniques of a technique drill, each with the level to ask it at.
  late final List<(Technique, int)> _pool = AppScope.read(context).sprintTechniques(widget.config);
  late Problem _problem = _generate();
  String _input = '';
  int _flash = 0;
  RecordOutcome? _outcome;
  SessionResult? _result;

  AppState get _state => AppScope.read(context);

  @visibleForTesting
  Problem get currentProblem => _problem;

  Problem _generate() => widget.config.kind == SprintKind.techniques
      ? sprintTechniqueProblem(_rng, _pool)
      : sprintProblem(_rng, widget.config);
  int get _totalMs => widget.config.seconds * 1000;
  int get _remainingMs => max(0, _totalMs - _elapsedMs);
  int get _problemMs => _elapsedMs - _problemStartMs;
  int get _score => _attempts.where((a) => a.correct).length;

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_countdown > 1) {
        setState(() => _countdown--);
      } else {
        t.cancel();
        _start();
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _ticker.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _start() {
    setState(() => _stage = _Stage.running);
    _ticker.start();
    _focus.requestFocus();
  }

  void _onTick(Duration elapsed) {
    if (_stage != _Stage.running) return;
    _elapsedMs = elapsed.inMilliseconds;
    if (_remainingMs <= 0) {
      _end();
    } else if (_elapsedMs - _paintedMs >= 100) {
      _paintedMs = _elapsedMs;
      setState(() {});
    }
  }

  void _nextProblem() {
    var next = _generate();
    for (var i = 0; i < 5 && next.question == _problem.question; i++) {
      next = _generate();
    }
    _problem = next;
    _input = '';
    _problemStartMs = _elapsedMs;
  }

  void _onKey(String key) {
    if (_stage != _Stage.running) return;
    _state.tap();
    setState(() {
      if (key == kDeleteKey) {
        if (_input.isNotEmpty) _input = _input.substring(0, _input.length - 1);
      } else if (key == ',') {
        if (_problem.decimalInput && !_input.contains(',')) _input = _input.isEmpty ? '0,' : '$_input,';
      } else if (_input.replaceAll(',', '').length < 10) {
        _input = _input == '0' ? key : '$_input$key';
      }
    });
    final value = parseTyped(_input);
    if (value != null && !_input.endsWith(',') && sameValue(value, _problem.answer)) {
      _attempts.add(Attempt(
        problem: _problem,
        given: _input,
        correct: true,
        hinted: false,
        ms: _problemMs,
      ));
      _state.success();
      setState(() {
        _flash++;
        _nextProblem();
      });
    }
  }

  void _skip() {
    if (_stage != _Stage.running) return;
    _attempts.add(Attempt(
      problem: _problem,
      given: _input,
      correct: false,
      hinted: false,
      skipped: true,
      ms: _problemMs,
    ));
    _state.tap();
    setState(_nextProblem);
  }

  void _end() {
    _ticker.stop();
    final result = SessionResult(
      mode: SessionMode.sprint,
      attempts: List.of(_attempts),
      elapsedMs: _totalMs,
      sprint: widget.config,
    );
    final outcome = _state.recordSession(result);
    setState(() {
      _stage = _Stage.done;
      _result = result;
      _outcome = outcome;
    });
  }

  Future<void> _confirmExit() async {
    if (_stage != _Stage.running) {
      Navigator.of(context).pop();
      return;
    }
    final l = context.l10n;
    final leave = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.leaveSprintTitle),
        content: Text(l.leaveSprintBody),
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
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _confirmExit();
      return KeyEventResult.handled;
    }
    if (_stage != _Stage.running) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      _onKey(kDeleteKey);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.tab) {
      _skip();
      return KeyEventResult.handled;
    }
    final ch = event.character;
    if (ch != null && ch.length == 1 && '0123456789'.contains(ch)) {
      _onKey(ch);
      return KeyEventResult.handled;
    }
    if (ch == ',' || ch == '.') {
      _onKey(',');
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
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
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: switch (_stage) {
                  _Stage.countdown => _CountdownView(key: const ValueKey('c'), value: _countdown, config: widget.config),
                  _Stage.running => _running(context),
                  _Stage.done => _SprintResults(
                      key: const ValueKey('d'),
                      config: widget.config,
                      result: _result!,
                      outcome: _outcome!,
                    ),
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _running(BuildContext context) {
    final p = context.palette;
    final remaining = _remainingMs;
    final seconds = (remaining / 1000).ceil();
    final urgent = remaining <= 10000;
    return LayoutBuilder(
      key: const ValueKey('r'),
      builder: (context, box) {
        final keyHeight = (box.maxHeight * 0.08).clamp(48.0, 66.0);
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 20, 0),
              child: Row(
                children: [
                  RoundIconButton(icon: Icons.close_rounded, tooltip: context.l10n.leave, onTap: _confirmExit),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ThinProgressBar(
                      value: remaining / _totalMs,
                      color: urgent ? p.error : p.accent,
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 52,
                    child: Text(
                      '$seconds${kNbsp}s',
                      textAlign: TextAlign.right,
                      style: Txt.number(context, 15,
                          weight: FontWeight.w600, color: urgent ? p.error : p.textMuted, letterSpacing: 0),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TweenAnimationBuilder<double>(
                    key: ValueKey(_flash),
                    tween: Tween(begin: _flash == 0 ? 1 : 1.25, end: 1),
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutBack,
                    builder: (context, s, child) => Transform.scale(scale: s, child: child),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.bolt_rounded, color: p.gold, size: 22),
                        const SizedBox(width: 4),
                        Text(
                          '$_score',
                          style: Txt.number(context, 22, weight: FontWeight.w600, letterSpacing: 0),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_problem.prompt != null) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Text(
                        typo(_problem.prompt!),
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        style: Txt.muted(context, 14.5),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: MathText(
                        _problem.question,
                        style: Txt.number(context, 58, weight: FontWeight.w300, letterSpacing: -1.4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  AnswerField(input: _input, suffix: _problem.suffix, state: AnswerState.typing),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      PillAction(label: context.l10n.skip, icon: Icons.redo_rounded, onTap: _skip),
                      const Spacer(),
                      Text(
                        widget.config.summary,
                        style: Txt.label(context, 12.5).copyWith(color: p.textFaint),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Keypad(onKey: _onKey, decimal: _problem.decimalInput, keyHeight: keyHeight),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CountdownView extends StatelessWidget {
  const _CountdownView({super.key, required this.value, required this.config});

  final int value;
  final SprintConfig config;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Eyebrow(context.l10n.sprintEyebrow(config.seconds ~/ 60)),
          const SizedBox(height: 18),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, a) => FadeTransition(
              opacity: a,
              child: ScaleTransition(scale: Tween(begin: 1.4, end: 1.0).animate(a), child: child),
            ),
            child: Text(
              '$value',
              key: ValueKey(value),
              style: Txt.figure(context, 120, color: p.accent).copyWith(
                fontWeight: FontWeight.w300,
                height: 1,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(context.l10n.getReady, style: Txt.muted(context, 16)),
          const SizedBox(height: 6),
          Text(
            context.l10n.autoCheck,
            style: Txt.label(context, 13).copyWith(color: p.textFaint),
          ),
        ],
      ),
    );
  }
}

class _SprintResults extends StatelessWidget {
  const _SprintResults({
    super.key,
    required this.config,
    required this.result,
    required this.outcome,
  });

  final SprintConfig config;
  final SessionResult result;
  final RecordOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = context.l10n;
    final score = result.correct;
    final previous = outcome.previousBest;
    final record = score > 0 && (previous == null || score > previous);
    final perMinute = score * 60 / config.seconds;
    // Everything skipped, then the three slowest correct answers.
    final skipped = result.attempts.where((a) => a.skipped).take(6).toList();
    final slowest = (result.attempts.where((a) => a.correct).toList()..sort((a, b) => b.ms.compareTo(a.ms)))
        .take(3)
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 28),
      children: [
        Center(child: Text(l.sprintHeader(config.summary), style: Txt.label(context, 13))),
        const SizedBox(height: 18),
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: score.toDouble()),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => Text(
              '${v.round()}',
              style: Txt.figure(context, 104, color: p.text),
            ),
          ),
        ),
        Center(child: Text(l.correctWord(score), style: Txt.muted(context, 17))),
        const SizedBox(height: 18),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: record ? p.gold.withValues(alpha: 0.16) : p.surfaceAlt,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  record ? Icons.emoji_events_rounded : Icons.flag_outlined,
                  size: 18,
                  color: record ? p.gold : p.textMuted,
                ),
                const SizedBox(width: 6),
                Text(
                  record
                      ? (previous == null ? l.firstBest : l.newBest(previous))
                      : l.bestColon(previous ?? 0),
                  style: Txt.title(context, 14).copyWith(color: record ? p.text : p.textMuted),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            _cell(context, fmtNum(perMinute, decimals: 1), l.perMinute),
            Container(width: 1, height: 40, color: p.border),
            _cell(context, result.avgMs == 0 ? '—' : fmtSeconds(result.avgMs), l.statAverageTime),
            Container(width: 1, height: 40, color: p.border),
            _cell(context, '${result.skipped}', l.skippedWord(result.skipped)),
          ],
        ),
        if (skipped.isNotEmpty || slowest.isNotEmpty) ...[
          const SizedBox(height: 32),
          SectionTitle(l.toReview),
          const SizedBox(height: 4),
          for (final (i, a) in [...skipped, ...slowest].indexed) ...[
            if (i > 0) const Hairline(),
            _ReviewTile(attempt: a),
          ],
        ],
        const SizedBox(height: 32),
        AppButton(
          label: l.again,
          icon: Icons.replay_rounded,
          onPressed: () => Navigator.of(context).pushReplacement(
            fadeRoute<void>(SprintScreen(config: config)),
          ),
        ),
        const SizedBox(height: 10),
        AppButton(
          label: l.done,
          tone: ButtonTone.neutral,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _cell(BuildContext context, String value, String label) => Expanded(
        child: Column(
          children: [
            Text(typo(value), style: Txt.figure(context, 24)),
            const SizedBox(height: 4),
            Text(label, style: Txt.label(context, 12.5)),
          ],
        ),
      );
}

/// A skipped or slow exercise, solved; tapping it shows the steps when the
/// exercise comes from a technique.
class _ReviewTile extends StatefulWidget {
  const _ReviewTile({required this.attempt});

  final Attempt attempt;

  @override
  State<_ReviewTile> createState() => _ReviewTileState();
}

class _ReviewTileState extends State<_ReviewTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = context.l10n;
    final a = widget.attempt;
    final steps = a.problem.steps;
    final note = a.skipped ? l.sprintSkippedRow : l.sprintSlowRow(fmtSeconds(a.ms));
    return Pressable(
      scale: 0.985,
      onTap: steps.isEmpty ? null : () => setState(() => _open = !_open),
      semanticLabel: '${MathText.plain(solvedSource(a.problem))}. $note',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: MathText(
                          solvedSource(a.problem),
                          style: Txt.number(context, 19, weight: FontWeight.w500),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        note,
                        style: Txt.label(context, 12.5).copyWith(color: a.skipped ? p.error : p.textMuted),
                      ),
                    ],
                  ),
                ),
                if (steps.isNotEmpty)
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
                      padding: const EdgeInsets.only(top: 14, right: 6),
                      child: StepList(steps: steps, mathSize: 16, animate: false),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}
