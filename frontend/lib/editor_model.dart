// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import 'app_model.dart';
import 'gen/uam/v1/uam.pb.dart' as pb;
import 'palette.dart' show allKinds;
import 'web_io.dart';

typedef Zones = Map<String, List<Offset>>;

class EArea {
  EArea(this.number, this.name, this.zones, {this.xmlIndex = -1});
  int number;
  String name;
  Zones zones;
  int xmlIndex; // position in the opened XML, -1 if the area is new
}

const limits = {
  'UAM-05LP': (warn: 20000, areas: 32, np: 2, nw: 2),
  'UAM-05LPA': (warn: 30000, areas: 128, np: 2, nw: 2),
  'UAM-05LECA': (warn: 30000, areas: 176, np: 5, nw: 4),
};

List<String> kindsFor(String model) {
  final l = limits[model] ?? limits['UAM-05LPA']!;
  return allKinds.where((k) => int.parse(k.substring(k.length - 1)) <= (k.startsWith('p') ? l.np : l.nw)).toList();
}

double r1(double v) => (v * 10).round() / 10;

List<Offset> rectZone(double f, double l, double r) => [Offset(0, -r), Offset(f, -r), Offset(f, l), Offset(0, l)];

List<Offset> fanZone(double radius, double a, double b, {double step = 5}) {
  final n = math.max(2, ((b - a) / step).ceil() + 1);
  final pts = [Offset.zero];
  for (var i = 0; i < n; i++) {
    final t = (a + (b - a) * i / (n - 1)) * math.pi / 180;
    pts.add(Offset(r1(radius * math.cos(t)), r1(radius * math.sin(t))));
  }
  return pts;
}

