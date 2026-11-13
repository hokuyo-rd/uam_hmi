// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
//
// 動作確認した環境と、確認していない事項。開発者マニュアルとユーザーマニュアルの両方で使う。
// 確認をやり直したら、ここと README.md の「動作確認」を一緒に直すこと。
#import "utils.typ": *

#let verified-date = [2026 年 11 月 13 日]
#let verified-version = [Software Version 0.1.0]

// 確認した環境
#let verified-env = figure(
  stable(
    columns: (auto, 1fr),
    [*項目*], [*確認した環境*],
    [サーバー（Windows）],
    [Windows 11 Pro 25H2（ビルド 26200）、x64 \ Visual Studio 2022（MSVC 19.44、MSBuild 17.14）、CMake 4.3.3 \ Protocol Buffers 36.2（vcpkg、x64-windows-static-md）、OpenCASCADE 8.0.1（conda-forge）],
    [サーバー（Linux）],
    [Ubuntu 26.04 LTS（WSL2、カーネル 6.6）、x64 \ GCC 15.2.0、CMake 4.2.3、protobuf 3.21.12、OpenCASCADE 7.9.2（いずれも apt） \ ROS なし（CMake で直接ビルド）],
    [画面のビルド],
    [Flutter 3.47.9（Dart 3.13.7）、Windows でビルドしたものを両方のサーバーで使用],
    [ブラウザ],
    [Google Chrome 157（Windows 11。通常の画面とヘッドレスの両方）。ブラウザの通信を溜めるセキュリティソフトが入った PC を含む],
    [UAM（実機）],
    [UAM-05LPA 1 台（UAM-05LPA-T301、ファームウェア 01.02.00）、Ethernet（TCP 10940）で直結],
    [UAM（実機以外）],
    [UAM HMI のシミュレーション（LP／LPA／LECA）、UAM の通信仕様に沿って応答する疑似スキャナ（LPA。正常に応答するもの、0x66 を返すもの）、届かない IP アドレス],
  ),
  caption: [動作確認した環境（#verified-date、#verified-version）],
)

// 確認した内容
#let verified-items = [
  - サーバーのテスト（通信フレーム、スキャン応答の解釈、gRPC-Web、領域の変換、XML の読み書き、三角形の削減、STEP の変換）が、Windows と Linux の両方で通ること。
  - API のすべての機能（設定、スキャンの配信、領域の取得・保存・UAM からの読出し、XML／JSON の読込と出力、チェック、接続の診断、3D モデルの登録）が、Windows と Linux の両方で期待どおりに動くこと（40 項目）。
  - 画面の操作：安全領域モニタ（2D／3D、状態カード）、画面の保存（PNG）と録画（GIF）、エリア編集（サンプルを開く、モニタに反映、XML を保存、UAM から読出し）、機器設定（保存、接続の診断、STEP の読み込み）、サーバーが止まったときの表示と自動の再接続。
  - 実機の UAM-05LPA で、接続の診断（5 段階すべて）、測距データの表示（約 13 回／秒）、エリアの読出しができること。
]

// 確認していない事項
#let not-verified = figure(
  stable(
    columns: (auto, 1fr),
    [*項目*], [*確認していないこと*],
    [OS・ROS],
    [Ubuntu 22.04／ROS 2 Humble での colcon によるビルドと実行（GCC 11、protobuf 3.12、OpenCASCADE 7.5 の組み合わせ）。Windows 10。ARM の PC（Jetson など）],
    [UAM の機種],
    [UAM-05LP と UAM-05LECA の実機（シミュレーションのみ）。UAM-05LECA の EoE 経由の接続],
    [UAM の台数],
    [実機の UAM 2 台以上の同時接続（複数台は、実機 1 台とシミュレーション・疑似スキャナの組み合わせでのみ確認）],
    [安全に関わる確認],
    [実機の防護・警告領域に物を入れたときの、画面の検出表示と UAM の OSSD の一致。試験片による検出の確認。UAM の各種エラー（ロックアウト、光学窓の汚れ、レーザー停止）を実機で起こしたときの表示],
    [Project Designer],
    [UAM HMI が出力した XML を、UAM Project Designer に取り込んで UAM に書き込む一連の作業],
    [ブラウザ・端末],
    [Microsoft Edge、Firefox、Safari。タブレットとタッチ操作。別の PC やタブレットからネットワーク越しに開くこと（`--listen 0.0.0.0`）],
    [インストール],
    [クリーンな PC で、インストールの手順を最初から最後まで通すこと。確認したのは、vcpkg・Flutter・micromamba・OpenCASCADE の導入と、ビルド・起動まで。Git・CMake・Visual Studio のインストーラーでの導入、スクリプト実行の許可の変更、GitHub からの取得は実行していない。開発ツールのない PC への配置（Visual C++ 再頒布可能パッケージを入れた PC での実行）],
    [運用],
    [長時間の連続運転。無線 LAN での利用],
  ),
  caption: [確認していない事項],
)
