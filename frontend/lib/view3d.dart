// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'app_model.dart';
import 'geometry.dart';
import 'gen/uam/v1/uam.pb.dart' as pb;
import 'palette.dart';
import 'plan_view.dart';
import 'view2d.dart' show paintScanPoints, scanPoints;

class V3 {
  const V3(this.x, this.y, this.z);
  final double x, y, z;
  V3 operator +(V3 o) => V3(x + o.x, y + o.y, z + o.z);
  V3 operator -(V3 o) => V3(x - o.x, y - o.y, z - o.z);
  V3 operator *(double k) => V3(x * k, y * k, z * k);
  double dot(V3 o) => x * o.x + y * o.y + z * o.z;
  V3 cross(V3 o) => V3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
  double get length => math.sqrt(dot(this));
  V3 get unit => this * (1 / length);
}

/// Triangles in the robot frame: 9 coordinates and one ARGB colour each. Solid triangles are
/// shaded and back-face culled; others (zone curtains) are translucent and drawn both ways.
class TriangleSoup {
  final _pos = <double>[];
  final _color = <int>[];
  final _solid = <bool>[];

  int get length => _color.length;

  static const _light = V3(-0.35, 0.3, 0.88);

  void add(V3 a, V3 b, V3 c, Color color, {bool solid = true}) {
    _pos.addAll([a.x, a.y, a.z, b.x, b.y, b.z, c.x, c.y, c.z]);
    var col = color;
    if (solid) {
      final n = (b - a).cross(c - a);
      final len = n.length;
      final shade = len < 1e-9 ? 0.8 : 0.62 + 0.38 * math.max(0.0, n.dot(_light) / len);
      col = Color.lerp(Colors.black, color, shade)!;
    }
    _color.add(col.toARGB32());
    _solid.add(solid);
  }

  /// A convex or star-shaped polygon, as a fan.
  void addPolygon(List<V3> pts, Color color, {bool solid = true}) {
    for (var i = 1; i + 1 < pts.length; i++) {
      add(pts[0], pts[i], pts[i + 1], color, solid: solid);
    }
  }

  /// A STEP mesh placed with t.
  void addMesh(ModelMesh mesh, PoseTransform t) {
    final p = mesh.positions, c = mesh.colors;
    for (var i = 0; i < mesh.triangles; i++) {
      final v = <V3>[];
      for (var k = 0; k < 3; k++) {
        final o = i * 9 + k * 3;
        final (x, y, z) = t.apply(p[o], p[o + 1], p[o + 2]);
        v.add(V3(x, y, z));
      }
      add(v[0], v[1], v[2], Color.fromARGB(255, c[i * 3], c[i * 3 + 1], c[i * 3 + 2]));
    }
  }

  /// Projects, culls and sorts back to front into one draw call.
  ui.Vertices? project(Camera cam) {
    final n = length;
    if (n == 0) return null;
    final sx = Float64List(n * 3), sy = Float64List(n * 3), depth = Float64List(n);
    final order = <int>[];
    final ex = cam.eye.x, ey = cam.eye.y, ez = cam.eye.z;
    final r = cam.r, u = cam.u, f = cam.f, w2 = cam.size.width / 2, h2 = cam.size.height / 2, focal = cam.focal;
    for (var i = 0; i < n; i++) {
      var visible = true, d = 0.0;
      for (var k = 0; k < 3; k++) {
        final o = i * 9 + k * 3;
        final vx = _pos[o] - ex, vy = _pos[o + 1] - ey, vz = _pos[o + 2] - ez;
        final z = vx * f.x + vy * f.y + vz * f.z;
        if (z < 100) {
          visible = false;
          break;
        }
        sx[i * 3 + k] = w2 + focal * (vx * r.x + vy * r.y + vz * r.z) / z;
        sy[i * 3 + k] = h2 - focal * (vx * u.x + vy * u.y + vz * u.z) / z;
        d += z;
      }
      if (!visible) continue;
      if (_solid[i]) {
        // counter-clockwise in the world = front face; screen y points down, so the sign flips
        final cross = (sx[i * 3 + 1] - sx[i * 3]) * (sy[i * 3 + 2] - sy[i * 3]) - (sy[i * 3 + 1] - sy[i * 3]) * (sx[i * 3 + 2] - sx[i * 3]);
        if (cross >= 0) continue;
      }
      depth[i] = d;
      order.add(i);
    }
    order.sort((a, b) => depth[b].compareTo(depth[a]));
    final pos = Float32List(order.length * 6), colors = Int32List(order.length * 3);
    for (var j = 0; j < order.length; j++) {
      final i = order[j];
      for (var k = 0; k < 3; k++) {
        pos[j * 6 + k * 2] = sx[i * 3 + k];
        pos[j * 6 + k * 2 + 1] = sy[i * 3 + k];
        colors[j * 3 + k] = _color[i];
      }
    }
    return ui.Vertices.raw(ui.VertexMode.triangles, pos, colors: colors);
  }
}

