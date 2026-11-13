// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
// Frames, all in mm: sensor frame (origin at the optical centre, x forward, y left, z up) and
// robot frame (x forward, y left, z up, floor at z = 0).
import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'gen/uam/v1/uam.pb.dart' as pb;

const int steps = 1081;
const double stepRad = 0.25 * math.pi / 180;
const int specialMin = 0xFFFC; // 0xFFFC..0xFFFF are sentinels, not distances

/// Sensor coordinates of step i at distance d: step i looks at (i - 540) * 0.25 deg.
Offset stepPoint(int i, num d) {
  final a = (i - 540) * stepRad;
  return Offset(d * math.cos(a), d * math.sin(a));
}

/// Sensor frame -> robot frame.
Offset toRobot(pb.Mount m, Offset p) {
  final a = m.yawDeg * math.pi / 180, c = math.cos(a), s = math.sin(a);
  return Offset(m.x + c * p.dx - s * p.dy, m.y + s * p.dx + c * p.dy);
}

/// Robot frame -> sensor frame.
Offset toSensor(pb.Mount m, Offset p) {
  final a = m.yawDeg * math.pi / 180, c = math.cos(a), s = math.sin(a), x = p.dx - m.x, y = p.dy - m.y;
  return Offset(c * x + s * y, -s * x + c * y);
}

/// p' = R(roll, pitch, yaw) * (p * scale) + t, for a model pose.
class PoseTransform {
  PoseTransform(pb.ModelPose p) {
    final r = p.rollDeg * math.pi / 180, pi = p.pitchDeg * math.pi / 180, y = p.yawDeg * math.pi / 180;
    final cr = math.cos(r), sr = math.sin(r), cp = math.cos(pi), sp = math.sin(pi), cy = math.cos(y), sy = math.sin(y);
    final s = p.scale == 0 ? 1.0 : p.scale;
    // R = Rz(yaw) * Ry(pitch) * Rx(roll), scaled
    m = [
      cy * cp * s, (cy * sp * sr - sy * cr) * s, (cy * sp * cr + sy * sr) * s,
      sy * cp * s, (sy * sp * sr + cy * cr) * s, (sy * sp * cr - cy * sr) * s,
      -sp * s, cp * sr * s, cp * cr * s,
    ];
    t = [p.x, p.y, p.z];
  }

  /// Rotation about z and a translation: a scanner's mount in the robot frame.
  PoseTransform.mount(pb.Mount mount) : this(pb.ModelPose(x: mount.x, y: mount.y, z: mount.z, yawDeg: mount.yawDeg, scale: 1));

  late final List<double> m, t;

  /// This transform followed by outer.
  PoseTransform then(PoseTransform outer) {
    final r = PoseTransform(pb.ModelPose(scale: 1));
    final a = outer.m, b = m;
    for (var i = 0; i < 3; i++) {
      for (var j = 0; j < 3; j++) {
        r.m[i * 3 + j] = a[i * 3] * b[j] + a[i * 3 + 1] * b[3 + j] + a[i * 3 + 2] * b[6 + j];
      }
      r.t[i] = a[i * 3] * t[0] + a[i * 3 + 1] * t[1] + a[i * 3 + 2] * t[2] + outer.t[i];
    }
    return r;
  }

  (double, double, double) apply(double x, double y, double z) =>
      (m[0] * x + m[1] * y + m[2] * z + t[0], m[3] * x + m[4] * y + m[5] * z + t[1], m[6] * x + m[7] * y + m[8] * z + t[2]);
}

/// Convex hull, counter-clockwise (Andrew's monotone chain).
List<Offset> convexHull(List<Offset> pts) {
  final p = [...pts]..sort((a, b) => a.dx != b.dx ? a.dx.compareTo(b.dx) : a.dy.compareTo(b.dy));
  if (p.length < 3) return p;
  double cross(Offset o, Offset a, Offset b) => (a.dx - o.dx) * (b.dy - o.dy) - (a.dy - o.dy) * (b.dx - o.dx);
  final lower = <Offset>[], upper = <Offset>[];
  for (final q in p) {
    while (lower.length >= 2 && cross(lower[lower.length - 2], lower.last, q) <= 0) {
      lower.removeLast();
    }
    lower.add(q);
  }
  for (final q in p.reversed) {
    while (upper.length >= 2 && cross(upper[upper.length - 2], upper.last, q) <= 0) {
      upper.removeLast();
    }
    upper.add(q);
  }
  return [...lower.sublist(0, lower.length - 1), ...upper.sublist(0, upper.length - 1)];
}
