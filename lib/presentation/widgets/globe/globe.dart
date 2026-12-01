import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class _LandData {
  _LandData(this.rings);
  final List<Float32List> rings;

  static Future<_LandData>? _loading;

  static Future<_LandData> load() => _loading ??= () async {
    final raw = await rootBundle.loadString('assets/geo/land.json');
    final list = jsonDecode(raw) as List;
    const rad = math.pi / 180;
    final rings = <Float32List>[];
    for (final ring in list) {
      final coords = (ring as List).cast<num>();
      final out = Float32List(coords.length ~/ 2 * 3);
      for (var i = 0, j = 0; i + 1 < coords.length; i += 2, j += 3) {
        final lon = coords[i] * rad, lat = coords[i + 1] * rad;
        final c = math.cos(lat);
        out[j] = c * math.cos(lon);
        out[j + 1] = c * math.sin(lon);
        out[j + 2] = math.sin(lat);
      }
      rings.add(out);
    }
    return _LandData(rings);
  }();
}

class Globe extends StatefulWidget {
  const Globe({
    super.key,
    this.animate = true,
    this.degreesPerSecond = 12,
    this.tilt = 18,
    this.initialLongitude = -20,
  });

  final bool animate;
  final double degreesPerSecond;

  final double tilt;
  final double initialLongitude;

  @override
  State<Globe> createState() => _GlobeState();
}

class _GlobeState extends State<Globe> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  final _rotation = ValueNotifier<double>(0);
  _LandData? _land;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _rotation.value = widget.initialLongitude;
    _LandData.load().then((d) {
      if (mounted) setState(() => _land = d);
    });
    if (widget.animate) _ticker.start();
  }

  @override
  void didUpdateWidget(Globe old) {
    super.didUpdateWidget(old);
    if (widget.animate && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!widget.animate && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    _rotation.value = (_rotation.value + dt * widget.degreesPerSecond) % 360;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _rotation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _GlobePainter(_land, _rotation, widget.tilt),
        size: Size.infinite,
      ),
    );
  }
}

class _GlobePainter extends CustomPainter {
  _GlobePainter(this.land, this.rotation, this.tilt) : super(repaint: rotation);

  final _LandData? land;
  final ValueListenable<double> rotation;
  final double tilt;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2 - 2;
    final c = size.center(Offset.zero);
    final sphere = Rect.fromCircle(center: c, radius: r);

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          c + Offset(-r * .35, -r * .45),
          r * 1.05,
          const [Color(0xFF2B2B2B), Color(0xFF1D1D1D), Color(0xFF101010)],
          const [0, .55, 1],
        ),
    );

    final data = land;
    if (data != null) {
      final path = _landPath(data, c, r);
      canvas.save();
      canvas.clipPath(Path()..addOval(sphere));
      canvas.drawPath(
        path.shift(Offset(r * .006, r * .008)),
        Paint()
          ..color = const Color(0xD9000000)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * .012),
      );
      canvas.drawPath(path, Paint()..color = const Color(0xFF2F2F2E));
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(.6, r * .003)
          ..color = const Color(0x12FFFFFF),
      );
      canvas.restore();
    }

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          c + Offset(-r * .4, -r * .5),
          r * 1.25,
          const [Color(0x12FFFFFF), Color(0x0D000000), Color(0xBF000000)],
          const [0, .5, 1],
        ),
    );
    canvas.drawCircle(
      c,
      r - .5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, r * .004)
        ..color = const Color(0x0FFFFFFF),
    );
  }

  Path _landPath(_LandData data, Offset c, double r) {
    const rad = math.pi / 180;
    final lam = rotation.value * rad;
    final phi = tilt * rad;
    final cl = math.cos(lam), sl = math.sin(lam);
    final cp = math.cos(phi), sp = math.sin(phi);
    final path = Path();

    for (final ring in data.rings) {
      final n = ring.length ~/ 3;
      final xs = Float32List(n), ys = Float32List(n);
      var anyVisible = false;
      for (var i = 0; i < n; i++) {
        final x0 = ring[i * 3], y0 = ring[i * 3 + 1], z = ring[i * 3 + 2];
        final x1 = x0 * cl - y0 * sl;
        final y1 = x0 * sl + y0 * cl;
        final depth = x1 * cp + z * sp;
        final z2 = -x1 * sp + z * cp;
        var sx = y1, sy = z2;
        if (depth < 0) {
          final len = math.sqrt(sx * sx + sy * sy);
          if (len > 0) {
            sx /= len;
            sy /= len;
          }
        } else {
          anyVisible = true;
        }
        xs[i] = c.dx + sx * r;
        ys[i] = c.dy - sy * r;
      }
      if (!anyVisible) continue;
      path.moveTo(xs[0], ys[0]);
      for (var i = 1; i < n; i++) {
        path.lineTo(xs[i], ys[i]);
      }
      path.close();
    }
    return path;
  }

  @override
  bool shouldRepaint(_GlobePainter old) => old.land != land || old.tilt != tilt;
}