/// Placeholder robot from simple solids, used until a STEP model is loaded: footprint-shaped
/// base, column and arm.
void addPlaceholderRobot(TriangleSoup out, pb.Robot robot) {
  const body = Color(0xFFE6E8EC), dark = Color(0xFF59616C), arm = Color(0xFFF2F3F5);
  final fp = [for (final p in robot.footprint) Offset(p.x, p.y)];
  const baseH = 350.0;
  if (fp.length >= 3) {
    var area = 0.0;
    for (var i = 0; i < fp.length; i++) {
      final a = fp[i], b = fp[(i + 1) % fp.length];
      area += a.dx * b.dy - b.dx * a.dy;
    }
    final ccw = area > 0 ? fp : fp.reversed.toList();
    out.addPolygon([for (final p in ccw) V3(p.dx, p.dy, baseH)], body);
    for (var i = 0; i < ccw.length; i++) {
      final a = ccw[i], b = ccw[(i + 1) % ccw.length];
      out.addPolygon([V3(a.dx, a.dy, 0), V3(b.dx, b.dy, 0), V3(b.dx, b.dy, baseH), V3(a.dx, a.dy, baseH)], body);
    }
  }
  final h = robot.heightMm > 0 ? robot.heightMm / 1500 : 1.0;
  final shoulder = V3(0, 0, 1050 * h), elbow = V3(320, -240, 1480 * h), wrist = V3(720, -120, 1290 * h);
  beam(out, const V3(0, 0, baseH), shoulder, 150, body);
  beam(out, shoulder, elbow, 72, arm);
  beam(out, elbow, wrist, 60, arm);
  beam(out, wrist, wrist - V3(0, 0, 180 * h), 80, dark);
}

/// Ten-sided prism from a to b.
void beam(TriangleSoup out, V3 a, V3 b, double r, Color color) {
  final axis = (b - a).unit;
  final up = axis.z.abs() > 0.9 ? const V3(1, 0, 0) : const V3(0, 0, 1);
  final u = axis.cross(up).unit, w = axis.cross(u);
  const n = 10;
  V3 rim(V3 c, int i) {
    final t = 2 * math.pi * i / n;
    return c + u * (r * math.cos(t)) + w * (r * math.sin(t));
  }

  for (var i = 0; i < n; i++) {
    out.addPolygon([rim(a, i), rim(a, i + 1), rim(b, i + 1), rim(b, i)], color);
  }
  out.addPolygon([for (var i = 0; i < n; i++) rim(b, i)], color);
  out.addPolygon([for (var i = n - 1; i >= 0; i--) rim(a, i)], color);
}

