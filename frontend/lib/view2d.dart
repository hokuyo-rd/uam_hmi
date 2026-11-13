// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show PointMode;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'app_model.dart';
import 'geometry.dart';
import 'gen/uam/v1/uam.pb.dart' as pb;
import 'palette.dart';
import 'plan_view.dart';

/// Scan points of one scanner as screen points, split into plain / warning hit / protection hit.
/// project maps a sensor-frame point to the screen, or returns null to skip it.
List<Float32List> scanPoints(pb.ScanFrame f, Offset? Function(Offset sensorPt) project) {
  final kind = Uint8List(steps);
  for (final r in f.warningHits) {
    for (var i = r.start; i <= r.end && i < steps; i++) {
      kind[i] = 1;
    }
  }
  for (final r in f.protectionHits) {
    for (var i = r.start; i <= r.end && i < steps; i++) {
      kind[i] = 2;
    }
  }
  final lists = [Float32List(steps * 2), Float32List(steps * 2), Float32List(steps * 2)];
  final n = [0, 0, 0];
  final count = math.min(steps, f.distances.length);
  for (var i = 0; i < count; i++) {
    final d = f.distances[i];
    if (d <= 0 || d >= specialMin) continue;
    final p = project(stepPoint(i, d));
    if (p == null) continue;
    final k = kind[i];
    lists[k][n[k]++] = p.dx;
    lists[k][n[k]++] = p.dy;
  }
  return [for (var k = 0; k < 3; k++) Float32List.sublistView(lists[k], 0, n[k])];
}

void paintScanPoints(Canvas c, List<Float32List> pts) {
  const colors = [mutedColor, warningColor, protectionColor];
  const widths = [2.5, 4.5, 4.5];
  for (var k = 0; k < 3; k++) {
    c.drawRawPoints(PointMode.points, pts[k], Paint()
      ..color = colors[k]
      ..strokeWidth = widths[k]
      ..strokeCap = StrokeCap.round);
  }
}

/// Scan points and zones of every scanner, in the robot frame.
class View2D extends StatefulWidget {
  const View2D({super.key, required this.model});
  final AppModel model;

  @override
  State<View2D> createState() => _View2DState();
}

class _View2DState extends State<View2D> {
  final view = PlanView();
  bool fitted = false;

  void fit() {
    final m = widget.model;
    final pts = <Offset>[for (final p in m.config.robot.footprint) Offset(p.x, p.y)];
    for (final s in m.config.scanners) {
      for (final a in m.areas[s.id]?.areas ?? const <pb.Area>[]) {
        for (final z in a.zones) {
          pts.addAll(z.points.map((p) => toRobot(s.mount, Offset(p.x, p.y))));
        }
      }
    }
    pts.addAll(const [Offset(1000, 600), Offset(-1000, -600)]);
    view.fit(pts);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      view.size = c.biggest;
      if (!fitted && widget.model.loaded) {
        fit();
        fitted = true;
      }
      return Stack(children: [
        Positioned.fill(
          child: Listener(
            onPointerSignal: (e) {
              if (e is PointerScrollEvent) setState(() => view.zoomAt(e.localPosition, PlanView.wheelFactor(e.scrollDelta.dy)));
            },
            child: GestureDetector(
              onScaleUpdate: (d) => setState(() {
                view.pan(d.focalPointDelta);
                if (d.pointerCount >= 2) view.zoomAt(d.localFocalPoint, math.pow(d.scale, 0.08).toDouble());
              }),
              child: CustomPaint(painter: _Painter(widget.model, view), size: Size.infinite),
            ),
          ),
        ),
        Positioned(
          right: 10,
          top: 24,
          child: ZoomButtons(onZoom: (f) => setState(() => view.zoomAt(view.size.center(Offset.zero), f)), onFit: () => setState(fit)),
        ),
      ]);
    });
  }
}

class _Painter extends CustomPainter {
  _Painter(this.m, this.v) : super(repaint: m.frameTick);
  final AppModel m;
  final PlanView v;

  @override
  void paint(Canvas c, Size size) {
    c.clipRect(Offset.zero & size);
    c.drawRect(Offset.zero & size, Paint()..color = plotBg);
    v.size = size;
    final step = drawGrid(c, v);

    for (final s in m.config.scanners) {
      final area = findArea(m.areas[s.id], m.frames[s.id]?.areaNumber ?? 0);
      if (area == null) continue;
      for (final z in zonesForDrawing(area)) {
        final col = kindColors[z.kind] ?? Colors.grey, prot = z.kind.startsWith('p');
        final path = polygonPath(v, z.points.map((p) => toRobot(s.mount, Offset(p.x, p.y))));
        c.drawPath(path, Paint()..color = col.withValues(alpha: prot ? 0.20 : 0.09));
        c.drawPath(path, Paint()
          ..color = col
          ..style = PaintingStyle.stroke
          ..strokeWidth = prot ? 2 : 1.4);
      }
    }

    if (m.config.robot.footprint.isNotEmpty) {
      final path = polygonPath(v, m.config.robot.footprint.map((p) => Offset(p.x, p.y)));
      c.drawPath(path, Paint()..color = footprintFill);
      c.drawPath(path, Paint()
        ..color = mutedColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2);
      drawLabel(c, m.config.robot.name, v.toScreen(Offset.zero), color: inkColor, align: TextAlign.center);
    }

    for (final s in m.config.scanners) {
      final f = m.frames[s.id];
      if (f != null && f.distances.isNotEmpty) paintScanPoints(c, scanPoints(f, (p) => v.toScreen(toRobot(s.mount, p))));
      final mk = v.toScreen(Offset(s.mount.x, s.mount.y));
      c.drawCircle(mk, 8, Paint()..color = stateColor(m.stateOf(s.id)));
      c.drawCircle(mk, 8, Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2);
      drawLabel(c, s.name, mk + const Offset(12, 4), color: inkColor);
    }

    drawRulers(c, v, step);
    drawDirections(c, size);
  }

  @override
  bool shouldRepaint(_Painter o) => true;
}
