// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';

import 'app_model.dart';
import 'geometry.dart';
import 'gen/uam/v1/uam.pb.dart' as pb;
import 'palette.dart';
import 'web_io.dart';


/// Robot shape, scanners (address, mode, mounting pose) and the connection check.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.app});
  final AppModel app;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late pb.Config cfg = widget.app.config.deepCopy();
  late final footprint = TextEditingController(text: _footprintText(cfg.robot));
  int _rev = 0; // rebuilds the form fields after a reset
  bool saving = false;
  final diagHost = TextEditingController(text: '192.168.0.10'), diagPort = TextEditingController(text: '10940');
  pb.DiagnoseResponse? diag;
  bool diagnosing = false;
  String? uploading; // target being converted

  static String _footprintText(pb.Robot r) => r.footprint.map((p) => '${p.x.round()}, ${p.y.round()}').join('\n');

  void _say(String t) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  Future<void> _save() async {
    final pts = <pb.Point>[];
    for (final line in footprint.text.split('\n')) {
      if (line.trim().isEmpty) continue;
      final v = line.split(',').map((s) => double.tryParse(s.trim())).toList();
      if (v.length != 2 || v.contains(null)) {
        _say('外形の座標は 1 行に「x, y」の形で入力してください：$line');
        return;
      }
      pts.add(pb.Point(x: v[0], y: v[1]));
    }
    cfg.ensureRobot().footprint
      ..clear()
      ..addAll(pts);
    setState(() => saving = true);
    try {
      await widget.app.saveConfig(cfg);
      _say('保存しました。スキャナに接続し直します');
    } catch (e) {
      _say('保存できません：${errorText(e)}');
    }
    if (mounted) setState(() => saving = false);
  }

  Future<void> _diagnose() async {
    setState(() {
      diagnosing = true;
      diag = null;
    });
    try {
      final r = await widget.app.client.diagnose(pb.DiagnoseRequest(host: diagHost.text.trim(), port: int.tryParse(diagPort.text) ?? 10940));
      setState(() => diag = r);
    } catch (e) {
      _say('診断できません：${errorText(e)}');
    }
    if (mounted) setState(() => diagnosing = false);
  }

  Widget _field(String label, String value, ValueChanged<String> on, {double width = 160, bool number = false}) => SizedBox(
        width: width,
        child: TextFormField(
          key: ValueKey('$_rev-$label-${identityHashCode(on)}'),
          initialValue: value,
          keyboardType: number ? TextInputType.number : null,
          decoration: InputDecoration(isDense: true, labelText: label),
          onChanged: on,
        ),
      );

  double _d(String v) => double.tryParse(v) ?? 0;

  Widget _card(String title, List<Widget> children) => Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: borderColor)),
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 12),
            ...children,
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: [
      _card('ロボット', [
        Wrap(spacing: 12, runSpacing: 12, children: [
          _field('名前', cfg.robot.name, (v) => cfg.ensureRobot().name = v, width: 260),
          _field('高さ mm（3D 表示用）', '${cfg.robot.heightMm.round()}', (v) => cfg.ensureRobot().heightMm = _d(v), number: true),
        ]),
        const SizedBox(height: 12),
        const Text('上から見た外形（ロボット基準、mm）。1 行に「x, y」を 1 点ずつ、x は前方、y は左がプラスです。', style: TextStyle(fontSize: 12, color: mutedColor)),
        const SizedBox(height: 6),
        SizedBox(width: 260, child: TextField(controller: footprint, maxLines: 6, decoration: const InputDecoration(border: OutlineInputBorder()))),
      ]),
      _card('スキャナ', [
        const Text('取付位置はロボット基準（mm）、向きは正面が 0°、左回りがプラスです。シミュレーションを選ぶと実機なしで動きます。', style: TextStyle(fontSize: 12, color: mutedColor)),
        const SizedBox(height: 8),
        for (var i = 0; i < cfg.scanners.length; i++) _scannerRow(i),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => setState(() {
              var n = cfg.scanners.length + 1;
              while (cfg.scanners.any((s) => s.id == 'uam$n')) {
                n++;
              }
              cfg.scanners.add(pb.Scanner(id: 'uam$n', name: 'UAM $n', host: '192.168.0.10', port: 10940, mode: 'auto', mount: pb.Mount()));
            }),
            icon: const Icon(Icons.add),
            label: const Text('スキャナを追加'),
          ),
        ),
      ]),
      _card('3D モデル（STEP）', [
        const Text('STEP ファイル（AP203／AP214／AP242）を読み込むと、3D 表示に使います。部品の色も読み取ります。'
            '位置合わせの値は「保存して接続し直す」で反映されます。',
            style: TextStyle(fontSize: 12, color: mutedColor)),
        const SizedBox(height: 12),
        _modelRow('robot', 'ロボット', 'ロボット基準（x 前方、y 左、z 上、床が z = 0）に置きます。'),
        const Divider(height: 24),
        _modelRow('scanner', 'UAM（全台共通）', '各 UAM の取付位置に置きます。原点を光学中心（走査面の中心）、x を正面、z を上に合わせてください。'),
      ]),
      Row(children: [
        FilledButton(onPressed: saving ? null : _save, child: const Text('保存して接続し直す')),
        const SizedBox(width: 8),
        OutlinedButton(
            onPressed: () => setState(() {
                  cfg = widget.app.config.deepCopy();
                  footprint.text = _footprintText(cfg.robot);
                  _rev++;
                }),
            child: const Text('元に戻す')),
      ]),
      const SizedBox(height: 16),
      _card('接続の診断', [
        const Text('読み取り専用のコマンド（VR00、AR00、AR02/AR03、YR）を 1 つずつ試します。モニタ中のスキャナを診断すると、接続が一時的に競合することがあります。',
            style: TextStyle(fontSize: 12, color: mutedColor)),
        const SizedBox(height: 8),
        Wrap(spacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
          SizedBox(width: 180, child: TextField(controller: diagHost, decoration: const InputDecoration(isDense: true, labelText: 'IP アドレス'))),
          SizedBox(width: 100, child: TextField(controller: diagPort, decoration: const InputDecoration(isDense: true, labelText: 'ポート'))),
          FilledButton.tonal(onPressed: diagnosing ? null : _diagnose, child: Text(diagnosing ? '診断中…' : '診断する')),
        ]),
        if (diag != null) ...[
          const SizedBox(height: 12),
          for (final s in diag!.steps)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(s.ok ? Icons.check_circle : Icons.cancel, size: 18, color: s.ok ? okColor : dangerColor),
                const SizedBox(width: 6),
                Expanded(child: Text('${s.name}：${s.detail}')),
              ]),
            ),
          if (diag!.advice.isNotEmpty) Text('→ ${diag!.advice}', style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ]),
    ]);
  }

  // ensure*: an unset sub-message reads as a frozen default that cannot be modified
  pb.Model _model(String target) {
    final m = target == 'robot' ? cfg.ensureRobot().ensureModel() : cfg.ensureScannerModel();
    m.ensurePose();
    return m;
  }

  Future<void> _upload(String target) async {
    final f = await pickFile('.step,.stp,.STEP,.STP');
    if (f == null) return;
    setState(() => uploading = target);
    final err = await widget.app.uploadModel(target, f.name, f.bytes);
    if (!mounted) return;
    setState(() {
      uploading = null;
      if (err != null) return;
      // take the new file from the server; keep a pose being edited here, else the server's
      // (which places a UAM model the first time)
      final server = widget.app.modelOf(target), local = _model(target);
      local
        ..fileName = server.fileName
        ..triangles = server.triangles
        ..revision = server.revision;
      final p = local.pose;
      if (p.x == 0 && p.y == 0 && p.z == 0 && p.rollDeg == 0 && p.pitchDeg == 0 && p.yawDeg == 0) local.pose = server.pose.deepCopy();
      if (local.pose.scale == 0) local.pose.scale = 1;
      _rev++;
    });
    _say(err == null ? '${f.name} を読み込みました（${widget.app.modelOf(target).triangles} 三角形）' : '読み込めません：$err');
  }

  /// Robot outline for the 2D view: the convex hull of the model seen from above.
  void _footprintFromModel() {
    final mesh = widget.app.meshes['robot'];
    if (mesh == null) return;
    final t = PoseTransform(cfg.robot.model.pose);
    final pts = <Offset>[];
    for (var i = 0; i < mesh.positions.length; i += 3) {
      final (x, y, _) = t.apply(mesh.positions[i], mesh.positions[i + 1], mesh.positions[i + 2]);
      pts.add(Offset(x, y));
    }
    final hull = convexHull(pts);
    setState(() {
      footprint.text = hull.map((p) => '${p.dx.round()}, ${p.dy.round()}').join('\n');
      _rev++;
    });
    _say('外形を ${hull.length} 点で作りました。「保存して接続し直す」で反映されます');
  }

  Widget _modelRow(String target, String title, String hint) {
    final m = _model(target), busy = uploading == target;
    final p = m.pose;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 10, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        SizedBox(width: 140, child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))),
        Text(m.fileName.isEmpty ? '未設定（仮の形状で表示）' : '${m.fileName}（${m.triangles} 三角形）'),
        FilledButton.tonal(onPressed: busy ? null : () => _upload(target), child: Text(busy ? '変換中…' : 'STEP を読み込む')),
        if (m.fileName.isNotEmpty)
          OutlinedButton(
              onPressed: busy
                  ? null
                  : () async {
                      await widget.app.removeModel(target);
                      setState(() => _model(target)
                        ..clearFileName()
                        ..clearTriangles());
                    },
              child: const Text('外す')),
        if (target == 'robot' && widget.app.meshes.containsKey('robot'))
          OutlinedButton(onPressed: _footprintFromModel, child: const Text('外形をモデルから作る')),
      ]),
      Padding(padding: const EdgeInsets.only(top: 4, bottom: 6), child: Text(hint, style: const TextStyle(fontSize: 12, color: mutedColor))),
      Wrap(spacing: 10, runSpacing: 8, children: [
        _field('x mm', '${p.x.round()}', (v) => p.x = _d(v), width: 90, number: true),
        _field('y mm', '${p.y.round()}', (v) => p.y = _d(v), width: 90, number: true),
        _field('z mm', '${p.z.round()}', (v) => p.z = _d(v), width: 90, number: true),
        _field('roll °', '${p.rollDeg}', (v) => p.rollDeg = _d(v), width: 80, number: true),
        _field('pitch °', '${p.pitchDeg}', (v) => p.pitchDeg = _d(v), width: 80, number: true),
        _field('yaw °', '${p.yawDeg}', (v) => p.yawDeg = _d(v), width: 80, number: true),
        _field('倍率（mm/単位）', '${p.scale == 0 ? 1 : p.scale}', (v) => p.scale = double.tryParse(v) ?? 1, width: 120, number: true),
      ]),
    ]);
  }

  Widget _scannerRow(int i) {
    final s = cfg.scanners[i];
    final sim = s.simulate.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(spacing: 10, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        _field('ID（英数字）', s.id, (v) => s.id = v.trim(), width: 120),
        _field('表示名', s.name, (v) => s.name = v, width: 140),
        DropdownButton<String>(
          value: s.simulate,
          items: const [
            DropdownMenuItem(value: '', child: Text('実機')),
            DropdownMenuItem(value: 'LP', child: Text('シミュレーション LP')),
            DropdownMenuItem(value: 'LPA', child: Text('シミュレーション LPA')),
            DropdownMenuItem(value: 'LECA', child: Text('シミュレーション LECA')),
          ],
          onChanged: (v) => setState(() => s.simulate = v!),
        ),
        if (!sim) ...[
          _field('IP アドレス', s.host, (v) => s.host = v.trim(), width: 150),
          _field('ポート', '${s.port == 0 ? 10940 : s.port}', (v) => s.port = int.tryParse(v) ?? 10940, width: 80, number: true),
          DropdownButton<String>(
            value: s.mode.isEmpty ? 'auto' : s.mode,
            items: const [
              DropdownMenuItem(value: 'auto', child: Text('取得：自動')),
              DropdownMenuItem(value: 'single', child: Text('取得：単発（AR00）')),
              DropdownMenuItem(value: 'continuous', child: Text('取得：連続（AR02）')),
            ],
            onChanged: (v) => setState(() => s.mode = v!),
          ),
        ],
        _field('x mm', '${s.mount.x.round()}', (v) => s.ensureMount().x = _d(v), width: 80, number: true),
        _field('y mm', '${s.mount.y.round()}', (v) => s.ensureMount().y = _d(v), width: 80, number: true),
        _field('高さ mm', '${s.mount.z.round()}', (v) => s.ensureMount().z = _d(v), width: 80, number: true),
        _field('向き °', '${s.mount.yawDeg.round()}', (v) => s.ensureMount().yawDeg = _d(v), width: 80, number: true),
        IconButton(tooltip: '削除', onPressed: () => setState(() => cfg.scanners.removeAt(i)), icon: const Icon(Icons.delete_outline)),
      ]),
    );
  }
}