/// Robot and scanners: everything that only changes with the configuration or a model.
TriangleSoup buildStaticScene(AppModel m) {
  final out = TriangleSoup();
  final robotMesh = m.meshes['robot'];
  if (robotMesh != null) {
    out.addMesh(robotMesh, PoseTransform(m.config.robot.model.pose));
  } else {
    addPlaceholderRobot(out, m.config.robot);
  }
  final scannerMesh = m.meshes['scanner'];
  for (final s in m.config.scanners) {
    if (scannerMesh != null) {
      out.addMesh(scannerMesh, PoseTransform(m.config.scannerModel.pose).then(PoseTransform.mount(s.mount)));
    } else {
      beam(out, V3(s.mount.x, s.mount.y, s.mount.z - 60), V3(s.mount.x, s.mount.y, s.mount.z + 60), 60, const Color(0xFF3A414B));
    }
  }
  return out;
}

class Camera {
  double az = 205 * math.pi / 180, el = 32 * math.pi / 180, dist = 11000;
  final target = const V3(0, 0, 500);
  V3 eye = const V3(0, 0, 0), r = const V3(1, 0, 0), u = const V3(0, 0, 1), f = const V3(0, 1, 0);
  double focal = 900;
  Size size = Size.zero;

  void update(Size s) {
    size = s;
    focal = 0.95 * math.min(s.width, s.height);
    eye = target + V3(math.cos(el) * math.cos(az), math.cos(el) * math.sin(az), math.sin(el)) * dist;
    f = (target - eye).unit;
    r = f.cross(const V3(0, 0, 1)).unit;
    u = r.cross(f);
  }

  String get key => '$az/$el/$dist/${size.width}x${size.height}';

  /// Screen position, or null when behind the camera.
  Offset? project(V3 p) {
    final v = p - eye, z = v.dot(f);
    if (z < 100) return null;
    return Offset(size.width / 2 + focal * v.dot(r) / z, size.height / 2 - focal * v.dot(u) / z);
  }
}

/// Perspective view without a 3D engine (runs offline in any browser): triangles sorted back
/// to front. Zones are shown on the floor with a curtain up to the scanner's height.
class View3D extends StatefulWidget {
  const View3D({super.key, required this.model});
  final AppModel model;

  @override
  State<View3D> createState() => _View3DState();
}

class _View3DState extends State<View3D> {
  final cam = Camera();
  final cache = _SceneCache();
  double _lastScale = 1;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerSignal: (e) {
        if (e is PointerScrollEvent) setState(() => cam.dist = (cam.dist / PlanView.wheelFactor(e.scrollDelta.dy)).clamp(1000.0, 40000.0));
      },
      child: GestureDetector(
        onScaleStart: (_) => _lastScale = 1,
        onScaleUpdate: (d) => setState(() {
          if (d.pointerCount >= 2) {
            cam.dist = (cam.dist * _lastScale / d.scale).clamp(1000.0, 40000.0);
            _lastScale = d.scale;
          } else {
            cam.az -= d.focalPointDelta.dx * 0.008;
            cam.el = (cam.el + d.focalPointDelta.dy * 0.006).clamp(0.08, 1.5);
          }
        }),
        child: CustomPaint(painter: _Painter(widget.model, cam, cache), size: Size.infinite),
      ),
    );
  }
}

/// The static scene and its sorted draw call, rebuilt only when the scene or the camera changes.
class _SceneCache {
  int? revision;
  TriangleSoup? scene;
  String? cameraKey;
  ui.Vertices? vertices;

  ui.Vertices? get(AppModel m, Camera cam) {
    if (revision != m.sceneRevision || scene == null) {
      revision = m.sceneRevision;
      scene = buildStaticScene(m);
      cameraKey = null;
    }
    if (cameraKey != cam.key) {
      cameraKey = cam.key;
      vertices = scene!.project(cam);
    }
    return vertices;
  }
}

class _Painter extends CustomPainter {
  _Painter(this.m, this.cam, this.cache) : super(repaint: m.frameTick);
  final AppModel m;
  final Camera cam;
  final _SceneCache cache;

