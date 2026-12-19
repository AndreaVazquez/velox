import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/curriculum.dart';
import '../data/models.dart';
import '../l10n/l10n.dart';
import '../l10n/lang.dart' show isEnglish;
import '../theme/app_theme.dart';
import 'math_text.dart';

/// Scales its child down slightly while pressed.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.975,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final String? semanticLabel;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => _set(true) : null,
          onTapUp: enabled ? (_) => _set(false) : null,
          onTapCancel: enabled ? () => _set(false) : null,
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _down ? widget.scale : 1,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class QCard extends StatelessWidget {
  const QCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.color,
    this.borderColor,
    this.radius = 22,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final box = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? p.border),
      ),
      child: child,
    );
    return onTap == null ? box : Pressable(onTap: onTap, child: box);
  }
}

enum ButtonTone { accent, neutral, quiet }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.tone = ButtonTone.accent,
    this.expand = true,
    this.height = 56,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final ButtonTone tone;
  final bool expand;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final enabled = onPressed != null;
    final (bg, fg) = switch (tone) {
      ButtonTone.accent => (p.accent, p.onAccent),
      ButtonTone.neutral => (p.surfaceAlt, p.text),
      ButtonTone.quiet => (Colors.transparent, p.textMuted),
    };
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 19, color: fg),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppFonts.sans,
              fontSize: 15.5,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.1,
              color: fg,
            ),
          ),
        ),
      ],
    );
    return Pressable(
      onTap: onPressed,
      semanticLabel: label,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: enabled ? 1 : 0.4,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(height * 0.32),
          ),
          child: content,
        ),
      ),
    );
  }
}

/// Page or card title in the display style.
class DisplayText extends StatelessWidget {
  const DisplayText(
    this.text, {
    super.key,
    this.size = 32,
    this.color,
    this.textAlign,
  });

  final String text;
  final double size;
  final Color? color;
  final TextAlign? textAlign;

  /// Keeps a short last word ("suman 10") from ending up alone on a line.
  static String noOrphan(String s) {
    final i = s.lastIndexOf(' ');
    if (i <= 0 || s.length - i - 1 > 3) return s;
    return '${s.substring(0, i)}\u00A0${s.substring(i + 1)}';
  }

  @override
  Widget build(BuildContext context) => Text(
        noOrphan(text),
        textAlign: textAlign,
        style: Txt.display(context, size).copyWith(color: color),
      );
}

/// One-pixel rule used instead of boxes to separate content.
class Hairline extends StatelessWidget {
  const Hairline({super.key, this.indent = 0, this.vertical = false});

  final double indent;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final color = context.palette.border;
    if (vertical) return Container(width: 1, color: color);
    return Padding(
      padding: EdgeInsets.only(left: indent),
      child: Container(height: 1, color: color),
    );
  }
}

/// Tappable row: the basic list element, with no card around it.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.titleColor,
    this.subtitleColor,
    this.padding = const EdgeInsets.symmetric(vertical: 14),
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;
  final Color? subtitleColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: padding,
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 14)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Txt.title(context, 15.5).copyWith(color: titleColor)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    typo(subtitle!),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Txt.label(context, 13).copyWith(color: subtitleColor),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
    if (onTap == null) return row;
    return Pressable(onTap: onTap, scale: 0.985, semanticLabel: title, child: row);
  }
}

/// Icon on a soft tint of its own colour.
class IconDot extends StatelessWidget {
  const IconDot({super.key, required this.icon, required this.color, this.size = 40});

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(size * 0.32),
        ),
        child: Icon(icon, color: color, size: size * 0.52),
      );
}

/// A figure and its label, set directly on the background.
class Figure extends StatelessWidget {
  const Figure({
    super.key,
    required this.value,
    required this.label,
    this.note,
    this.icon,
    this.iconColor,
    this.size = 30,
    this.center = false,
  });

  final String value;
  final String label;
  final String? note;
  final IconData? icon;
  final Color? iconColor;
  final double size;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final align = center ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    return Column(
      crossAxisAlignment: align,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 15, color: iconColor ?? p.textFaint),
              const SizedBox(width: 5),
            ],
            Text(label, style: Txt.label(context, 12.5)),
          ],
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(typo(value), style: Txt.figure(context, size)),
        ),
        if (note != null) ...[
          const SizedBox(height: 3),
          Text(
            typo(note!),
            textAlign: center ? TextAlign.center : TextAlign.start,
            style: Txt.label(context, 12).copyWith(color: p.textFaint),
          ),
        ],
      ],
    );
  }
}

/// Bold heading that opens a section, with an optional note on the right.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(child: Text(title, style: Txt.section(context))),
            ?trailing,
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 3),
          Text(typo(subtitle!), style: Txt.label(context, 13)),
        ],
      ],
    );
  }
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(text, style: Txt.eyebrow(context, color: color));
}

class TechniqueBadge extends StatelessWidget {
  const TechniqueBadge(this.technique, {super.key, this.size = 46, this.background});

  final Technique technique;
  final double size;

  /// Overrides the module tint, e.g. on top of a tinted panel.
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hue = moduleOf(technique).hue;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background ?? p.hueBg(hue),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      padding: EdgeInsets.all(size * 0.14),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          technique.symbol,
          style: Txt.number(
            context,
            size * 0.4,
            weight: FontWeight.w600,
            color: p.hue(hue),
            letterSpacing: -0.4,
          ),
        ),
      ),
    );
  }
}