bool samePts(List<Offset>? a, List<Offset>? b) {
  if (a == null || b == null || a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

List<int> parseNumberList(String text) {
  final out = <int>[];
  for (final part in text.split(',')) {
    final t = part.trim();
    if (t.isEmpty) continue;
    final r = t.split('-');
    final a = int.parse(r.first.trim()), b = int.parse(r.last.trim());
    for (var i = a; i <= b; i++) {
      out.add(i);
    }
  }
  return out;
}

/// Editing state for the zones of one scanner (sensor frame).
class EditorModel extends ChangeNotifier {
  EditorModel(this.app);
  final AppModel app;

  String? scannerId;
  String model = 'UAM-05LPA';
  pb.Mount mount = pb.Mount();
  List<EArea> areas = [];
  String? source; // the XML as opened; saving rewrites only what changed
  String fileName = '', docLabel = '';
  String baseSig = '', savedSig = '';
  bool restored = false;
  Map<int, Zones> base = {}; // zones as opened from the XML, by xmlIndex

  int selArea = 0, selVertex = -1;
  String selZone = 'protection1';
  bool showOthers = true, snap = true, showScan = true;

  List<pb.Issue> issues = [];
  List<String> pdSettings = [];
  List<String> pdNotes = [];
  bool onlySelected = false, withOption = false;
  double offMs = 60, onMs = 270;
  int widthMm = 70;
  Timer? _validate;
  bool _disposed = false;

  EArea? get area => selArea >= 0 && selArea < areas.length ? areas[selArea] : null;
  List<Offset>? get zonePts => area?.zones[selZone];

  // ---------- documents
  Map<String, dynamic> toJsonMap() => {
        'format': 'uam-area/1',
        'sensor': {
          'model': model,
          'mount': {'x': mount.x, 'y': mount.y, 'yaw_deg': mount.yawDeg}
        },
        'areas': [
          for (final a in areas)
            {
              'number': a.number,
              'name': a.name,
              'zones': {
                for (final k in allKinds)
                  if (a.zones[k] != null)
                    k: {
                      'points': [for (final p in a.zones[k]!) [r1(p.dx), r1(p.dy)]]
                    }
              }
            }
        ],
      };

  String jsonText() => const JsonEncoder.withIndent(' ').convert(toJsonMap());

  String get sig => jsonEncode([
        for (final a in areas)
          [
            a.number,
            a.name,
            a.xmlIndex,
            for (final k in allKinds)
              if (a.zones[k] != null) [k, [for (final p in a.zones[k]!) [p.dx, p.dy]]]
          ]
      ]);

  bool get unsaved {
    final s = sig;
    return s != savedSig && (source == null || s != baseSig);
  }

  String get statusText {
    final saved = unsaved ? '（未保存）' : '（保存済み）';
    final state = source == null ? '${areas.length} エリア$saved' : (sig == baseSig ? '修正なし' : '修正あり$saved');
    final label = docLabel.isNotEmpty ? docLabel : (fileName.isNotEmpty ? fileName : '新規作成');
    return '$label：$state${restored ? '／前回の作業を復元' : ''}';
  }

  pb.AreaSet toProto() => pb.AreaSet(
        model: model,
        mount: mount,
        areas: [
          for (final a in areas)
            pb.Area(number: a.number, name: a.name, xmlIndex: a.xmlIndex, zones: [
              for (final k in allKinds)
                if (a.zones[k] != null) pb.Zone(kind: k, points: [for (final p in a.zones[k]!) pb.Point(x: p.dx, y: p.dy)])
            ])
        ],
      );

  void _adopt(pb.AreaSet s, {String? xml, String file = '', String label = ''}) {
    model = limits.containsKey(s.model) ? s.model : 'UAM-05LPA';
    mount = s.mount.deepCopy();
    areas = [
      for (final a in s.areas)
        EArea(a.number, a.name, {for (final z in a.zones) z.kind: [for (final p in z.points) Offset(p.x, p.y)]}, xmlIndex: a.xmlIndex)
    ];
    source = (xml == null || xml.isEmpty) ? null : xml;
    fileName = file;
    docLabel = label;
    base = source == null
        ? {}
        : {
            for (final a in areas) a.xmlIndex: {for (final e in a.zones.entries) e.key: List.of(e.value)}
          };
    restored = false;
    selArea = 0;
    selVertex = -1;
    selZone = 'protection1';
    pdNotes = [];
    baseSig = savedSig = sig;
  }

  String get _draftKey => 'uamHmi.draft.$scannerId';

  /// Restores an unsaved draft of this scanner if there is one, else loads the server copy.
  Future<void> loadFor(String id) async {
    scannerId = id;
    final raw = storageGet(_draftKey);
    if (raw != null && _restore(raw)) {
      _changed();
      return;
    }
    await reloadFromServer();
  }

  Future<void> reloadFromServer() async {
    final s = await app.client.getAreas(pb.GetAreasRequest(scannerId: scannerId));
    _adopt(s, label: '${app.scanner?.name ?? ''} の保存データ');
    _changed();
  }

  void _saveDraft() {
    storageSet(
        _draftKey,
        jsonEncode({
          'model': model,
          'mount': [mount.x, mount.y, mount.yawDeg],
          'source': source,
          'fileName': fileName,
          'docLabel': docLabel,
          'baseSig': baseSig,
          'savedSig': savedSig,
          'areas': [
            for (final a in areas) {'n': a.number, 'name': a.name, 'x': a.xmlIndex, 'z': _encodeZones(a.zones)}
          ],
          'base': {for (final e in base.entries) '${e.key}': _encodeZones(e.value)},
        }));
  }

  static Map<String, dynamic> _encodeZones(Zones z) => {
        for (final e in z.entries) e.key: [for (final p in e.value) [p.dx, p.dy]]
      };
  static Zones _decodeZones(Map<String, dynamic> j) => {
        for (final e in j.entries) e.key: [for (final p in e.value as List) Offset((p[0] as num).toDouble(), (p[1] as num).toDouble())]
      };

  bool _restore(String raw) {
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final m = j['mount'] as List;
      final draftAreas = [
        for (final a in j['areas'] as List) EArea(a['n'] as int, a['name'] as String, _decodeZones(a['z'] as Map<String, dynamic>), xmlIndex: a['x'] as int)
      ];
      model = j['model'] as String;
      mount = pb.Mount(x: (m[0] as num).toDouble(), y: (m[1] as num).toDouble(), yawDeg: (m[2] as num).toDouble());
      source = j['source'] as String?;
      fileName = j['fileName'] as String;
      docLabel = j['docLabel'] as String;
      baseSig = j['baseSig'] as String;
      savedSig = j['savedSig'] as String;
      areas = draftAreas;
      base = {for (final e in (j['base'] as Map<String, dynamic>).entries) int.parse(e.key): _decodeZones(e.value as Map<String, dynamic>)};
      selArea = 0;
      selVertex = -1;
      restored = unsaved;
      return restored; // nothing unsaved: the server copy is the current one
    } catch (_) {
      return false;
    }
  }

  void _changed() {
    _saveDraft();
    _scheduleValidate();
    refresh();
  }

  void commit() => _changed();

  void refresh() {
    if (!_disposed) notifyListeners();
  }

  void _scheduleValidate() {
    _validate?.cancel();
    _validate = Timer(const Duration(milliseconds: 150), () async {
      try {
        final r = await app.client.validate(pb.ValidateRequest(areas: toProto(), onlyArea: _only));
        issues = r.issues;
        pdSettings = r.projectDesignerSettings;
        refresh();
      } catch (_) {}
    });
  }

  int get _only => onlySelected ? (area?.number ?? 0) : 0;

  void setOnlySelected(bool v) {
    onlySelected = v;
    _scheduleValidate();
    refresh();
  }

  void setModel(String m) {
    model = m;
    if (!kindsFor(m).contains(selZone) && area?.zones[selZone] == null) selZone = 'protection1';
    _changed();
  }

  void _clearDocument() {
    source = null;
    fileName = docLabel = '';
    base = {};
    baseSig = savedSig = '';
    restored = false;
    pdNotes = [];
    selArea = 0;
    selVertex = -1;
    selZone = 'protection1';
  }

  void newDocument() {
    areas = [];
    _clearDocument();
    addArea();
  }

  void openSample() {
    EArea a(int n, String name, List<Offset> p, List<Offset> w) => EArea(n, name, {'protection1': p, 'warning1': w});
    areas = [
      a(1, '例：停止・低速（0.3 m/s 以下）', rectZone(600, 450, 450), rectZone(1500, 600, 600)),
      a(2, '例：前進 中速（1.0 m/s 以下）', rectZone(1500, 450, 450), rectZone(3000, 700, 700)),
      a(3, '例：前進 高速（1.5 m/s 以下）', rectZone(2500, 500, 500), rectZone(4500, 800, 800)),
      a(4, '例：左旋回', const [Offset(0, -450), Offset(1200, -450), Offset(1500, 200), Offset(1000, 1200), Offset(0, 1200)],
          const [Offset(0, -700), Offset(2200, -700), Offset(2500, 600), Offset(1500, 2000), Offset(0, 2000)]),
      a(5, '例：固定設備 扇形', fanZone(1500, -135, 135), fanZone(4000, -135, 135)),
    ];
    _clearDocument();
    _changed();
  }

  /// Opens XML or JSON. Returns the error text, or null on success.
  Future<String?> importBytes(Uint8List content, String name) async {
    try {
      final r = await app.client.importAreaFile(pb.ImportAreaFileRequest(content: content, model: model));
      _adopt(r.areas, xml: r.sourceXml, file: name.isEmpty && r.sourceXml.isNotEmpty ? 'pasted.xml' : name);
      _changed();
      return null;
    } catch (e) {
      return errorText(e);
    }
  }

  // ---------- areas
  int _nextNumber() {
    final used = areas.map((a) => a.number).toSet();
    var n = 1;
    while (used.contains(n)) {
      n++;
    }
    return n;
  }

  void _sort() => areas.sort((a, b) => a.number.compareTo(b.number));

  void addArea() {
    final n = _nextNumber();
    final a = EArea(n, 'AREA$n', {'protection1': rectZone(1000, 450, 450)});
    areas.add(a);
    _sort();
    selArea = areas.indexOf(a);
    selZone = 'protection1';
    selVertex = -1;
    _changed();
  }

  void duplicateArea() {
    final src = area;
    if (src == null) return;
    final n = _nextNumber();
    final a = EArea(n, 'AREA$n', {for (final e in src.zones.entries) e.key: List.of(e.value)});
    areas.add(a);
    _sort();
    selArea = areas.indexOf(a);
    selVertex = -1;
    _changed();
  }

  void deleteArea() {
    if (area == null) return;
    areas.removeAt(selArea);
    selArea = math.max(0, selArea - 1);
    selVertex = -1;
    _changed();
  }

  void selectArea(int i) {
    selArea = i;
    selVertex = -1;
    _scheduleValidate();
    refresh();
  }

  void selectZone(String k) {
    selZone = k;
    selVertex = -1;
    refresh();
  }

  void rename(String name) {
    area?.name = name;
    _changed();
  }

  void renumber(int n) {
    final a = area;
    if (a == null) return;
    a.number = math.max(1, n);
    _sort();
    selArea = areas.indexOf(a);
    _changed();
  }

  // ---------- zones
  void setZone(List<Offset> pts) {
    area?.zones[selZone] = pts;
    selVertex = -1;
    _changed();
  }

  void clearZone() {
    if (area?.zones.remove(selZone) != null) {
      selVertex = -1;
      _changed();
    }
  }

  /// Returns false when the opened XML has no such zone.
  bool revertZone() {
    final a = area, z = a == null ? null : base[a.xmlIndex]?[selZone];
    if (z == null) return false;
    a!.zones[selZone] = List.of(z);
    selVertex = -1;
    _changed();
    return true;
  }

  bool zoneChanged(EArea a, String k) => source != null && !samePts(a.zones[k], base[a.xmlIndex]?[k]);

  bool areaChanged(EArea a) => source != null && a.zones.keys.any((k) => zoneChanged(a, k));

  Offset snapped(Offset w) => snap ? Offset((w.dx / 10).round() * 10, (w.dy / 10).round() * 10) : Offset(r1(w.dx), r1(w.dy));

  void selectVertex(int i) {
    selVertex = i;
    refresh();
  }

  void moveVertex(int i, Offset world) {
    zonePts?[i] = snapped(world);
    refresh();
  }

  void setVertex(int i, Offset p) {
    final pts = zonePts;
    if (pts == null || i >= pts.length) return;
    pts[i] = p;
    _changed();
  }

  void insertVertex(int edge, Offset world) {
    zonePts?.insert(edge + 1, snapped(world));
    selVertex = edge + 1;
    _changed();
  }

  /// Returns false when the zone already has the minimum of 3 vertices.
  bool deleteVertex() {
    final pts = zonePts;
    if (pts == null || selVertex < 0) return true;
    if (pts.length <= 3) return false;
    pts.removeAt(selVertex);
    selVertex = -1;
    _changed();
    return true;
  }

  // ---------- output
  Future<pb.ExportXmlResponse> exportXml() async {
    final req = pb.ExportXmlRequest(areas: toProto(), sourceXml: source ?? '', onlyArea: _only);
    if (withOption) req.option = pb.ResponseOption(onDelayMs: onMs.round(), offDelayMs: offMs.round(), minWidthMm: widthMm);
    final r = await app.client.exportXml(req);
    pdNotes = r.notes;
    refresh();
    return r;
  }

  String get xmlFileName {
    if (source != null) return '${fileName.replaceFirst(RegExp(r'\.xml$', caseSensitive: false), '')}_fixed.xml';
    if (fileName.isNotEmpty) return '${fileName.replaceFirst(RegExp(r'\.json$', caseSensitive: false), '')}_pd.xml';
    return 'uam_areas_pd.xml';
  }

  void markSaved() {
    savedSig = sig;
    _changed();
  }

  /// Stores the zones on the server; the monitor shows them from then on.
  Future<void> applyToMonitor() async {
    await app.client.saveAreas(pb.SaveAreasRequest(scannerId: scannerId, areas: toProto()));
    await app.reloadAreas(scannerId!);
    markSaved();
  }

  /// Returns the error text, or null on success.
  Future<String?> readFromScanner(List<int> numbers) async {
    try {
      final s = await app.client.readAreasFromScanner(pb.ReadAreasFromScannerRequest(scannerId: scannerId, numbers: numbers));
      if (s.areas.isEmpty) return 'スキャナから読み出せるエリアがありませんでした';
      _adopt(s, label: 'スキャナから読出し');
      savedSig = '';
      _changed();
      return null;
    } catch (e) {
      return errorText(e);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _validate?.cancel();
    super.dispose();
  }
}
