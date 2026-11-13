// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
// Application state: configuration, latest scans, zones and 3D models, kept in sync with the
// server over gRPC-Web.
import 'dart:async';

import 'package:fixnum/fixnum.dart' show Int64;
import 'package:flutter/foundation.dart';
import 'package:grpc/grpc_web.dart';

import 'gen/uam/v1/uam.pbgrpc.dart' as pb;

enum ScannerState { offline, ok, warning, stopped, fault }

/// Error text for the operator. The server sends Japanese, percent-encoded as gRPC requires.
String errorText(Object e) {
  var s = e is GrpcError ? (e.message ?? e.codeName) : e.toString();
  if (s.contains('%')) {
    try {
      s = Uri.decodeComponent(s);
    } catch (_) {}
  }
  return s;
}

/// Triangles of a STEP model in its own frame (mm): 9 floats and 3 colour bytes per triangle.
class ModelMesh {
  ModelMesh(this.revision, this.positions, this.colors);
  final Int64 revision;
  final Float32List positions;
  final Uint8List colors;
  int get triangles => colors.length ~/ 3;
}

class AppModel extends ChangeNotifier {
  AppModel() {
    final origin = Uri.base.replace(path: '/', query: null, fragment: null);
    client = pb.UamServiceClient(GrpcWebClientChannel.xhr(origin));
  }

  late final pb.UamServiceClient client;
  pb.Config config = pb.Config();
  final Map<String, pb.ScanFrame> frames = {};
  final Map<String, pb.AreaSet> areas = {};
  final frameTick = ValueNotifier<int>(0);

  bool loaded = false, backendOnline = false, admin = false;
  int page = 0;
  String? scannerId;

  pb.Scanner? get scanner {
    for (final s in config.scanners) {
      if (s.id == scannerId) return s;
    }
    return config.scanners.isEmpty ? null : config.scanners.first;
  }

  Future<void> start() async {
    await loadConfig();
    unawaited(_streamLoop());
  }

  Future<void> loadConfig() async {
    try {
      config = await client.getConfig(pb.GetConfigRequest());
      scannerId = scanner?.id;
      await Future.wait(config.scanners.map((s) => reloadAreas(s.id)));
      await loadMeshes();
      loaded = backendOnline = true;
    } catch (_) {
      backendOnline = false;
    }
    notifyListeners();
  }

  // ---------- 3D models ("robot" and "scanner")
  final Map<String, ModelMesh> meshes = {};

  /// Changes whenever a mesh or the configuration changes, so the 3D view rebuilds its scene.
  int sceneRevision = 0;

  pb.Model modelOf(String target) => target == 'robot' ? config.robot.model : config.scannerModel;

  Future<void> loadMeshes() async {
    for (final target in const ['robot', 'scanner']) {
      final m = modelOf(target);
      if (m.fileName.isEmpty) {
        meshes.remove(target);
      } else if (meshes[target]?.revision != m.revision) {
        try {
          final mesh = await client.getMesh(pb.GetMeshRequest(target: target));
          meshes[target] = ModelMesh(m.revision, Float32List.view(Uint8List.fromList(mesh.positions).buffer), Uint8List.fromList(mesh.colors));
        } catch (_) {
          meshes.remove(target);
        }
      }
    }
    sceneRevision++;
  }

  /// Converts and stores a STEP file on the server. Returns the error text, or null on success.
  Future<String?> uploadModel(String target, String fileName, Uint8List content) async {
    try {
      config = await client.uploadModel(pb.UploadModelRequest(target: target, fileName: fileName, content: content));
      await loadMeshes();
      notifyListeners();
      return null;
    } catch (e) {
      return errorText(e);
    }
  }

  Future<void> removeModel(String target) async {
    config = await client.removeModel(pb.RemoveModelRequest(target: target));
    await loadMeshes();
    notifyListeners();
  }

  Future<void> reloadAreas(String id) async {
    areas[id] = await client.getAreas(pb.GetAreasRequest(scannerId: id));
    frameTick.value++;
  }

  Future<void> saveConfig(pb.Config c) async {
    config = await client.updateConfig(c);
    frames.clear();
    scannerId = scanner?.id;
    await Future.wait(config.scanners.map((s) => reloadAreas(s.id)));
    await loadMeshes();
    notifyListeners();
  }

  /// Whether stream data reaches the page as it is sent. Some security software holds a browser's
  /// HTTP response until it is complete; then short calls are made one after another instead.
  /// null until the first (2 s) call has shown which it is.
  bool? progressive;

  Future<void> _streamLoop() async {
    while (true) {
      try {
        final probe = progressive == null;
        final watch = Stopwatch()..start();
        int? firstMs;
        var count = 0;
        // Each call ends by itself; see StreamScans in uam.proto.
        final req = pb.StreamScansRequest(maxDurationMs: probe ? 2000 : (progressive! ? 0 : 1));
        await for (final f in client.streamScans(req)) {
          firstMs ??= watch.elapsedMilliseconds;
          count++;
          frames[f.scannerId] = f;
          if (!backendOnline) {
            backendOnline = true;
            notifyListeners();
          }
          frameTick.value++;
        }
        if (probe && count > 0) progressive = firstMs! < 1000; // held back: everything came at the end
        if (progressive == false) {
          final rest = 66 - watch.elapsedMilliseconds; // about 15 calls a second
          if (rest > 0) await Future<void>.delayed(Duration(milliseconds: rest));
        }
      } catch (_) {
        if (backendOnline) {
          backendOnline = false;
          notifyListeners();
        }
        await Future<void>.delayed(const Duration(seconds: 1));
        if (!loaded) await loadConfig();
      }
    }
  }

  ScannerState stateOf(String id) {
    final f = frames[id];
    if (f == null || !f.connected) return ScannerState.offline;
    if (f.error || f.lockout) return ScannerState.fault;
    if (f.protection.any((v) => v)) return ScannerState.stopped;
    if (f.warning.any((v) => v)) return ScannerState.warning;
    return ScannerState.ok;
  }

  void goTo(int p) {
    page = p;
    notifyListeners();
  }

  void selectScanner(String id) {
    scannerId = id;
    notifyListeners();
  }

  void setAdmin(bool v) {
    admin = v;
    if (!v) page = 0;
    notifyListeners();
  }
}

pb.Area? findArea(pb.AreaSet? set, int number) {
  if (set == null) return null;
  for (final a in set.areas) {
    if (a.number == number) return a;
  }
  return null;
}

/// Draw warnings under protections.
List<pb.Zone> zonesForDrawing(pb.Area a) =>
    [...a.zones.where((z) => z.kind.startsWith('w')), ...a.zones.where((z) => z.kind.startsWith('p'))];
