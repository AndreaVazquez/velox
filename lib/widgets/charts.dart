import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../l10n/lang.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'common.dart';

// ─── Activity heatmap ───────────────────────────────────────────────────────

/// Correct answers per day over the last [weeks] weeks. The four steps of the
/// sequential ramp are tied to the daily goal, so a dark cell means a goal met.
class ActivityHeatmap extends StatefulWidget {
  const ActivityHeatmap({
    super.key,
    required this.counts,
    required this.today,
    required this.goal,
    this.weeks = 16,
  });

  final Map<String, int> counts;
  final DateTime today;
  final int goal;
  final int weeks;

  @override
  State<ActivityHeatmap> createState() => _ActivityHeatmapState();
}

class _ActivityHeatmapState extends State<ActivityHeatmap> {
  DateTime? _selected;

  static const _gap = 3.0;
  static const _labelWidth = 18.0;
  static List<String> get _weekdayLabels =>
      isEnglish ? const ['M', '', 'W', '', 'F', '', ''] : const ['L', '', 'X', '', 'V', '', ''];

  DateTime get _start {
    final t = DateTime(widget.today.year, widget.today.month, widget.today.day);
    final monday = addDays(t, -(t.weekday - 1));
    return addDays(monday, -7 * (widget.weeks - 1));
  }

