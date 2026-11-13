// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
// The editable plan of one scanner's zones (sensor frame), with live scan points and the
// robot outline as seen from that scanner.
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_model.dart';
import 'editor_model.dart';
import 'geometry.dart';
import 'palette.dart';
import 'plan_view.dart';
import 'view2d.dart' show paintScanPoints, scanPoints;

/// The plan of one scanner's zones, editable by touch, mouse and keyboard.
class ZoneCanvas extends StatefulWidget {
  const ZoneCanvas({super.key, required this.ed, required this.view, required this.onFit});
  final EditorModel ed;
  final PlanView view;
  final VoidCallback onFit;

  @override
  State<ZoneCanvas> createState() => _ZoneCanvasState();
}

class _ZoneCanvasState extends State<ZoneCanvas> {
  final focus = FocusNode();
  int dragVertex = -1;
  bool moved = false;
  String readout = '図の上にカーソルを置くと座標を表示します';

  EditorModel get ed => widget.ed;
  PlanView get view => widget.view;

  int _hitVertex(Offset s) {
    final pts = ed.zonePts;
    if (pts == null) return -1;
    var best = -1;
    var bestD = 18.0; // generous for touch
    for (var i = 0; i < pts.length; i++) {
      final d = (view.toScreen(pts[i]) - s).distance;
      if (d < bestD) {
        bestD = d;
        best = i;
      }
    }
    return best;
  }

  int _hitEdge(Offset s) {
    final pts = ed.zonePts;
    if (pts == null || pts.length < 2) return -1;
    var best = -1;
    var bestD = 14.0;
    for (var i = 0; i < pts.length; i++) {
      final a = view.toScreen(pts[i]), b = view.toScreen(pts[(i + 1) % pts.length]), ab = b - a;
      final l2 = ab.distanceSquared;
      final t = l2 == 0 ? 0.0 : (((s - a).dx * ab.dx + (s - a).dy * ab.dy) / l2).clamp(0.0, 1.0);
      final d = (a + ab * t - s).distance;
      if (d < bestD) {
        bestD = d;
        best = i;
      }
    }
    return best;
  }

  void _hover(Offset s) {
    final w = view.toWorld(s), d = w.distance, ang = math.atan2(w.dy, w.dx) * 180 / math.pi;
    setState(() => readout =
        '${w.dx >= 0 ? '前方' : '後方'} ${w.dx.abs().round()} mm／${w.dy >= 0 ? '左' : '右'} ${w.dy.abs().round()} mm（距離 ${d.round()} mm、${ang >= 0 ? '左' : '右'} ${ang.abs().toStringAsFixed(1)}°）');
  }

  @override
  Widget build(BuildContext context) {
    final app = ed.app;
    return LayoutBuilder(builder: (context, c) {
      view.size = c.biggest;
      return Stack(children: [
        Positioned.fill(
          child: Focus(
            focusNode: focus,
            onKeyEvent: (_, e) {
              if (e is KeyDownEvent && (e.logicalKey == LogicalKeyboardKey.delete || e.logicalKey == LogicalKeyboardKey.backspace)) {
                if (!ed.deleteVertex()) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ゾーンには 3 個以上の頂点が必要です')));
                return KeyEventResult.handled;
              }
              return KeyEventResult.ignored;
            },
            child: MouseRegion(
              onHover: (e) => _hover(e.localPosition),
              child: Listener(
                onPointerDown: (e) {
                  focus.requestFocus();
                  dragVertex = _hitVertex(e.localPosition);
                  moved = false;
                  if (dragVertex >= 0) ed.selectVertex(dragVertex);
                },
                onPointerSignal: (e) {
                  if (e is PointerScrollEvent) setState(() => view.zoomAt(e.localPosition, PlanView.wheelFactor(e.scrollDelta.dy)));
                },
                child: GestureDetector(
                  onDoubleTapDown: (d) {
                    final edge = _hitEdge(d.localPosition);
                    if (edge >= 0) ed.insertVertex(edge, view.toWorld(d.localPosition));
                  },
                  onScaleUpdate: (d) {
                    if (d.pointerCount >= 2) {
                      setState(() {
                        view.pan(d.focalPointDelta);
                        view.zoomAt(d.localFocalPoint, math.pow(d.scale, 0.08).toDouble());
                      });
                    } else if (dragVertex >= 0) {
                      moved = true;
                      ed.moveVertex(dragVertex, view.toWorld(d.localFocalPoint));
                      _hover(d.localFocalPoint);
                    } else {
                      setState(() => view.pan(d.focalPointDelta));
                    }
                  },
                  onScaleEnd: (_) {
                    if (dragVertex >= 0 && moved) ed.commit();
                    dragVertex = -1;
                  },
                  child: CustomPaint(painter: _EditorPainter(ed, view, app), size: Size.infinite),
                ),
              ),
            ),
          ),
        ),
        Positioned(right: 10, top: 24, child: ZoomButtons(onZoom: (f) => setState(() => view.zoomAt(view.size.center(Offset.zero), f)), onFit: widget.onFit)),
        Positioned(
          right: 10,
          bottom: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: Colors.white, border: Border.all(color: borderColor), borderRadius: BorderRadius.circular(4)),
            child: Text(readout, style: const TextStyle(fontSize: 12)),
          ),
        ),
      ]);
    });
  }
}

