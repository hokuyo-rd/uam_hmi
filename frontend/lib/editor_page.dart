// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_model.dart';
import 'editor_model.dart';
import 'palette.dart';
import 'plan_view.dart';
import 'zone_canvas.dart';
import 'web_io.dart';

class EditorPage extends StatefulWidget {
  const EditorPage({super.key, required this.app});
  final AppModel app;

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  late final EditorModel ed = EditorModel(widget.app);
  final view = PlanView();
  String? _boundScanner;
  bool _fitPending = true;

  final _name = TextEditingController(), _number = TextEditingController(), _json = TextEditingController(), _read = TextEditingController(text: '1-8');
  final _nameFocus = FocusNode(), _numberFocus = FocusNode(), _jsonFocus = FocusNode();
  final _c = <String, TextEditingController>{
    for (final e in {
      'rFront': '1500', 'rLeft': '450', 'rRight': '450', 'fR': '2000', 'fA': '-135', 'fB': '135', //
      'cV': '1.0', 'cTs': '60', 'cTm': '100', 'cB': '400', 'cW': '350',
    }.entries)
      e.key: TextEditingController(text: e.value)
  };
  bool _reflective = false;

  @override
  void initState() {
    super.initState();
    ed.addListener(_syncFields);
    widget.app.addListener(_onApp);
    _onApp();
  }

  @override
  void dispose() {
    widget.app.removeListener(_onApp);
    ed.dispose();
    super.dispose();
  }

  void _onApp() {
    final id = widget.app.scanner?.id;
    if (id == null || id == _boundScanner) return;
    _boundScanner = id;
    _fitPending = true;
    ed.loadFor(id);
  }