class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.count, this.size = 15, this.total = 3});

  final int count;
  final double size;
  final int total;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: context.l10n.starsOf(count, total),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < total; i++)
              Icon(
                Icons.star_rounded,
                size: size,
                color: i < count ? p.gold : p.border,
              ),
          ],
        ),
      ),
    );
  }
}

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 64,
    this.stroke = 6,
    this.color,
    this.child,
  });

  final double value;
  final double size;
  final double stroke;
  final Color? color;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 1)),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => CustomPaint(
        painter: _RingPainter(v, p.surfaceAlt, color ?? p.accent, stroke),
        child: child,
      ),
      child: SizedBox(width: size, height: size, child: Center(child: child)),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.track, this.color, this.stroke);

  final double value;
  final Color track;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, math.pi * 2, false, base..color = track);
    if (value > 0) {
      canvas.drawArc(r, -math.pi / 2, math.pi * 2 * value, false, base..color = color);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color || old.track != track;
}

/// Pill-shaped segmented control.
/// Single-choice control. One thumb slides to the selected option, so the
/// change reads as a movement rather than two pills fading in and out.
class Segmented<T> extends StatelessWidget {
  const Segmented({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
  });

  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;

  static const _height = 38.0;
  static const _duration = Duration(milliseconds: 260);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final index = values.indexOf(selected);
    // The thumb is raised above the track: white in light mode, a lighter
    // grey in dark mode, where the surface colour would look sunken.
    final dark = Theme.of(context).brightness == Brightness.dark;
    final thumb = dark ? Color.alphaBlend(Colors.white.withValues(alpha: 0.09), p.surfaceAlt) : p.surface;
    final thumbBorder = dark ? Colors.white.withValues(alpha: 0.07) : p.border;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.surfaceAlt,
        borderRadius: BorderRadius.circular(14),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth / values.length;
          return SizedBox(
            height: _height,
            child: Stack(
              children: [
                AnimatedPositioned(
                  key: const ValueKey('segmented-thumb'),
                  duration: _duration,
                  curve: Curves.easeOutCubic,
                  left: width * math.max(index, 0),
                  top: 0,
                  width: width,
                  height: _height,
                  child: AnimatedOpacity(
                    duration: _duration,
                    opacity: index < 0 ? 0 : 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: thumb,
                        borderRadius: BorderRadius.circular(10),
                        // A hairline keeps the thumb distinct from the track.
                        border: Border.all(color: thumbBorder),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 6,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final v in values)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: v == selected,
                          label: labelOf(v),
                          excludeSemantics: true,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: v == selected ? null : () => onChanged(v),
                            child: Center(
                              child: AnimatedDefaultTextStyle(
                                duration: _duration,
                                curve: Curves.easeOutCubic,
                                style: TextStyle(
                                  fontFamily: AppFonts.sans,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: v == selected ? p.text : p.textMuted,
                                ),
                                child: Text(labelOf(v), maxLines: 1, overflow: TextOverflow.ellipsis),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Toggleable pill used for multi-selection.
class ToggleChip extends StatelessWidget {
  const ToggleChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? leading;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      scale: 0.95,
      onTap: onTap,
      semanticLabel: label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? p.accentSoft : p.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? p.accent.withValues(alpha: 0.35) : p.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[
              Text(
                leading!,
                style: Txt.number(context, 14,
                    weight: FontWeight.w600, color: selected ? p.accent : p.textMuted),
              ),
              const SizedBox(width: 7),
            ],
            Text(
              label,
              style: TextStyle(
                fontFamily: AppFonts.sans,
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: selected ? p.accent : p.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Centres content and limits its width on large screens.
class Constrained extends StatelessWidget {
  const Constrained({super.key, required this.child, this.maxWidth = 560});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}

/// Fades and slides its child in the first time it is built.
class Appear extends StatefulWidget {
  const Appear({super.key, required this.child, this.delay = Duration.zero, this.offset = 10});

  final Widget child;
  final Duration delay;
  final double offset;

  @override
  State<Appear> createState() => _AppearState();
}

class _AppearState extends State<Appear> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  late final Animation<double> _t = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
  Timer? _delay;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      _delay = Timer(widget.delay, _c.forward);
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _t,
        builder: (context, child) => Opacity(
          opacity: _t.value,
          child: Transform.translate(
            offset: Offset(0, (1 - _t.value) * widget.offset),
            child: child,
          ),
        ),
        child: widget.child,
      );
}

/// Route with a quiet fade-and-rise transition.
Route<T> fadeRoute<T>(Widget page) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final t = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: t,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.03), end: Offset.zero).animate(t),
            child: child,
          ),
        );
      },
    );

/// Small circular icon button used in top bars.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Tooltip(
      message: tooltip,
      child: Pressable(
        onTap: onTap,
        scale: 0.9,
        semanticLabel: tooltip,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: p.surfaceAlt, shape: BoxShape.circle),
          child: Icon(icon, size: 20, color: p.text),
        ),
      ),
    );
  }
}

const _weekdaysEs = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];
const _monthsEs = [
  'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
  'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
];
const _weekdaysEn = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const _monthsEn = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// "sábado, 19 de diciembre" / "Saturday, December 19".
String longDate(DateTime d) => isEnglish
    ? '${_weekdaysEn[d.weekday - 1]}, ${_monthsEn[d.month - 1]} ${d.day}'
    : '${_weekdaysEs[d.weekday - 1]}, ${d.day} de ${_monthsEs[d.month - 1]}';

/// "19 dic" / "Dec 19".
String shortDate(DateTime d) => isEnglish ? '${shortMonth(d.month)} ${d.day}' : '${d.day} ${shortMonth(d.month)}';

String capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

String shortMonth(int month) => (isEnglish ? _monthsEn : _monthsEs)[month - 1].substring(0, 3);