class _EditorPainter extends CustomPainter {
  _EditorPainter(this.ed, this.v, this.app) : super(repaint: Listenable.merge([ed, app.frameTick]));
  final EditorModel ed;
  final PlanView v;
  final AppModel app;

  @override
  void paint(Canvas c, Size size) {
    c.clipRect(Offset.zero & size);
    c.drawRect(Offset.zero & size, Paint()..color = plotBg);
    v.size = size;
    final step = drawGrid(c, v);
    const fov = 135 * math.pi / 180;
    final o = v.toScreen(Offset.zero), far = (size.longestSide * 2) / v.scale;

    // blind sector behind the scanner
    c.drawPath(
        polygonPath(v, [Offset.zero, Offset(far * math.cos(fov), far * math.sin(fov)), Offset(-far, 0), Offset(far * math.cos(-fov), far * math.sin(-fov))]),
        Paint()..color = blindSectorColor.withValues(alpha: 0.8));
    // range rings
    final lim = limits[ed.model] ?? limits['UAM-05LPA']!;
    final ringLabels = <(Offset, String)>[];
    for (final (r, label) in [(5000.0, '防護の上限 5 m'), (lim.warn.toDouble(), '警告の上限 ${lim.warn ~/ 1000} m')]) {
      final path = Path();
      for (var a = -135; a <= 135; a++) {
        final p = v.toScreen(Offset(r * math.cos(a * math.pi / 180), r * math.sin(a * math.pi / 180)));
        a == -135 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      c.drawPath(path, Paint()
        ..color = gridStrong
        ..style = PaintingStyle.stroke);
      ringLabels.add((v.toScreen(Offset(r, 0)) + const Offset(4, -4), label));
    }

    // robot outline, seen from this scanner
    final sc = app.scanner;
    if (sc != null && app.config.robot.footprint.isNotEmpty) {
      final path = polygonPath(v, app.config.robot.footprint.map((p) => toSensor(sc.mount, Offset(p.x, p.y))));
      c.drawPath(path, Paint()..color = footprintFill.withValues(alpha: 0.7));
      c.drawPath(path, Paint()
        ..color = mutedColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5);
    }

    final a = ed.area;
    if (a != null) {
      for (final k in [...allKinds.where((k) => k != ed.selZone), ed.selZone]) {
        final z = a.zones[k];
        if (z == null || z.length < 2) continue;
        final sel = k == ed.selZone;
        if (!sel && !ed.showOthers) continue;
        final col = kindColors[k] ?? Colors.grey, path = polygonPath(v, z);
        c.drawPath(path, Paint()..color = col.withValues(alpha: sel ? 0.22 : 0.08));
        c.drawPath(path, Paint()
          ..color = col.withValues(alpha: sel ? 1 : 0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = sel ? 2.5 : 1.2);
      }
    }

    final f = sc == null ? null : app.frames[sc.id];
    if (ed.showScan && f != null && f.distances.isNotEmpty) paintScanPoints(c, scanPoints(f, v.toScreen));

    final pts = ed.zonePts;
    if (pts != null) {
      final col = kindColors[ed.selZone] ?? Colors.grey;
      for (var i = 0; i < pts.length; i++) {
        final p = v.toScreen(pts[i]), sel = i == ed.selVertex;
        c.drawCircle(p, sel ? 8 : 6, Paint()..color = sel ? accentColor : Colors.white);
        c.drawCircle(p, sel ? 8 : 6, Paint()
          ..color = col
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
      }
    }

    // scanner body (80 mm square) and front tick
    final half = math.max(40 * v.scale, 5.0);
    c.drawRect(Rect.fromCenter(center: o, width: half * 2, height: half * 2), Paint()..color = inkColor);
    c.drawLine(o, o - Offset(0, math.max(half + 10, 18)), Paint()
      ..color = inkColor
      ..strokeWidth = 2);

    drawRulers(c, v, step);
    for (final (p, t) in ringLabels) {
      drawLabel(c, t, p);
    }
    drawLabel(c, 'スキャナ', o + Offset(half + 6, 4), color: inkColor);
    drawLabel(c, '死角（後方 90°）', o + Offset(0, half + 40), align: TextAlign.center);
    drawDirections(c, size);
    if (pts != null && ed.selVertex >= 0 && ed.selVertex < pts.length) {
      final w = pts[ed.selVertex], s = v.toScreen(w), flip = s.dx > size.width - 260;
      drawLabel(c, '頂点 ${ed.selVertex + 1}：前方 ${r1(w.dx)} mm／${w.dy >= 0 ? '左' : '右'} ${r1(w.dy.abs())} mm', s + Offset(flip ? -12 : 12, -12),
          color: inkColor, bold: true, align: flip ? TextAlign.right : TextAlign.left);
    }
  }

  @override
  bool shouldRepaint(_EditorPainter o) => true;
}