  int _level(int count) {
    if (count <= 0) return -1;
    final g = math.max(1, widget.goal);
    if (count >= g) return 3;
    if (count >= g * 0.6) return 2;
    if (count >= g * 0.25) return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final start = _start;
    final today = DateTime(widget.today.year, widget.today.month, widget.today.day);
    final activeDays = List.generate(widget.weeks * 7, (i) => addDays(start, i))
        .where((d) => !d.isAfter(today) && (widget.counts[dayKey(d)] ?? 0) > 0)
        .length;
    return Semantics(
      label: context.l10n.heatmapLabel(widget.weeks, activeDays),
      child: LayoutBuilder(
        builder: (context, box) {
          final cell = ((box.maxWidth - _labelWidth - _gap * (widget.weeks - 1)) / widget.weeks)
              .clamp(8.0, 22.0);
          final gridWidth = cell * widget.weeks + _gap * (widget.weeks - 1);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Month labels.
              SizedBox(
                height: 18,
                width: _labelWidth + gridWidth,
                child: Stack(
                  children: [
                    for (var w = 0; w < widget.weeks; w++)
                      if (_monthStartsIn(addDays(start, w * 7)) case final month?)
                        Positioned(
                          left: _labelWidth + w * (cell + _gap),
                          child: Text(month, style: Txt.label(context, 11)),
                        ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: _labelWidth,
                    child: Column(
                      children: [
                        for (var d = 0; d < 7; d++)
                          SizedBox(
                            height: cell + (d < 6 ? _gap : 0),
                            child: Align(
                              alignment: Alignment.topLeft,
                              child: Text(_weekdayLabels[d], style: Txt.label(context, 10.5)),
                            ),
                          ),
                      ],
                    ),
                  ),
                  for (var w = 0; w < widget.weeks; w++) ...[
                    if (w > 0) const SizedBox(width: _gap),
                    Column(
                      children: [
                        for (var d = 0; d < 7; d++) ...[
                          if (d > 0) const SizedBox(height: _gap),
                          _cell(context, addDays(start, w * 7 + d), today, cell),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _detail(context)),
                  Text(context.l10n.less, style: Txt.label(context, 11)),
                  const SizedBox(width: 6),
                  _swatch(p.surfaceAlt),
                  for (final c in p.heat) ...[const SizedBox(width: 3), _swatch(c)],
                  const SizedBox(width: 6),
                  Text(context.l10n.more, style: Txt.label(context, 11)),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  String? _monthStartsIn(DateTime weekStart) {
    for (var i = 0; i < 7; i++) {
      final d = addDays(weekStart, i);
      if (d.day == 1) return shortMonth(d.month);
    }
    return null;
  }

  Widget _swatch(Color c) => Container(
        width: 11,
        height: 11,
        decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3)),
      );

  Widget _detail(BuildContext context) {
    final p = context.palette;
    final d = _selected;
    if (d == null) return Text(context.l10n.tapADay, style: Txt.label(context, 12));
    final n = widget.counts[dayKey(d)] ?? 0;
    return Text.rich(
      TextSpan(children: [
        TextSpan(
          text: n == 0 ? context.l10n.noPractice : context.l10n.correctAnswers(n),
          style: Txt.title(context, 13).copyWith(color: p.text),
        ),
        TextSpan(text: '  ${longDate(d)}', style: Txt.label(context, 12)),
      ]),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _cell(BuildContext context, DateTime d, DateTime today, double size) {
    final p = context.palette;
    if (d.isAfter(today)) return SizedBox(width: size, height: size);
    final count = widget.counts[dayKey(d)] ?? 0;
    final level = _level(count);
    final selected = _selected != null && dayKey(_selected!) == dayKey(d);
    final isToday = dayKey(d) == dayKey(today);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _selected = selected ? null : d),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: level < 0 ? p.surfaceAlt : p.heat[level],
          borderRadius: BorderRadius.circular(math.min(4, size / 4)),
          border: selected || isToday
              ? Border.all(color: selected ? p.text : p.textFaint, width: selected ? 2 : 1.2)
              : null,
        ),
      ),
    );
  }
}

// ─── Sprint trend ───────────────────────────────────────────────────────────

class TrendPoint {
  const TrendPoint(this.at, this.value);

  final DateTime at;
  final int value;
}

/// Score of each sprint with one configuration, oldest to newest.
class SprintTrendChart extends StatefulWidget {
  const SprintTrendChart({super.key, required this.points, this.height = 170});

  final List<TrendPoint> points;
  final double height;

  @override
  State<SprintTrendChart> createState() => _SprintTrendChartState();
}

class _SprintTrendChartState extends State<SprintTrendChart> {
  int? _hover;

  int _indexAt(Offset local, double width) {
    final n = widget.points.length;
    final plotW = width - _TrendPainter.leftPad - _TrendPainter.rightPad;
    final x = (local.dx - _TrendPainter.leftPad).clamp(0, plotW);
    return ((x / plotW) * (n - 1)).round().clamp(0, n - 1);
  }

  void _pick(Offset local, double width) => setState(() => _hover = _indexAt(local, width));

  /// A tap selects a sprint; tapping the selected one again clears it.
  void _toggle(Offset local, double width) {
    final i = _indexAt(local, width);
    setState(() => _hover = _hover == i ? null : i);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final pts = widget.points;
    final best = pts.map((e) => e.value).reduce(math.max);
    final last = pts.last.value;
    final hover = _hover;
    final shown = hover == null ? pts.last : pts[hover];
    final l = context.l10n;
    return Semantics(
      label: l.trendLabel(pts.length, last, best),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Readout: value leads, label follows.
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('${shown.value}', style: Txt.figure(context, 26)),
              const SizedBox(width: 6),
              Text(
                hover == null ? l.inLastRound : l.correctOn(shortDate(shown.at)),
                style: Txt.label(context, 12.5),
              ),
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 14,
                    height: 2,
                    decoration: BoxDecoration(color: p.gold, borderRadius: BorderRadius.circular(1)),
                  ),
                  const SizedBox(width: 6),
                  Text(l.bestScore(best), style: Txt.label(context, 12.5)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, box) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _toggle(d.localPosition, box.maxWidth),
              onHorizontalDragStart: (d) => _pick(d.localPosition, box.maxWidth),
              onHorizontalDragUpdate: (d) => _pick(d.localPosition, box.maxWidth),
              child: MouseRegion(
                onHover: (e) => _pick(e.localPosition, box.maxWidth),
                onExit: (_) => setState(() => _hover = null),
                child: CustomPaint(
                  size: Size(box.maxWidth, widget.height + 22),
                  painter: _TrendPainter(
                    points: pts,
                    hover: hover,
                    best: best,
                    line: p.accent,
                    grid: p.border,
                    surface: p.surface,
                    gold: p.gold,
                    crosshair: p.textFaint,
                    labelStyle: Txt.number(context, 11, color: p.textMuted, letterSpacing: 0),
                    dateLabel: shortDate,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.points,
    required this.hover,
    required this.best,
    required this.line,
    required this.grid,
    required this.surface,
    required this.gold,
    required this.crosshair,
    required this.labelStyle,
    required this.dateLabel,
  });

  static const leftPad = 30.0;
  static const rightPad = 10.0;
  static const axisBand = 22.0;

  final List<TrendPoint> points;
  final int? hover;
  final int best;
  final Color line;
  final Color grid;
  final Color surface;
  final Color gold;
  final Color crosshair;
  final TextStyle labelStyle;
  final String Function(DateTime) dateLabel;

  static int _niceStep(int max) {
    for (final s in [2, 5, 10, 20, 25, 50, 100]) {
      if (max / s <= 4) return s;
    }
    return 200;
  }

  void _text(Canvas canvas, String s, Offset at, {TextAlign align = TextAlign.left}) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = switch (align) {
      TextAlign.right => at.dx - tp.width,
      TextAlign.center => at.dx - tp.width / 2,
      _ => at.dx,
    };
    tp.paint(canvas, Offset(dx, at.dy - tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final plotH = size.height - axisBand;
    final plotW = size.width - leftPad - rightPad;
    final step = _niceStep(math.max(1, best));
    final top = ((best * 1.1) / step).ceil() * step;
    final yMax = math.max(step, top);
    double y(num v) => plotH - (v / yMax) * (plotH - 8);
    double x(int i) => leftPad + (points.length == 1 ? plotW / 2 : plotW * i / (points.length - 1));

    // Gridlines: solid hairlines with clean tick values.
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var v = 0; v <= yMax; v += step) {
      final gy = y(v).roundToDouble() + 0.5;
      canvas.drawLine(Offset(leftPad, gy), Offset(size.width - rightPad, gy), gridPaint);
      _text(canvas, '$v', Offset(leftPad - 8, gy), align: TextAlign.right);
    }

    // Record reference.
    final by = y(best);
    canvas.drawLine(
      Offset(leftPad, by),
      Offset(size.width - rightPad, by),
      Paint()
        ..color = gold.withValues(alpha: 0.7)
        ..strokeWidth = 1.5,
    );

    // Area wash and line.
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final o = Offset(x(i), y(points[i].value));
      i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
    }
    final area = Path.from(path)
      ..lineTo(x(points.length - 1), y(0))
      ..lineTo(x(0), y(0))
      ..close();
    canvas.drawPath(area, Paint()..color = line.withValues(alpha: 0.1));
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // Crosshair on the hovered sprint.
    final h = hover;
    if (h != null) {
      canvas.drawLine(
        Offset(x(h), 0),
        Offset(x(h), plotH),
        Paint()
          ..color = crosshair
          ..strokeWidth = 1,
      );
    }

    // End dot (and hovered dot) with a surface ring.
    void dot(int i) {
      final c = Offset(x(i), y(points[i].value));
      canvas.drawCircle(c, 6.5, Paint()..color = surface);
      canvas.drawCircle(c, 4.5, Paint()..color = line);
    }

    dot(points.length - 1);
    if (h != null && h != points.length - 1) dot(h);

    // X-axis: first and last date only.
    final ay = size.height - axisBand / 2 + 2;
    _text(canvas, dateLabel(points.first.at), Offset(x(0), ay),
        align: points.length == 1 ? TextAlign.center : TextAlign.left);
    if (points.length > 1) {
      _text(canvas, dateLabel(points.last.at), Offset(x(points.length - 1), ay), align: TextAlign.right);
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.points != points || old.hover != hover || old.line != line || old.surface != surface;
}
