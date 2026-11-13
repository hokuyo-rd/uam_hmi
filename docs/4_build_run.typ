// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
#import "utils.typ": *

= ビルドと実行 <sec-build>

== ビルド

#path[build.ps1]（Windows）と #path[build.sh]（Linux）が、画面とサーバーのビルドとテストをまとめて行います。

#figure(
  stable(
    columns: (auto, 1fr),
    [*手順*], [*内容*],
    [1. Dart コードの生成], [proto から #path[frontend/lib/gen/] を作り直す（`protoc` と `protoc-gen-dart` があるとき。Windows のみ）],
    [2. 画面のビルド], [`flutter build web --release --no-web-resources-cdn --no-tree-shake-icons`],
    [3. サーバーの構成], [CMake。C++ の proto コードはここで生成される],
    [4. サーバーのビルド], [`uam_hmi` と `uam_hmi_tests`。画面のファイルを実行ファイルの横の #path[web/] にコピー],
    [5. テスト], [`ctest`],
  ),
  caption: [ビルドの流れ],
)

#terminal[```
.\build.ps1             # Windows: すべて
.\build.ps1 -SkipWeb    # Windows: サーバーだけ（画面は前回のビルドを使う）
./build.sh              # Linux（Flutter があれば画面もビルド）
```]

#warn[
  画面は必ず `--no-web-resources-cdn` を付けてビルドしてください。付けないと、描画エンジン（CanvasKit）をインターネット上の CDN から読みに行き、ネットワークのない現場で画面が表示されません。
]

#note[
  Windows の PowerShell 5.1 は、外部コマンドが標準エラーに書いた行（CMake の警告など）をエラー扱いにします。#path[build.ps1] は `$ErrorActionPreference = "Continue"` とし、成否は終了コードで判定しています。
]

成果物は次のとおりです。

- Windows: #path[server/build/Release/uam_hmi.exe] と、その横の #path[web/]、OpenCASCADE の DLL
- Linux: #path[server/build/uam_hmi] と、その横の #path[web/]

== 起動

#terminal[```
uam_hmi [--listen 127.0.0.1] [--port 8080] [--config config.json] [--data data] [--web <dir>]
```]

#figure(
  stable(
    columns: (auto, auto, 1fr),
    [*オプション*], [*既定*], [*内容*],
    [`--listen`], [`127.0.0.1`], [待ち受けるアドレス。他の機器から開くときは `0.0.0.0`],
    [`--port`], [`8080`], [],
    [`--config`], [`config.json`], [設定ファイル。なければシミュレーションの UAM 2 台で作られる],
    [`--data`], [`data`], [領域データと 3D モデルの保存先],
    [`--web`], [実行ファイルの横の `web`], [画面のファイル],
  ),
  caption: [起動オプション],
)

起動すると、待ち受けている URL を表示します。ブラウザで開くと安全領域モニタが表示されます。初回は #path[config.json] が作られ、シミュレーションの UAM 2 台（左前・右後）で動きます。

#warn[
  `--listen 0.0.0.0` にすると、同じネットワークの誰でも画面と API に接続できます。認証も暗号化もありません（@sec-notes）。信頼できるネットワークでだけ使ってください。
]

== 保存されるファイル

#figure(
  stable(
    columns: (auto, 1fr),
    [*ファイル*], [*内容*],
    [`config.json`], [ロボット、UAM の接続先と取付位置、3D モデルの位置合わせ（@sec-config）],
    [`data/areas_<ID>.json`], [UAM ごとの領域。uam-area/1 形式（@sec-area-json）],
    [`data/model_robot.step`、`.mesh`], [ロボットの STEP と、変換したメッシュ],
    [`data/model_scanner.step`、`.mesh`], [UAM の STEP と、変換したメッシュ],
  ),
  caption: [サーバーが保存するファイル],
)

どのファイルも一時ファイルに書いてから名前を変えるので、書き込み中に止まっても壊れません（`file_io`）。

== テスト <sec-test>

#path[server/test/tests.cpp] は、テストフレームワークを使わない単独の実行ファイルです。ROS の有無にかかわらず同じようにビルドできます。

#figure(
  stable(
    columns: (auto, 1fr),
    [*テスト*], [*確かめること*],
    [`frameRoundTrip`], [通信フレームの組み立てと解析、CRC の検出],
    [`parseLpa`], [LPA のスキャン応答（エリア番号、OSSD、検出範囲、距離）],
    [`grpcWebFraming`], [gRPC-Web のフレームと、grpc-message のパーセントエンコード],
    [`profileRoundTrip`], [多角形と 1081 ステップの相互変換],
    [`xmlMixedBlocked`], [防護 2 と警告の混在を XML に出さないこと],
    [`jsonRoundTrip`], [uam-area/1 JSON の読み書き（日本語名、丸め）],
    [`meshSimplify`], [三角形数の上限まで頂点をまとめること（色・範囲が保たれる、上限以下なら変えない）],
    [`stepModel`], [STEP の変換（環境変数 `UAM_TEST_STEP` を指定したときだけ）],
    [XML のテスト], [修正していなければ元の XML とバイト単位で同じこと、修正した方向だけが変わること、エリアの削除・番号変更・ゾーンの追加と削除],
  ),
  caption: [サーバーのテスト],
)

#tip[
  実機がなくても、設定でシミュレーションを選べば画面からすべての機能を試せます。実機との通信を試すときは、UAM の通信仕様に沿って応答する疑似スキャナ（TCP サーバー）を用意し、その IP アドレスとポートを設定してください。
]
