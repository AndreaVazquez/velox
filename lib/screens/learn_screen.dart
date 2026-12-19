import 'package:flutter/material.dart';

import '../data/curriculum.dart';
import '../data/models.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'lesson_screen.dart';
import 'placement_screen.dart';

void openLesson(BuildContext context, Technique t) =>
    Navigator.of(context).push(fadeRoute<void>(LessonScreen(technique: t)));

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = context.palette;
    final total = allTechniques.length * 3;
    return SafeArea(
      bottom: false,
      child: Constrained(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
          children: [
            Text(context.l10n.navLessons, style: Txt.display(context)),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.lessonsSummary(allTechniques.length, modules.length),
                    style: Txt.label(context, 14),
                  ),
                ),
                Icon(Icons.star_rounded, size: 18, color: p.gold),
                const SizedBox(width: 4),
                Text(
                  '${state.totalStars}/$total',
                  style: Txt.number(context, 14.5, weight: FontWeight.w600, letterSpacing: 0),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: Pressable(
                scale: 0.97,
                onTap: () => Navigator.of(context).push(fadeRoute<void>(const PlacementScreen())),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.flag_rounded, size: 18, color: p.accent),
                      const SizedBox(width: 6),
                      Text(context.l10n.placementLink, style: Txt.title(context, 14.5).copyWith(color: p.accent)),
                    ],
                  ),
                ),
              ),
            ),
            for (final m in modules) ...[
              const SizedBox(height: 36),
              _ModuleHeader(module: m),
              const SizedBox(height: 4),
              for (var i = 0; i < m.techniques.length; i++) ...[
                if (i > 0) const Hairline(indent: 58),
                ListRow(
                  leading: TechniqueBadge(m.techniques[i], size: 44),
                  title: m.techniques[i].title,
                  subtitle: m.techniques[i].tagline,
                  trailing: _Status(technique: m.techniques[i]),
                  onTap: () => openLesson(context, m.techniques[i]),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ModuleHeader extends StatelessWidget {
  const _ModuleHeader({required this.module});

  final Module module;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final state = AppScope.of(context);
    final stars = module.techniques.fold(0, (s, t) => s + state.starsFor(t.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(text: '${module.number}  ', style: TextStyle(color: p.hue(module.hue))),
                  TextSpan(text: module.title),
                ]),
                style: Txt.section(context),
              ),
            ),
            Icon(Icons.star_rounded, size: 14, color: stars > 0 ? p.gold : p.border),
            const SizedBox(width: 3),
            Text(
              '$stars/${module.techniques.length * 3}',
              style: Txt.number(context, 13, weight: FontWeight.w500, color: p.textFaint, letterSpacing: 0),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(module.description, style: Txt.label(context, 13.5)),
      ],
    );
  }
}

/// Stars earned, or a check for a technique placed out in the placement test.
class _Status extends StatelessWidget {
  const _Status({required this.technique});

  final Technique technique;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final progress = state.progressOf(technique.id);
    if (progress.stars == 0 && progress.placed) {
      return Tooltip(
        message: context.l10n.placedBadge,
        child: Semantics(
          label: context.l10n.placedBadge,
          child: Icon(Icons.check_circle_rounded, size: 18, color: context.palette.success),
        ),
      );
    }
    return StarRow(count: progress.stars, size: 13);
  }
}