  @override
  void paint(Canvas c, Size size) {
    c.clipRect(Offset.zero & size);
    c.drawRect(Offset.zero & size, Paint()..color = plotBg);
    cam.update(size);
    _floorGrid(c);

    // zones on the floor, under everything else
    final curtains = TriangleSoup();
    final lines = <(List<Offset?>, Color, double)>[];
    for (final s in m.config.scanners) {
      final area = findArea(m.areas[s.id], m.frames[s.id]?.areaNumber ?? 0);
      if (area == null) continue;
      final z0 = s.mount.z;
      for (final z in zonesForDrawing(area)) {
        final prot = z.kind.startsWith('p'), col = kindColors[z.kind] ?? Colors.grey;
        final pts = [for (final p in z.points) toRobot(s.mount, Offset(p.x, p.y))];
        _fill(c, [for (final p in pts) V3(p.dx, p.dy, 1)], col.withValues(alpha: prot ? 0.24 : 0.10));
        final top = <Offset?>[];
        for (var i = 0; i < pts.length; i++) {
          final a = pts[i], b = pts[(i + 1) % pts.length];
          curtains.addPolygon([V3(a.dx, a.dy, 0), V3(b.dx, b.dy, 0), V3(b.dx, b.dy, z0), V3(a.dx, a.dy, z0)],
              col.withValues(alpha: prot ? 0.20 : 0.08), solid: false);
          top.add(cam.project(V3(a.dx, a.dy, z0)));
        }
        if (top.isNotEmpty) top.add(top.first);
        lines.add((top, col, prot ? 2.0 : 1.2));
      }
    }

    final scene = cache.get(m, cam);
    if (scene != null) c.drawVertices(scene, BlendMode.dst, Paint());
    final translucent = curtains.project(cam);
    if (translucent != null) c.drawVertices(translucent, BlendMode.dst, Paint());

    for (final (pts, col, w) in lines) {
      final path = Path();
      var pen = false;
      for (final p in pts) {
        if (p == null) {
          pen = false;
          continue;
        }
        pen ? path.lineTo(p.dx, p.dy) : path.moveTo(p.dx, p.dy);
        pen = true;
      }
      c.drawPath(path, Paint()
        ..color = col
        ..style = PaintingStyle.stroke
        ..strokeWidth = w);
    }

    for (final s in m.config.scanners) {
      final f = m.frames[s.id];
      if (f != null && f.distances.isNotEmpty) {
        paintScanPoints(c, scanPoints(f, (p) {
          final w = toRobot(s.mount, p);
          return cam.project(V3(w.dx, w.dy, s.mount.z));
        }));
      }
      final p = cam.project(V3(s.mount.x, s.mount.y, s.mount.z + 160));
      if (p != null) {
        c.drawCircle(p + const Offset(0, -6), 6, Paint()..color = stateColor(m.stateOf(s.id)));
        drawLabel(c, s.name, p + const Offset(10, 0), color: inkColor);
      }
    }
    drawLabel(c, 'ドラッグで回転、ホイール／ピンチで拡大・縮小', Offset(10, size.height - 10));
    if (!m.meshes.containsKey('robot')) drawLabel(c, 'ロボットは仮の形状です（機器設定で STEP を読み込めます）', Offset(size.width - 10, size.height - 10), align: TextAlign.right);
  }

  void _floorGrid(Canvas c) {
    final paint = Paint()..color = gridColor;
    const span = 8000.0;
    for (var v = -span; v <= span; v += 1000) {
      for (final (a, b) in [(V3(v, -span, 0), V3(v, span, 0)), (V3(-span, v, 0), V3(span, v, 0))]) {
        final p = cam.project(a), q = cam.project(b);
        if (p != null && q != null) c.drawLine(p, q, paint);
      }
    }
    final o = cam.project(const V3(0, 0, 0)), x = cam.project(const V3(2400, 0, 0));
    if (o != null && x != null) {
      c.drawLine(o, x, Paint()
        ..color = gridStrong
        ..strokeWidth = 2);
      drawLabel(c, '前方', x, color: inkColor, bold: true, align: TextAlign.center);
    }
  }

  void _fill(Canvas c, List<V3> pts, Color color) {
    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final p = cam.project(pts[i]);
      if (p == null) return;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    c.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Painter o) => true;
}
