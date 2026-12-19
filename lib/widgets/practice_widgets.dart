import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../l10n/l10n.dart';
import '../l10n/lang.dart';
import '../theme/app_theme.dart';
import 'common.dart';

enum AnswerState { typing, correct, wrong }

/// The large typed answer with its underline and feedback.
class AnswerField extends StatelessWidget {
  const AnswerField({
    super.key,
    required this.input,
    required this.state,
    this.suffix,
    this.correctText,
  });

  final String input;
  final AnswerState state;
  final String? suffix;

  /// Shown under a wrong answer.
  final String? correctText;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = switch (state) {
      AnswerState.typing => p.text,
      AnswerState.correct => p.success,
      AnswerState.wrong => p.error,
    };
    final line = switch (state) {
      AnswerState.typing => input.isEmpty ? p.border : p.accent,
      AnswerState.correct => p.success,
      AnswerState.wrong => p.error,
    };
    final empty = input.isEmpty;
    final text = empty ? '?' : fmtTyped(input);
    // English writes the euro sign before the amount; units otherwise follow it.
    final prefix = suffix == '€' && isEnglish;
    final unit = suffix == null || empty
        ? null
        : Text(suffix!, style: Txt.number(context, 28, color: p.textMuted));
    final unitGap = SizedBox(width: suffix == '%' && isEnglish ? 2 : 8);
    return Semantics(
      liveRegion: true,
      label: empty ? context.l10n.emptyAnswer : context.l10n.yourAnswer(text),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              if (unit != null && prefix) ...[unit, unitGap],
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 180),
                    style: Txt.number(
                      context,
                      46,
                      weight: FontWeight.w500,
                      color: empty ? p.textFaint.withValues(alpha: 0.5) : color,
                    ),
                    child: Text(text),
                  ),
                ),
              ),
              if (unit != null && !prefix) ...[unitGap, unit],
            ],
          ),
          const SizedBox(height: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            height: 3,
            width: math.max(72, math.min(260, 30.0 * text.length + 24)),
            decoration: BoxDecoration(color: line, borderRadius: BorderRadius.circular(2)),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: state == AnswerState.wrong && correctText != null
                ? Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(text: '${context.l10n.correctAnswer}  ', style: Txt.label(context, 14)),
                        TextSpan(
                          text: correctText,
                          style: Txt.number(context, 22, weight: FontWeight.w600, color: p.success),
                        ),
                      ]),
                    ),
                  )
                : state == AnswerState.correct
                    ? Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Appear(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle_rounded, color: p.success, size: 20),
                              const SizedBox(width: 6),
                              Text(context.l10n.correct, style: Txt.title(context, 15).copyWith(color: p.success)),
                            ],
                          ),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// Horizontal shake driven by [animation] (0 → 1).
class Shake extends StatelessWidget {
  const Shake({super.key, required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final t = animation.value;
          final dx = math.sin(t * math.pi * 6) * 10 * (1 - t);
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
        child: child,
      );
}

class ThinProgressBar extends StatelessWidget {
  const ThinProgressBar({super.key, required this.value, this.color, this.height = 6});

  final double value;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            children: [
              Container(color: p.surfaceAlt),
              AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                width: box.maxWidth * value.clamp(0, 1),
                decoration: BoxDecoration(
                  color: color ?? p.accent,
                  borderRadius: BorderRadius.circular(height),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Seconds elapsed on [watch], refreshed ten times per second.
class ElapsedLabel extends StatefulWidget {
  const ElapsedLabel({super.key, required this.watch});

  final Stopwatch watch;

  @override
  State<ElapsedLabel> createState() => _ElapsedLabelState();
}

class _ElapsedLabelState extends State<ElapsedLabel> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (mounted && widget.watch.isRunning) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule_rounded, size: 16, color: p.textFaint),
          const SizedBox(width: 5),
          SizedBox(
            width: 48,
            child: Text(
              fmtSeconds(widget.watch.elapsedMilliseconds),
              style: Txt.number(context, 14, weight: FontWeight.w500, color: p.textMuted, letterSpacing: 0),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact rounded action used above the keypad.
class PillAction extends StatelessWidget {
  const PillAction({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.accent = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final enabled = onTap != null;
    final bg = accent ? p.accent : p.surface;
    final fg = accent ? p.onAccent : p.text;
    return Pressable(
      onTap: onTap,
      scale: 0.95,
      semanticLabel: label,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 160),
        opacity: enabled ? 1 : 0.38,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(22),
            border: accent ? null : Border.all(color: p.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 7),
              ],
              Text(
                label,
                style: TextStyle(
                  fontFamily: AppFonts.sans,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
