import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:currency_app/core/theme/app_colors.dart';
import 'package:currency_app/core/utils/formatters.dart';
import 'package:currency_app/domain/model/rate_point.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RateChart extends StatefulWidget {
  const RateChart({
    super.key,
    required this.points,
    this.interactive = false,
    this.padding = 6,
    this.lineWidth = 2.4,
  });

  final List<RatePoint> points;
  final bool interactive;
  final double padding;
  final double lineWidth;

  @override
  State<RateChart> createState() => _RateChartState();
}

class _RateChartState extends State<RateChart> {
  int? _selected;

  void _select(Offset local, double width) {
    final n = widget.points.length;
    if (n < 2) return;
    final usable = width - widget.padding * 2;
    final i = (((local.dx - widget.padding) / usable) * (n - 1)).round().clamp(
      0,
      n - 1,
    );
    if (i != _selected) {
      HapticFeedback.selectionClick();
      setState(() => _selected = i);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final chart = CustomPaint(
          size: Size(box.maxWidth, box.maxHeight),
          painter: _ChartPainter(
            widget.points,
            selected: _selected,
            pad: widget.padding,
            lineWidth: widget.lineWidth,
          ),
        );
        if (!widget.interactive) return chart;

        final sel = _selected;
        return GestureDetector(
          onHorizontalDragStart: (d) => _select(d.localPosition, box.maxWidth),
          onHorizontalDragUpdate: (d) => _select(d.localPosition, box.maxWidth),
          onHorizontalDragEnd: (_) => setState(() => _selected = null),
          onTapDown: (d) => _select(d.localPosition, box.maxWidth),
          onTapUp: (_) => setState(() => _selected = null),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              chart,
              if (sel != null && sel < widget.points.length)
                _Bubble(
                  point: widget.points[sel],
                  x:
                      widget.padding +
                      (box.maxWidth - widget.padding * 2) *
                          sel /
                          (widget.points.length - 1),
                  width: box.maxWidth,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.point, required this.x, required this.width});
  final RatePoint point;
  final double x;
  final double width;

  @override
  Widget build(BuildContext context) {
    const w = 118.0;
    return Positioned(
      top: -4,
      left: (x - w / 2).clamp(0, math.max(0, width - w)),
      width: w,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              Fmt.number(point.rate),
              style: const TextStyle(
                color: AppColors.onAccent,
                fontWeight: FontWeight.w700,
                fontSize: 13,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              Fmt.dotDate(point.date),
              style: const TextStyle(color: Color(0xFF555555), fontSize: 10.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter(
    this.points, {
    this.selected,
    required this.pad,
    required this.lineWidth,
  });

  final List<RatePoint> points;
  final int? selected;
  final double pad;
  final double lineWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final values = points.map((p) => p.rate).toList();
    final mn = values.reduce(math.min), mx = values.reduce(math.max);
    final range = (mx - mn) == 0 ? 1.0 : mx - mn;

    Offset at(int i) => Offset(
      pad + i * (size.width - pad * 2) / (points.length - 1),
      pad + (1 - (values[i] - mn) / range) * (size.height - pad * 2),
    );

    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < points.length; i++) {
      final p0 = at(i - 1), p1 = at(i);
      final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
      line.quadraticBezierTo(p0.dx, p0.dy, mid.dx, mid.dy);
      if (i == points.length - 1) line.lineTo(p1.dx, p1.dy);
    }

    final last = at(points.length - 1);
    final area = Path.from(line)
      ..lineTo(last.dx, size.height)
      ..lineTo(at(0).dx, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          const [Color(0x59DADADA), Color(0x00DADADA)],
        ),
    );
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = lineWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFDADADA),
    );

    final sel = selected;
    if (sel != null) {
      final p = at(sel);
      canvas.drawLine(
        Offset(p.dx, 0),
        Offset(p.dx, size.height),
        Paint()
          ..color = const Color(0x33FFFFFF)
          ..strokeWidth = 1,
      );
      canvas.drawCircle(p, 6, Paint()..color = AppColors.accent);
    } else {
      canvas.drawCircle(last, 5, Paint()..color = const Color(0xFF161616));
      canvas.drawCircle(last, 3.6, Paint()..color = const Color(0xFFDADADA));
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.points != points || old.selected != selected;
}
