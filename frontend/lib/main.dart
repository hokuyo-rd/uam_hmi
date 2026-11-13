// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';

import 'app_model.dart';
import 'capture.dart';
import 'editor_page.dart';
import 'monitor_page.dart';
import 'palette.dart';
import 'settings_page.dart';

void main() {
  final app = AppModel()..start();
  runApp(UamHmiApp(app: app));
}

class UamHmiApp extends StatelessWidget {
  const UamHmiApp({super.key, required this.app});
  final AppModel app;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UAM 安全領域 HMI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: primaryColor, primary: primaryColor, surface: pageColor),
        fontFamily: 'NotoSansJP',
        scaffoldBackgroundColor: pageColor,
        // touch panel: large targets
        materialTapTargetSize: MaterialTapTargetSize.padded,
        filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: const Size(0, 44))),
        outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44))),
      ),
      builder: (context, child) => RepaintBoundary(key: screenKey, child: child),
      home: Shell(app: app),
    );
  }
}

class Shell extends StatelessWidget {
  const Shell({super.key, required this.app});
  final AppModel app;

  static const pages = ['安全領域モニタ', 'エリア編集', '機器設定'];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => Scaffold(
        body: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _Sidebar(app: app),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(children: [
                  const Expanded(child: SizedBox()),
                  Text(pages[app.page], style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: inkColor)),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48), shape: const StadiumBorder()),
                        onPressed: () => app.setAdmin(!app.admin),
                        icon: Icon(app.admin ? Icons.lock_open : Icons.lock_outline),
                        label: Text(app.admin ? '管理者モードを終了' : '管理者モード'),
                      ),
                    ),
                  ),
                ]),
              ),
              if (!app.backendOnline)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: dangerFill, borderRadius: BorderRadius.circular(8)),
                  child: const Text('サーバーに接続できません。uam_hmi が起動しているか確認してください。', style: TextStyle(color: dangerColor)),
                ),
              Expanded(
                child: !app.loaded
                    ? const Center(child: CircularProgressIndicator())
                    : switch (app.page) {
                        1 => EditorPage(app: app),
                        2 => SettingsPage(app: app),
                        _ => MonitorPage(model: app),
                      },
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.app});
  final AppModel app;

  @override
  Widget build(BuildContext context) {
    Widget nav(int page, IconData icon, String label, {bool locked = false}) {
      final sel = app.page == page;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Material(
          color: sel ? navSelectedFill : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          child: ListTile(
            enabled: !locked,
            leading: Icon(icon),
            title: Text(label, style: TextStyle(fontWeight: sel ? FontWeight.w700 : FontWeight.w400)),
            trailing: locked ? const Icon(Icons.lock_outline, size: 18) : null,
            onTap: () => app.goTo(page),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      );
    }

    return Container(
      width: 250,
      color: Colors.white,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Text('UAM HMI', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        ),
        nav(0, Icons.radar, '安全領域モニタ'),
        nav(1, Icons.edit_location_alt_outlined, 'エリア編集', locked: !app.admin),
        nav(2, Icons.settings_outlined, '機器設定', locked: !app.admin),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 6),
          child: Text('スキャナ', style: TextStyle(fontSize: 12, color: mutedColor, fontWeight: FontWeight.w700)),
        ),
        Expanded(
          child: ValueListenableBuilder(
            valueListenable: app.frameTick,
            builder: (_, _, _) => ListView(children: [
              for (final s in app.config.scanners)
                ListTile(
                  selected: s.id == app.scanner?.id,
                  selectedTileColor: listSelectedFill,
                  leading: Icon(Icons.circle, size: 14, color: stateColor(app.stateOf(s.id))),
                  title: Text(s.name),
                  subtitle: Text(s.simulate.isNotEmpty ? 'シミュレーション ${s.simulate}' : s.host, style: const TextStyle(fontSize: 12)),
                  onTap: () => app.selectScanner(s.id),
                ),
            ]),
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text('表示・検討用です。安全機能ではありません。認証された設定は UAM Project Designer で書き込み、試験片で確認してください。',
              style: TextStyle(fontSize: 11, color: mutedColor)),
        ),
      ]),
    );
  }
}
