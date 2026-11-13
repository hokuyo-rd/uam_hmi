// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
#import "utils.typ": *

= はじめに <sec-intro>

UAM HMI（パッケージ名 `uam_hmi`）は、北陽電機の安全レーザースキャナ UAM-05LP／UAM-05LPA／UAM-05LECA（以下、UAM）を取り付けた作業ロボットについて、安全領域と測距点を重ねて表示し、領域の作成・修正もできるブラウザアプリです。サーバーは C++17、画面は Flutter Web で作られており、両者は gRPC-Web で通信します。

#danger[
  #tsuyo[UAM HMI は表示・検討用のソフトウェアです。安全機能ではありません。]\
  停止の判断には必ずスキャナ自身の OSSD を使ってください。認証された安全設定は UAM Project Designer でスキャナに書き込み、試験片で検出を確認してください。UAM HMI はスキャナに書き込みを行いません（読み取り専用のコマンドだけを送ります）。
]

== 本書について

=== 対象読者

本書は、UAM HMI を#tsuyo[改造・拡張・保守する開発者]を対象にしています。画面の使い方そのものよりも、ソフトウェアの構成、ビルドの方法、内部の動き、拡張の手順を中心に説明します。

#figure(
  stable(
    columns: (auto, 1fr),
    [*目的*], [*読む章*],
    [全体像をつかみたい], [@sec-arch],
    [クリーンな PC にインストールしたい], [@sec-install-win、@sec-install-linux、@sec-install-ros],
    [実機をつないで使い始めたい], [@sec-first-run],
    [別の PC（パネル PC など）で動かしたい], [@sec-deploy],
    [ビルドの中身を知りたい], [@sec-build],
    [サーバー（C++）を改造したい], [@sec-server、@sec-formats],
    [API を使う・増やしたい], [@sec-api、@sec-extend],
    [画面（Flutter）を改造したい], [@sec-frontend],
    [別の OS・ROS 2 で動かしたい], [@sec-setup、@sec-notes],
  ),
  caption: [目的別の読み進め方],
)

前提として、C++17、CMake、Dart／Flutter、Protocol Buffers の基本的な知識を想定しています。ROS 2 の知識は、ROS 2 のワークスペースでビルドする場合（@sec-setup）にだけ必要です。

=== 表記

本書では次の囲みを使います。

#note[知っておくと理解が深まる補足です。]

#tip[作業が楽になる、あるいは失敗しにくくなるコツです。]

#warn[守らないと、不具合や手戻りにつながる項目です。]

#policy[変えないでほしい設計上の決めごとです。変える場合は理由を残してください。]

ファイルやディレクトリは #path[server/src/service.cpp] のように、画面のボタンは #btn[モニタに反映] のように表します。パスはリポジトリの最上位（#path[uam_hmi/]）からの相対パスです。

== 機能の概要

UAM HMI の画面は 3 つです。

/ 安全領域モニタ: ロボットの外形、各 UAM の有効エリアの防護・警告領域、測距点を重ねて表示します。2D 上面図と 3D 表示を切り替えられます。UAM ごとの状態（OSSD、検出、エラー、窓の汚れ、領域データとの食い違い）を表示し、画面の保存（PNG）と録画（GIF）ができます。
/ エリア編集: UAM ごとの領域を作成・修正します（管理者モード）。UAM Project Designer の XML と uam-area/1 形式の JSON を読み書きでき、スキャナから設定済みの領域を読み出すこともできます。
/ 機器設定: ロボットの外形、UAM の接続先と取付位置、3D モデル（STEP）を設定し、接続を診断します（管理者モード）。

#figure(image("img/monitor_2d.png", width: 100%), caption: [安全領域モニタ（2D 上面図）])
