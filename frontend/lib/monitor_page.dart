// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

import 'app_model.dart';
import 'capture.dart';
import 'gen/uam/v1/uam.pb.dart' as pb;
import 'palette.dart';
import 'view2d.dart';
import 'view3d.dart';
import 'web_io.dart';

class MonitorPage extends StatefulWidget {
  const MonitorPage({super.key, required this.model});
  final AppModel model;

  @override
  State<MonitorPage> createState() => _MonitorPageState();
}

class _MonitorPageState extends State<MonitorPage> {
  static const _period = Duration(milliseconds: 200), _maxFrames = 600; // 2 minutes
  static const _gifWidth = 960.0; // the whole screen: wide enough to read the cards
  bool three = false, recording = false, busy = false;
  double progress = 0;
  final _frames = <Uint8List>[];
  Timer? _timer;

  String _stamp() {
    final n = DateTime.now();
    String p(int v) => v.toString().padLeft(2, '0');
    return '${n.year}${p(n.month)}${p(n.day)}_${p(n.hour)}${p(n.minute)}${p(n.second)}';
  }

  Future<void> _snapshot() async {
    final im = await captureScreen();
    final data = await im?.toByteData(format: ui.ImageByteFormat.png);
    if (data != null) downloadBytes('uam_snapshot_${_stamp()}.png', data.buffer.asUint8List(), 'image/png');
  }

  void _toggleRecording() {
    if (busy) return;
    if (!recording) {
      _frames.clear();
      setState(() => recording = true);
      _timer = Timer.periodic(_period, (_) async {
        final im = await captureScreen(maxWidth: _gifWidth);
        final data = await im?.toByteData(format: ui.ImageByteFormat.png);
        if (data != null && recording) _frames.add(data.buffer.asUint8List());
        if (_frames.length >= _maxFrames && recording) _toggleRecording();
      });
      return;
    }
    _timer?.cancel();
    setState(() => recording = false);
    _encode();
  }

  Future<void> _encode() async {
    if (_frames.length < 2) {
      _message('録画が短すぎるため保存しませんでした');
      return;
    }
    setState(() {
      busy = true;
      progress = 0;
    });
    final enc = img.GifEncoder(repeat: 0, samplingFactor: 20);
    for (var i = 0; i < _frames.length; i++) {
      final frame = img.decodePng(_frames[i]);
      if (frame != null) enc.addFrame(frame.convert(numChannels: 3), duration: 20);
      setState(() => progress = (i + 1) / _frames.length);
      await Future<void>.delayed(Duration.zero); // keep the panel responsive
    }
    final out = enc.finish();
    final name = 'uam_capture_${_stamp()}.gif';
    if (out != null) downloadBytes(name, out, 'image/gif');
    _frames.clear();
    if (!mounted) return;
    setState(() => busy = false);
    _message('$name を保存しました');
  }

  void _message(String t) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.model;
    return Row(children: [
      Expanded(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 8, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              SegmentedButton<bool>(
                segments: const [ButtonSegment(value: false, label: Text('2D 上面図')), ButtonSegment(value: true, label: Text('3D 表示'))],
                selected: {three},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() => three = s.first),
              ),
              const SizedBox(width: 16),
              const Expanded(child: _Legend()),
            ]),
            const SizedBox(height: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: three ? View3D(model: m) : View2D(model: m),
              ),
            ),
          ]),
        ),
      ),
      SizedBox(
        width: 320,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 16, 16),
          child: Column(children: [
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: m.frameTick,
                builder: (_, _, _) => ListView(children: [for (final s in m.config.scanners) _StatusCard(model: m, scanner: s)]),
              ),
            ),
            const SizedBox(height: 12),
            if (busy) ...[
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 4),
              const Text('GIF を作成しています'),
              const SizedBox(height: 8),
            ],
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: _snapshot,
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('画面を保存'),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(64),
                  backgroundColor: recording ? protectionColor : null,
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, fontFamily: 'NotoSansJP')),
              onPressed: busy ? null : _toggleRecording,
              icon: Icon(recording ? Icons.stop : Icons.fiber_manual_record),
              label: Text(recording ? '録画を止めて保存' : '録画開始'),
            ),
          ]),
        ),
      ),
    ]);
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    Widget item(Color c, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 4),
          Text(t, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 12),
        ]);
    return Wrap(children: [item(kindColors['protection1']!, '防護領域'), item(kindColors['warning1']!, '警告領域'), item(mutedColor, '測距点')]);
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.model, required this.scanner});
  final AppModel model;
  final pb.Scanner scanner;

  @override
  Widget build(BuildContext context) {
    final f = model.frames[scanner.id];
    final st = model.stateOf(scanner.id);
    final area = findArea(model.areas[scanner.id], f?.areaNumber ?? 0);
    final color = stateColor(st);
    final headline = switch (st) {
      ScannerState.ok => '正常（検出なし）',
      ScannerState.warning => '警告領域で検出',
      ScannerState.stopped => '防護領域で検出',
      ScannerState.fault => 'エラー ${f?.errorDisplay ?? ''}${f?.lockout == true ? '（ロックアウト）' : ''}',
      ScannerState.offline => '未接続',
    };
    final lines = <Widget>[];
    void line(String t, {Color? c}) => lines.add(Padding(padding: const EdgeInsets.only(top: 2), child: Text(t, style: TextStyle(fontSize: 13, color: c))));
    if (f != null && f.connected) {
      line('${f.model}  エリア ${f.areaNumber}  ${area != null ? f.areaName : '（領域データにありません）'}');
      if (f.operatingMode == 1) line('設定モード中（ゾーンは検出ありと報告されます）', c: cautionColor);
      if (f.protection.length == 2) {
        final dual = area?.zones.any((z) => z.kind == 'protection2') ?? false;
        line('OSSD1/2 ${f.protection[0] ? 'OFF' : 'ON'}${dual ? '   OSSD3/4 ${f.protection[1] ? 'OFF' : 'ON'}' : ''}');
      } else {
        line('防護 ${[for (var i = 0; i < f.protection.length; i++) '${i + 1}:${f.protection[i] ? '検出' : '-'}'].join('  ')}');
      }
      line('警告 ${[for (var i = 0; i < f.warning.length; i++) '${i + 1}:${f.warning[i] ? '検出' : '-'}'].join('  ')}');
      if (f.contamination) line('光学窓が汚れています', c: dangerColor);
      if (f.laserOff) line('レーザー停止中', c: dangerColor);
      if (f.zoneMismatch) line('表示中の領域とスキャナの設定が異なる可能性があります', c: dangerColor);
    } else {
      line(f?.message.isNotEmpty == true ? f!.message : 'データを待っています');
    }
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: color, width: 2)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(scanner.name, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(headline, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w700)),
          ...lines,
        ]),
      ),
    );
  }
}