  void _syncFields() {
    final a = ed.area;
    if (!_nameFocus.hasFocus) _name.text = a?.name ?? '';
    if (!_numberFocus.hasFocus) _number.text = a == null ? '' : '${a.number}';
    if (!_jsonFocus.hasFocus) _json.text = ed.jsonText();
    if (_fitPending && ed.areas.isNotEmpty) {
      _fitPending = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => setState(_fit));
    }
  }

  void _fit() {
    final pts = <Offset>[...?ed.area?.zones.values.expand((z) => z), Offset.zero, const Offset(1000, 600), const Offset(-300, -600)];
    view.fit(pts);
  }

  double _v(String k) => double.tryParse(_c[k]!.text) ?? 0;

  void _say(String t) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  Future<bool> _confirm(String text) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(content: Text(text), actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('キャンセル')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('続ける')),
      ]),
    );
    return r ?? false;
  }

  Future<bool> _discardOk() async => !ed.unsaved || await _confirm('保存していない内容があります。破棄してよいですか？');

  // ---------- toolbar actions
  Future<void> _open() async {
    if (!await _discardOk()) return;
    final f = await pickFile('.xml,.json,application/xml,text/xml,application/json');
    if (f == null) return;
    final err = await ed.importBytes(f.bytes, f.name);
    if (err != null) {
      _say('読み込めません：$err');
    } else {
      setState(_fit);
      _say('${ed.areas.length} エリアを読み込みました');
    }
  }

  Future<void> _readScanner() async {
    if (!await _discardOk()) return;
    List<int> nums;
    try {
      nums = parseNumberList(_read.text);
    } catch (_) {
      _say('エリア番号は「1-8」や「1,3,5」の形で入力してください');
      return;
    }
    final err = await ed.readFromScanner(nums);
    if (err != null) {
      _say('読み出せません：$err');
    } else {
      setState(_fit);
      _say('${ed.areas.length} エリアをスキャナから読み出しました');
    }
  }

  Future<void> _apply() async {
    try {
      await ed.applyToMonitor();
      _say('モニタに反映しました（サーバーに保存しました）');
    } catch (e) {
      _say('反映できません：${errorText(e)}');
    }
  }

  Future<void> _saveXml({bool copy = false}) async {
    try {
      final r = await ed.exportXml();
      if (r.blocked) {
        _say('動作モードが混在しているため出力できません');
        return;
      }
      if (copy) {
        await Clipboard.setData(ClipboardData(text: r.xml));
        _say('XML をコピーしました。メモ帳に貼り付けて .xml で保存してください');
      } else {
        downloadBytes(ed.xmlFileName, utf8.encode(r.xml), 'application/xml');
        ed.markSaved();
        _say('${ed.xmlFileName} を保存しました（元のファイルは変更しません）');
      }
    } catch (e) {
      _say('出力できません：${errorText(e)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ed,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _toolbar(),
          const SizedBox(height: 8),
          Expanded(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(width: 240, child: _panel(_areaList())),
              const SizedBox(width: 12),
              Expanded(child: _panel(_center())),
              const SizedBox(width: 12),
              SizedBox(width: 340, child: _panel(_tools())),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _panel(Widget child) => Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor)),
        clipBehavior: Clip.antiAlias,
        child: child,
      );

  Widget _toolbar() {
    final unsaved = ed.unsaved;
    return Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
      OutlinedButton(
          onPressed: () async {
            if (await _discardOk()) {
              ed.newDocument();
              setState(_fit);
            }
          },
          child: const Text('新規作成')),
      OutlinedButton(onPressed: _open, child: const Text('ファイルを開く')),
      OutlinedButton(
          onPressed: () async {
            if (await _discardOk()) {
              ed.openSample();
              setState(_fit);
            }
          },
          child: const Text('サンプルを開く')),
      SizedBox(width: 90, child: TextField(controller: _read, decoration: const InputDecoration(isDense: true, labelText: '読出しエリア'))),
      OutlinedButton(onPressed: _readScanner, child: const Text('スキャナから読出し')),
      const SizedBox(width: 8),
      FilledButton(onPressed: _apply, child: const Text('モニタに反映')),
      FilledButton.tonal(onPressed: () => _saveXml(), child: const Text('XML を保存')),
      OutlinedButton(onPressed: () => _saveXml(copy: true), child: const Text('XML をコピー')),
      Text(ed.statusText, style: TextStyle(fontWeight: FontWeight.w700, color: unsaved ? dangerColor : inkColor)),
      Row(mainAxisSize: MainAxisSize.min, children: [
        const Text('機種（上限チェックに使用）', style: TextStyle(fontSize: 12, color: mutedColor)),
        const SizedBox(width: 6),
        DropdownButton<String>(
          value: ed.model,
          items: const [
            DropdownMenuItem(value: 'UAM-05LP', child: Text('UAM-05LP（警告 20 m／32 エリア）')),
            DropdownMenuItem(value: 'UAM-05LPA', child: Text('UAM-05LPA（警告 30 m／128 エリア）')),
            DropdownMenuItem(value: 'UAM-05LECA', child: Text('UAM-05LECA（防護5＋警告4／176 エリア）')),
          ],
          onChanged: (v) => ed.setModel(v!),
        ),
      ]),
    ]);
  }

  // ---------- left: areas
  Widget _areaList() {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('エリア一覧 ${ed.areas.length} 件', style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(spacing: 6, children: [
            OutlinedButton(onPressed: ed.addArea, child: const Text('追加')),
            OutlinedButton(onPressed: ed.duplicateArea, child: const Text('複製')),
            OutlinedButton(
                onPressed: () async {
                  final a = ed.area;
                  if (a != null && await _confirm('エリア ${a.number} を削除しますか？')) ed.deleteArea();
                },
                child: const Text('削除')),
          ]),
          const SizedBox(height: 8),
          TextField(
              controller: _name,
              focusNode: _nameFocus,
              decoration: const InputDecoration(isDense: true, labelText: 'エリアコメント（英大文字と数字のみ）'),
              onChanged: ed.rename),
          const SizedBox(height: 8),
          TextField(
            controller: _number,
            focusNode: _numberFocus,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(isDense: true, labelText: 'エリア番号（表示器と同じ）'),
            onSubmitted: (v) => ed.renumber(int.tryParse(v) ?? 1),
            onTapOutside: (_) {
              if (_numberFocus.hasFocus) {
                _numberFocus.unfocus();
                final n = int.tryParse(_number.text);
                if (n != null && n != ed.area?.number) ed.renumber(n);
              }
            },
          ),
        ]),
      ),
      const Divider(height: 1),
      Expanded(
        child: ListView.builder(
          itemCount: ed.areas.length,
          itemBuilder: (_, i) {
            final a = ed.areas[i], sel = i == ed.selArea;
            return InkWell(
              onTap: () => ed.selectArea(i),
              child: Container(
                decoration: BoxDecoration(
                    color: sel ? selectedFill : null,
                    border: Border(left: BorderSide(color: sel ? accentColor : Colors.transparent, width: 4))),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(children: [
                  Container(
                    width: 36,
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    decoration: BoxDecoration(color: inkColor, borderRadius: BorderRadius.circular(4)),
                    child: Text(a.number.toString().padLeft(2, '0'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(a.name.isEmpty ? '（コメントなし）' : a.name, overflow: TextOverflow.ellipsis),
                      Wrap(spacing: 3, runSpacing: 2, children: [
                        for (final k in allKinds)
                          if (a.zones[k] != null) _tag(kindLabel(k), kindColors[k]!),
                        if (ed.areaChanged(a)) _tag('修正あり', accentColor),
                      ]),
                    ]),
                  ),
                ]),
              ),
            );
          },
        ),
      ),
    ]);
  }

  Widget _tag(String t, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(border: Border.all(color: c), borderRadius: BorderRadius.circular(3)),
        child: Text(t, style: TextStyle(fontSize: 11, color: c)),
      );

  // ---------- center: tabs + canvas
  Widget _center() {
    final a = ed.area, allowed = kindsFor(ed.model);
    final kinds = allKinds.where((k) => allowed.contains(k) || (a?.zones[k] != null)).toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
          if (a != null) Text('エリア ${a.number}', style: const TextStyle(fontWeight: FontWeight.w700)),
          for (final k in kinds)
            ChoiceChip(
              selected: k == ed.selZone,
              showCheckmark: false,
              avatar: Container(width: 12, height: 12, color: kindColors[k]),
              label: Text('${kindLabel(k)}${a?.zones[k] == null ? '（未設定）' : (a != null && ed.zoneChanged(a, k) ? '（修正あり）' : '')}'),
              onSelected: (_) => ed.selectZone(k),
            ),
          _check('他のゾーンも表示', ed.showOthers, (v) => ed
            ..showOthers = v
            ..refresh()),
          _check('10 mm 刻みで動かす', ed.snap, (v) => ed
            ..snap = v
            ..refresh()),
          _check('実測点を重ねる', ed.showScan, (v) => ed
            ..showScan = v
            ..refresh()),
        ]),
      ),
      const Divider(height: 1),
      Expanded(child: ZoneCanvas(ed: ed, view: view, onFit: () => setState(_fit))),
    ]);
  }

  Widget _check(String label, bool v, ValueChanged<bool> on) => InkWell(
        onTap: () => on(!v),
        child: Row(mainAxisSize: MainAxisSize.min, children: [Checkbox(value: v, onChanged: (x) => on(x!)), Text(label)]),
      );

  // ---------- right: tools
  Widget _num(String key, String label) => Expanded(
        child: TextField(controller: _c[key], keyboardType: TextInputType.number, decoration: InputDecoration(isDense: true, labelText: label)),
      );

  Widget _section(String title, List<Widget> children) => Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ...children,
        ]),
      );

  Widget _hint(String t) => Padding(padding: const EdgeInsets.only(top: 4), child: Text(t, style: const TextStyle(fontSize: 12, color: mutedColor)));

  Widget _issueLine(String text, Color dot) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(margin: const EdgeInsets.only(top: 6, right: 8), width: 8, height: 8, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ]),
      );

  ({double front, double side, String text, bool over}) _calc() {
    final v = _v('cV'), ts = _v('cTs'), tm = _v('cTm'), b = _v('cB'), hw = _v('cW'), refl = _reflective ? 200.0 : 0.0;
    final travel = v * (ts + tm);
    final front = ((travel + b + 100 + refl) / 10).ceil() * 10.0, side = ((hw + 100 + refl) / 10).ceil() * 10.0;
    return (
      front: math.min(front, 5000),
      side: side,
      text: '走行 ${travel.round()} mm ＋ 制動 ${b.round()} mm ＋ 誤差 100 mm${refl > 0 ? ' ＋ 高反射 200 mm' : ''}\n→ 前方 ${front.round()} mm、側方 ${side.round()} mm',
      over: front > 5000,
    );
  }

  Widget _tools() {
    final calc = _calc(), pts = ed.zonePts ?? const <Offset>[];
    return ListView(children: [
      _section('図形から作る', [
        _hint('上のタブで選んだゾーンを、この形に置き換えます。'),
        Row(children: [_num('rFront', '前方 mm'), const SizedBox(width: 6), _num('rLeft', '左 mm'), const SizedBox(width: 6), _num('rRight', '右 mm')]),
        const SizedBox(height: 6),
        OutlinedButton(onPressed: () => setState(() => ed.setZone(rectZone(_v('rFront'), _v('rLeft'), _v('rRight')))), child: const Text('矩形を適用')),
        const SizedBox(height: 8),
        Row(children: [_num('fR', '半径 mm'), const SizedBox(width: 6), _num('fA', '開始角 °'), const SizedBox(width: 6), _num('fB', '終了角 °')]),
        _hint('角度は正面が 0°、左がプラスで、−135°〜135° の範囲です。'),
        const SizedBox(height: 6),
        OutlinedButton(
            onPressed: () => ed.setZone(fanZone(_v('fR'), math.max(-135, _v('fA')), math.min(135, _v('fB')))), child: const Text('扇形を適用')),
      ]),
      const Divider(height: 1),
      _section('AGV 防護距離の目安', [
        Row(children: [_num('cV', '速度 m/s'), const SizedBox(width: 6), _num('cTs', 'スキャナ応答 ms')]),
        Row(children: [_num('cTm', '制御〜制動開始 ms'), const SizedBox(width: 6), _num('cB', '制動距離 mm')]),
        Row(children: [
          _num('cW', '車幅の半分 mm'),
          const SizedBox(width: 6),
          Expanded(
            child: CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              value: _reflective,
              onChanged: (v) => setState(() => _reflective = v!),
              title: const Text('高反射の背景（+200 mm）', style: TextStyle(fontSize: 12)),
            ),
          ),
        ]),
        const SizedBox(height: 6),
        ListenableBuilder(
          listenable: Listenable.merge([for (final k in ['cV', 'cTs', 'cTm', 'cB', 'cW']) _c[k]!]),
          builder: (_, _) {
            final c = _calc();
            return Text(c.text + (c.over ? '\n防護の上限 5 m を超えています。速度を下げてください。' : ''), style: TextStyle(fontSize: 13, color: c.over ? dangerColor : inkColor));
          },
        ),
        const SizedBox(height: 6),
        OutlinedButton(
            onPressed: () {
              ed.selectZone('protection1');
              ed.setZone(rectZone(calc.front, calc.side, calc.side));
              _say('防護1に適用しました');
            },
            child: const Text('防護1に矩形として適用')),
        _hint('前方 = 速度 ×（応答＋制御）＋制動距離＋距離誤差 100 mm＋高反射分。側方 = 車幅の半分＋100 mm＋高反射分。簡易式です。必ず ISO 3691-4 と取扱説明書の式で確認してください。'),
      ]),
      const Divider(height: 1),
      _section('頂点の編集', [
        const Text('・頂点（丸印）をドラッグして動かす\n・辺をダブルクリックして頂点を追加する\n・頂点を選び Delete キーで削除する\n・背景のドラッグで移動、ホイールで拡大・縮小',
            style: TextStyle(fontSize: 13)),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          OutlinedButton(onPressed: () => ed.deleteVertex() || _toastMin(), child: const Text('選択した頂点を削除')),
          OutlinedButton(onPressed: ed.clearZone, child: const Text('このゾーンを削除')),
          OutlinedButton(
              onPressed: ed.source == null ? null : () => ed.revertZone() ? _say('読み込み時の形に戻しました') : _say('読み込んだ XML にこのゾーンはありません'),
              child: const Text('このゾーンを読み込み時に戻す')),
        ]),
      ]),
      const Divider(height: 1),
      _section('頂点の座標 ${pts.isEmpty ? '（未設定：「図形から作る」で作成）' : '（${pts.length} 点）'}', [
        _hint('単位は mm。原点はスキャナの中心で、x は前方がプラス、y は左がプラス（右はマイナス）です。'),
        for (var i = 0; i < pts.length; i++)
          Row(children: [
            SizedBox(
                width: 28,
                child: Text('${i + 1}',
                    textAlign: TextAlign.right,
                    style: TextStyle(color: i == ed.selVertex ? accentColor : mutedColor, fontWeight: i == ed.selVertex ? FontWeight.w700 : FontWeight.w400))),
            const SizedBox(width: 6),
            for (final axis in [0, 1]) ...[
              Expanded(
                child: TextFormField(
                  key: ValueKey('v$i-$axis-${axis == 0 ? pts[i].dx : pts[i].dy}'),
                  initialValue: r1(axis == 0 ? pts[i].dx : pts[i].dy).toString(),
                  decoration: InputDecoration(isDense: true, labelText: axis == 0 ? 'x（前方）' : 'y（左）'),
                  onTap: () => ed.selectVertex(i),
                  onFieldSubmitted: (v) {
                    final n = double.tryParse(v);
                    if (n != null) ed.setVertex(i, axis == 0 ? Offset(n, pts[i].dy) : Offset(pts[i].dx, n));
                  },
                ),
              ),
              const SizedBox(width: 6),
            ],
          ]),
      ]),
      const Divider(height: 1),
      _section('チェック結果', [
        if (ed.issues.isEmpty) _issueLine('問題はありません', okColor),
        for (final i in ed.issues) _issueLine('${i.level == 'info' ? '注意：' : '要修正：'}${i.text}', i.level == 'info' ? warningColor : dangerColor),
      ]),
      const Divider(height: 1),
      _section('JSON（uam-area/1）', [
        _hint('Python のビューアやモジュールと同じ形式です。コピーして my_areas.json などの名前で保存できます。'),
        const SizedBox(height: 6),
        TextField(
            controller: _json,
            focusNode: _jsonFocus,
            maxLines: 8,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
            decoration: const InputDecoration(border: OutlineInputBorder())),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          FilledButton.tonal(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: const JsonEncoder.withIndent('  ').convert(ed.toJsonMap())));
                _say('コピーしました');
              },
              child: const Text('コピー')),
          OutlinedButton(
              onPressed: () async {
                if (!await _discardOk()) return;
                final err = await ed.importBytes(utf8.encode(_json.text), '');
                _jsonFocus.unfocus();
                if (err != null) _say('読み込めません：$err');
              },
              child: const Text('貼り付けた内容を読み込む')),
        ]),
      ]),
      const Divider(height: 1),
      _section('Project Designer への取り込み', [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: plotBg, border: Border.all(color: borderColor), borderRadius: BorderRadius.circular(6)),
          child: Text(ed.pdSettings.join('\n'), style: const TextStyle(fontSize: 13)),
        ),
        _hint('取り込む前に、Project Designer のエリア数と動作モードを上の内容に合わせてください。スキャナへの書き込みは Project Designer で行います。'),
        _hint('XML を開いて直した場合、修正していないゾーンや、応答時間・最小検出幅などの項目は元の XML のまま出力します。'),
        _check('選択中のエリアだけ出力', ed.onlySelected, ed.setOnlySelected),
        _check('新しく作った防護ゾーンに応答時間・最小検出幅を入れる', ed.withOption, (v) => ed
          ..withOption = v
          ..refresh()),
        if (ed.withOption)
          Row(children: [
            Expanded(
                child: TextFormField(
                    initialValue: '${ed.offMs.round()}',
                    decoration: const InputDecoration(isDense: true, labelText: 'OFF 応答 ms'),
                    onChanged: (v) => ed.offMs = double.tryParse(v) ?? 60)),
            const SizedBox(width: 6),
            Expanded(
                child: TextFormField(
                    initialValue: '${ed.onMs.round()}',
                    decoration: const InputDecoration(isDense: true, labelText: 'ON 応答 ms'),
                    onChanged: (v) => ed.onMs = double.tryParse(v) ?? 270)),
            const SizedBox(width: 6),
            DropdownButton<int>(
              value: ed.widthMm,
              items: [for (final w in [30, 40, 50, 70, 150]) DropdownMenuItem(value: w, child: Text('φ$w'))],
              onChanged: (v) => ed
                ..widthMm = v!
                ..refresh(),
            ),
          ]),
        const SizedBox(height: 6),
        for (final n in ed.pdNotes) _issueLine(n, warningColor),
      ]),
    ]);
  }

  bool _toastMin() {
    _say('ゾーンには 3 個以上の頂点が必要です');
    return true;
  }
}

