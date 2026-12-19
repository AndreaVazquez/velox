import 'package:flutter/material.dart';

import '../data/models.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'math_text.dart';

/// Worked solution, revealing the first [visible] steps.
class StepList extends StatelessWidget {
  const StepList({
    super.key,
    required this.steps,
    this.visible,
    this.mathSize = 19,
    this.animate = true,
  });

  final List<SolutionStep> steps;
  final int? visible;
  final double mathSize;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final count = (visible ?? steps.length).clamp(0, steps.length);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < count; i++)
          animate
              ? Appear(key: ValueKey('step-$i'), child: _StepTile(i, steps[i], mathSize, i == count - 1))
              : _StepTile(i, steps[i], mathSize, i == count - 1),
      ],
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile(this.index, this.step, this.mathSize, this.last);

  final int index;
  final SolutionStep step;
  final double mathSize;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            margin: const EdgeInsets.only(top: 1),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: p.accentSoft, shape: BoxShape.circle),
            child: Text(
              '${index + 1}',
              style: Txt.number(context, 12, weight: FontWeight.w600, color: p.accent),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(typo(step.text), style: Txt.body(context, 14.5).copyWith(color: p.textMuted)),
                if (step.math != null) ...[
                  const SizedBox(height: 4),
                  MathText(step.math!, style: Txt.number(context, mathSize, letterSpacing: -0.3)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
