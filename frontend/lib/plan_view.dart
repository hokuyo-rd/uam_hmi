// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
// Shared drawing for the top-down plans (monitor and editor): view transform, grid, rulers, labels.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'palette.dart';

/// Plan view: up on screen is +x (forward), left on screen is +y (left). World units are mm.
class PlanView {
  double cx = 0, cy = 0, scale = 0.08;
  Size size = const Size(600, 500);

  Offset toScreen(Offset w) => Offset(size.width / 2 - (w.dy - cy) * scale, size.height / 2 - (w.dx - cx) * scale);
  Offset toWorld(Offset s) => Offset(cx + (size.height / 2 - s.dy) / scale, cy + (size.width / 2 - s.dx) / scale);

  void pan(Offset screenDelta) {
    cx += screenDelta.dy / scale;
    cy += screenDelta.dx / scale;
  }

  void zoomAt(Offset screen, double factor) {
    final w = toWorld(screen);
    scale = (scale * factor).clamp(0.01, 2.0);
    final n = toWorld(screen);
    cx += w.dx - n.dx;
    cy += w.dy - n.dy;
  }

  void fit(Iterable<Offset> points, {double margin = 0.75}) {
    if (points.isEmpty) return;
    final xs = points.map((p) => p.dx), ys = points.map((p) => p.dy);
    final xmin = xs.reduce(math.min), xmax = xs.reduce(math.max), ymin = ys.reduce(math.min), ymax = ys.reduce(math.max);
    cx = (xmin + xmax) / 2;
    cy = (ymin + ymax) / 2;
    scale = margin * math.min(size.height / math.max(xmax - xmin, 500), size.width / math.max(ymax - ymin, 500));
  }

  /// About 5% per mouse-wheel notch.
  static double wheelFactor(double deltaY) => math.exp(-deltaY * 0.0005);

  double gridStep(double px) {
    final mm = px / scale, p = math.pow(10, (math.log(mm) / math.ln10).floor()).toDouble();
    for (final m in const [1, 2, 5, 10]) {
      if (p * m >= mm) return p * m;
    }
    return p * 10;
  }
}

void drawLabel(Canvas c, String text, Offset at, {Color color = mutedColor, double size = 12, bool bold = false, TextAlign align = TextAlign.left}) {
  TextPainter build(TextStyle s) => TextPainter(text: TextSpan(text: text, style: s), textDirection: TextDirection.ltr)..layout();
  final base = TextStyle(fontFamily: 'NotoSansJP', fontSize: size, fontWeight: bold ? FontWeight.w700 : FontWeight.w400);
  final fg = build(base.copyWith(color: color));
  final halo = build(base.copyWith(foreground: Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..color = plotBg));
  final dx = switch (align) { TextAlign.center => -fg.width / 2, TextAlign.right => -fg.width, _ => 0.0 };
  final p = at + Offset(dx, -fg.height * 0.8);
  halo.paint(c, p);
  fg.paint(c, p);
}

String _dist(double v, double step) => step >= 1000 ? '${(v.abs() / 1000).toStringAsFixed(v.abs() % 1000 == 0 ? 0 : 1)} m' : '${v.abs().round()} mm';

/// Grid lines; returns the step so callers can print the scale.
double drawGrid(Canvas c, PlanView v) {
  final s = v.size, step = v.gridStep(70);
  final a = v.toWorld(Offset(s.width, s.height)), b = v.toWorld(Offset.zero);
  final thin = Paint()..color = gridColor, strong = Paint()..color = gridStrong;
  for (var x = (a.dx / step).floor() * step; x <= b.dx; x += step) {
    final y = v.toScreen(Offset(x, 0)).dy;
    c.drawLine(Offset(0, y), Offset(s.width, y), x == 0 ? strong : thin);
  }
  for (var y = (a.dy / step).floor() * step; y <= b.dy; y += step) {
    final x = v.toScreen(Offset(0, y)).dx;
    c.drawLine(Offset(x, 0), Offset(x, s.height), y == 0 ? strong : thin);
  }
  return step;
}

void drawRulers(Canvas c, PlanView v, double step) {
  final s = v.size;
  final a = v.toWorld(Offset(s.width, s.height)), b = v.toWorld(Offset.zero);
  for (var x = (a.dx / step).floor() * step; x <= b.dx; x += step) {
    final y = v.toScreen(Offset(x, 0)).dy;
    if (x != 0 && y > 24 && y < s.height - 30) drawLabel(c, '${x > 0 ? '前' : '後'} ${_dist(x, step)}', Offset(6, y + 4), size: 11);
  }
  for (var y = (a.dy / step).floor() * step; y <= b.dy; y += step) {
    final x = v.toScreen(Offset(0, y)).dx;
    if (y != 0 && x > 60 && x < s.width - 64) drawLabel(c, '${y > 0 ? '左' : '右'} ${_dist(y, step)}', Offset(x, 14), size: 11, align: TextAlign.center);
  }
  drawLabel(c, '1 マス = ${step >= 1000 ? '${step / 1000} m' : '${step.round()} mm'}', Offset(10, s.height - 10));
}

void drawDirections(Canvas c, Size s) {
  drawLabel(c, '▲ 前方', Offset(s.width / 2, 34), color: inkColor, bold: true, align: TextAlign.center);
  drawLabel(c, '◀ 左', Offset(66, s.height / 2), color: inkColor, bold: true);
  drawLabel(c, '右 ▶', Offset(s.width - 66, s.height / 2), color: inkColor, bold: true, align: TextAlign.right);
}

Path polygonPath(PlanView v, Iterable<Offset> worldPts) {
  final path = Path();
  var first = true;
  for (final p in worldPts) {
    final s = v.toScreen(p);
    first ? path.moveTo(s.dx, s.dy) : path.lineTo(s.dx, s.dy);
    first = false;
  }
  return path..close();
}

/// The zoom buttons shown on both plans.
class ZoomButtons extends StatelessWidget {
  const ZoomButtons({super.key, required this.onZoom, required this.onFit});
  final void Function(double factor) onZoom;
  final VoidCallback onFit;

  @override
  Widget build(BuildContext context) {
    Widget b(String label, String tip, VoidCallback fn) => Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Tooltip(
            message: tip,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(52, 44), padding: EdgeInsets.zero, backgroundColor: Colors.white),
              onPressed: fn,
              child: Text(label),
            ),
          ),
        );
    return Column(children: [b('＋', '拡大', () => onZoom(1.3)), b('−', '縮小', () => onZoom(1 / 1.3)), b('全体', '全体が入るように表示', onFit)]);
  }
}
