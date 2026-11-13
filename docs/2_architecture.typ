// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
#import "utils.typ": *

= 全体構成 <sec-arch>

== プロセスと通信

UAM HMI は、1 つのサーバープロセス（`uam_hmi`）と、それに接続するブラウザから成ります。サーバーは画面のファイル（Flutter Web のビルド結果）を配信し、同じポートで API（gRPC-Web）を受け付けます。

#figure(
  kind: image,
  grid(
    columns: (1fr, auto, 1.3fr, auto, 1fr),
    align: horizon,
    gutter: 4pt,
    node(width: 100%)[ブラウザ \ （Flutter Web） \ #text(size: 7pt)[パネル PC・ノート PC・タブレット]],
    arrow(label: [gRPC-Web \ HTTP/1.1], dir: "⇄"),
    node(width: 100%, accent: c-tip)[`uam_hmi`（C++17） \ #text(size: 7pt)[画面配信・API・ワーカー]],
    arrow(label: [TCP 10940 \ 読み取り専用], dir: "⇄"),
    node(width: 100%, accent: c-warn)[UAM（実機） \ または シミュレータ],
  ),
  caption: [プロセスと通信の構成],
) <fig-arch>

- ブラウザは素の gRPC を話せないため、gRPC-Web を使います。サーバーが gRPC-Web を直接扱うので、Envoy などのプロキシは要りません（@sec-api）。
- サーバーは UAM 1 台につき 1 本の TCP 接続を保ちます（ワーカー、@sec-server）。ブラウザを何台つないでも、UAM の負荷は増えません。
- 画面の文字（Noto Sans JP）と描画エンジン（CanvasKit）は配信物に同梱しています。インターネットのない現場でも表示できます。

#policy[
  UAM には読み取り専用のコマンド（VR00、AR00、AR02／AR03、YR）しか送りません。書き込みのコマンドを追加しないでください。安全設定の書き込みは UAM Project Designer の役割です。
]

== データの流れ

測距データは、次の順に流れます。

#flow([UAM \ AR00／AR02], [ワーカー \ 最新フレーム], [StreamScans \ 約 15 Hz], [AppModel \ frames], [2D／3D 描画])

- ワーカーは受信したスキャンに、表示中のエリアの領域と、侵入の判定結果を付けて「最新フレーム」として持ちます。
- StreamScans は、変化したフレームだけを約 66 ms ごとに送ります。
- 画面は、受け取ったフレームで描画を更新します。

領域データは、エリア編集で #btn[モニタに反映] を押すとサーバーの #path[data/areas\_\<ID\>.json] に保存され、ワーカーとモニタの表示に使われます。

== ディレクトリ構成 <sec-dirs>

#listing(title: "uam_hmi/")[```
proto/uam/v1/uam.proto        画面とサーバーの API
server/                       C++17 サーバー（ROS 2 パッケージ uam_hmi を兼ねる）
  CMakeLists.txt, package.xml
  include/uam_hmi/          公開ヘッダー（src/ と 1 対 1）
  src/                        実装と main.cpp
  third_party/                cpp-httplib, pugixml, nlohmann/json（同梱）
  test/tests.cpp, test/data/  テスト（ROS 不要）
frontend/                     Flutter Web
  lib/                        画面のソース（lib/gen/ は proto から生成）
  assets/fonts/               Noto Sans JP
  web/                        index.html, manifest.json
docs/                         本書
build.ps1 / build.sh          Windows／Linux 用ビルド
LICENSE, NOTICE               Apache License 2.0 と第三者の表示
```]

サーバーのモジュールの役割を @tab-modules に示します。

#figure(
  stable(
    columns: (auto, 1fr),
    [*モジュール*], [*役割*],
    [`protocol`], [通信フレームの組み立て・解析、スキャン応答（LP／LPA／LECA）の解釈、ステータスの日本語化],
    [`socket`], [Windows（Winsock）と POSIX の両方で動く最小限の TCP ソケット],
    [`client`], [UAM との接続（`Sensor` インターフェースの実機版）。VR00／AR00／AR02／AR03／YR],
    [`sim`], [シミュレータ（`Sensor` のもう 1 つの実装）とサンプル領域],
    [`worker`], [UAM ごとのスレッド。接続・再接続、取得方式の切り替え、最新フレームの保持、ジョブの実行],
    [`area`], [領域のモデル、uam-area/1 JSON、検証、多角形と 1081 ステップの相互変換、侵入判定],
    [`pdxml`], [UAM Project Designer XML の読込と、修正箇所だけを書き換える出力],
    [`model`], [STEP の読込とメッシュ化（OpenCASCADE、任意）],
    [`config`], [設定ファイル（#path[config.json]）の読み書き],
    [`convert`], [API のメッセージと内部の型の変換],
    [`diagnose`], [接続診断],
    [`file_io`], [ファイルの読み込みと、壊れない書き込み（一時ファイル経由）],
    [`service`], [API の処理本体。設定・領域・ワーカー・モデルを持つ],
    [`grpc_web`], [gRPC-Web の受け口（HTTP のルーティングとフレーミング）],
  ),
  caption: [サーバーのモジュール],
) <tab-modules>

#note[
  `service` は通信方式に依存しません。gRPC-Web 以外の受け口（たとえばネイティブ gRPC や ROS 2 のサービス）を足すときも、`service` の関数を呼ぶだけで済みます（@sec-extend）。
]
