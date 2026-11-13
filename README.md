# UAM HMI（uam_hmi）

作業ロボットに取り付けた北陽電機の安全レーザースキャナ UAM-05LP / UAM-05LPA / UAM-05LECA について、安全領域と測距点を重ねて表示し、エリアの作成・修正もできるブラウザアプリです。サーバーは C++17、画面は Flutter Web で、両者は gRPC-Web で通信します。

> **表示・検討用です。安全機能ではありません。** 認証された安全設定は UAM Project Designer でスキャナに書き込み、試験片で検出を確認してください。このアプリはスキャナに書き込みません。

![安全領域モニタ（2D 上面図）](docs/img/u_monitor.png)

## 構成

```
uam_hmi/
├── proto/uam/v1/uam.proto     画面とサーバーの API（gRPC）
├── server/                    C++17 サーバー（ROS 2 パッケージ uam_hmi を兼ねる）
│   ├── include/uam_hmi/
│   │   ├── protocol, client, socket   スキャナとの通信（読み取り専用コマンドのみ）
│   │   ├── worker, sim                スキャナごとの接続と最新フレーム、シミュレータ
│   │   ├── area, pdxml                領域の計算・検証、Project Designer XML
│   │   ├── model                      STEP → 表示用メッシュ（OpenCASCADE）
│   │   ├── service, config, convert   API の処理、設定ファイル、proto との変換
│   │   ├── diagnose, file_io          接続診断、ファイル入出力
│   │   └── grpc_web                   gRPC-Web の受け口
│   ├── third_party/           cpp-httplib、pugixml、nlohmann/json（同梱）
│   └── test/                  テスト（ROS 不要）
├── frontend/                  Flutter Web の画面
│   └── lib/
│       ├── main.dart, app_model.dart                画面の骨組みと状態
│       ├── monitor_page, view2d, view3d             安全領域モニタ（2D／3D）
│       ├── editor_page, editor_model, zone_canvas   エリア編集
│       ├── settings_page                            機器設定
│       ├── plan_view, geometry, palette             描画・座標計算・色
│       ├── capture, web_io                          画面の保存・録画、ファイル入出力
│       └── gen/                                     proto から生成したコード
├── build.ps1                  Windows 用ビルド
└── build.sh                   Linux 用ビルド（ROS なし）
```

- サーバーが gRPC-Web を直接扱うので、プロキシ（Envoy など）は要りません。画面のファイルも同じサーバーが配信します。
- 必要な依存は Protocol Buffers と OpenCASCADE（STEP モデルの読み込み）です。
- 画面の文字（Noto Sans JP）と描画エンジンも同梱しているので、インターネットのない現場でも表示できます。
- スキャナ1台につき1本の接続をサーバーが保ちます。ブラウザを何台つないでも、スキャナの負荷は増えません。

## 画面

画面の写真は、UAM 4 台（左前：シミュレーション、右後：疑似スキャナ、右前：設定未完了（0x66）、左後：未接続）の構成で撮ったものです。

### 安全領域モニタ

ロボットの外形、各 UAM の有効エリアの防護・警告領域、測距点を重ねて表示します。2D 上面図（上の写真）と 3D 表示を切り替えられます。右側に UAM ごとの状態（OSSD、検出、エラー、窓の汚れ、領域データとの食い違い）を表示します。下の「画面を保存」（PNG）と「録画開始」（GIF、最長2分）は、サイドバーや状態カードを含む画面全体を記録します。

![安全領域モニタ（3D 表示）](docs/img/u_monitor_3d.png)

### エリア編集（管理者モード）

UAM ごとの領域を編集します。新規作成、XML・JSON を開く、スキャナから読出し、頂点の編集、図形の生成、AGV 防護距離の目安、チェック、JSON、Project Designer 用 XML の保存・コピーができます。「モニタに反映」でサーバーに保存し、モニタの表示に使います。

![エリア編集](docs/img/u_editor.png)

### 機器設定（管理者モード）

ロボットの名前・高さ・外形、UAM の IP アドレス・取得方式・取付位置（x, y, 高さ, 向き）、3D モデルを設定します。接続の診断もここにあります。

![機器設定](docs/img/u_settings.png)

管理者モードはボタンで切り替えるだけで、パスワードはありません。

### 3D モデル（STEP）

「機器設定 → 3D モデル（STEP）」で、ロボットと UAM の STEP ファイル（AP203／AP214／AP242）を読み込めます。

- サーバーが OpenCASCADE で読み込み、表示用の三角形に変換します。色は部品・ボディ・面のどこに付いていても反映されます。
- パネル PC などで重くならないよう、変換時にロボットは4万、UAM は8千の三角形までに粗くします。細かい面が多いモデルは、最後に近い頂点をまとめて三角形を減らします。
- UAM のモデルは全台共通で、各 UAM の取付位置に置きます。モデルの原点が光学中心（走査面の中心）、x が正面、z が上になるよう、位置合わせ（x, y, z, roll, pitch, yaw、倍率）を入れてください。北陽電機が配布している UAM の CAD（y が上、z が正面、原点が底面の中心）は、初めて読み込んだときに roll 90°、yaw 90°、z −65 mm が自動で入ります。走査面の高さは外形図で確かめて、z を調整してください。
- ロボットのモデルは、ロボット基準（x 前方、y 左、z 上、床が z = 0）に置きます。「外形をモデルから作る」を押すと、モデルを上から見た外形を 2D 表示用の外形にします。
- モデルを読み込むまでは、仮の図形（`frontend/lib/view3d.dart` の `addPlaceholderRobot`）で表示します。

## インストール（クリーンな PC から）

詳しい説明、所要時間と空き容量の目安、実機をつないで使い始める手順、別の PC（パネル PC など）への配置は、[開発者マニュアル](docs/uam_hmi_developer_manual.pdf)の「3 インストール」にあります。`<organization>` は、公開している GitHub の組織名（またはユーザー名）に置き換えてください。

### Windows 11

最初に、次の 3 つをそれぞれのインストーラーで入れておきます（管理者権限が必要です）。

- **Git**（https://git-scm.com/）
- **CMake 3.16 以降**（https://cmake.org/download/）：PATH に追加する設定で入れます。
- **Visual Studio 2022**：ワークロード「C++ によるデスクトップ開発」を入れます。

続けて、PowerShell で上から順に実行します（インターネット接続が必要です）。

```powershell
# 1. スクリプトの実行を許可する（build.ps1 を動かすため）
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned

# 2. vcpkg（protobuf は build.ps1 が初回に入れる。約 20 分）
git clone https://github.com/microsoft/vcpkg $env:USERPROFILE\vcpkg
& $env:USERPROFILE\vcpkg\bootstrap-vcpkg.bat -disableMetrics

# 3. Flutter
git clone --depth 1 -b stable https://github.com/flutter/flutter.git $env:USERPROFILE\flutter
& $env:USERPROFILE\flutter\bin\flutter.bat precache --web

# 4. micromamba（実行ファイル 1 つ。インストーラーはない）
New-Item -ItemType Directory -Force $env:USERPROFILE\micromamba
Invoke-WebRequest https://github.com/mamba-org/micromamba-releases/releases/latest/download/micromamba-win-64 -OutFile $env:USERPROFILE\micromamba\micromamba.exe

# 5. OpenCASCADE 8.0.1（VTK なしの版。数分）
& $env:USERPROFILE\micromamba\micromamba.exe create -y -p $env:USERPROFILE\occt-env -c conda-forge "occt=8.0.1=novtk*"

# 6. ソースを取得してビルドする（最後に「OK: …uam_hmi.exe」と出れば成功）
git clone https://github.com/<organization>/uam_hmi.git $env:USERPROFILE\uam_hmi
cd $env:USERPROFILE\uam_hmi
.\build.ps1

# 7. 起動する
.\server\build\Release\uam_hmi.exe
```

ブラウザ（Google Chrome）で http://127.0.0.1:8080/ を開きます。初回は `config.json` が作られ、シミュレーションの UAM 2 台（左前・右後）で動きます。実機は「機器設定」で「実機」を選び、IP アドレスを入れて保存します。

- `build.ps1` は、最初に必要なもの（Git、CMake、Visual Studio 2022、vcpkg、Flutter、OpenCASCADE）がそろっているかを調べます。足りないものがあると、その一覧と入れ方を表示して、ビルドを始めずに止まります。
- ZIP でダウンロードした場合は、展開したフォルダで `Get-ChildItem -Recurse | Unblock-File` を実行してから `.\build.ps1` を実行します。
- ビルドした PC とは別の PC で動かすときは、`server\build\Release\` の `uam_hmi.exe`、`web\`、DLL をまとめてコピーし、コピー先に Microsoft の配布ページから「Visual C++ 再頒布可能パッケージ（x64）」を入れます。

| オプション | 既定 | 内容 |
| --- | --- | --- |
| `--listen` | 127.0.0.1 | 他の PC やタブレットから開くときは `0.0.0.0` |
| `--port` | 8080 | |
| `--config` | config.json | 機器設定のファイル |
| `--data` | data | 領域データ（`areas_<ID>.json`、uam-area/1 形式）と 3D モデル（`model_*`）の保存先 |
| `--web` | 実行ファイルの横の `web` | 画面のファイル |

### Ubuntu（ROS なし）

```bash
sudo apt update
sudo apt install -y git g++ cmake make libprotobuf-dev protobuf-compiler \
  libocct-data-exchange-dev libocct-ocaf-dev libocct-visualization-dev libocct-modeling-algorithms-dev \
  libocct-modeling-data-dev libocct-foundation-dev
git clone https://github.com/<organization>/uam_hmi.git ~/uam_hmi
cd ~/uam_hmi
./build.sh
./server/build/uam_hmi
```

画面のファイル（`frontend/build/web`）は OS に依存しないので、Windows でビルドしたものを同じ場所にコピーして使えます。Linux に Flutter を入れれば、`build.sh` が画面もビルドします（開発者マニュアル参照）。

### ROS 2 Humble（Ubuntu 22.04）

ROS 2 パッケージ `uam_hmi` としてビルドできます。ROS のトピック通信はしません。ROS 2 Humble と colcon（`python3-colcon-common-extensions`）を公式の手順で入れ、上の Ubuntu と同じ apt のパッケージを入れてから、次を実行します。

```bash
mkdir -p ~/ros2_ws/src && cd ~/ros2_ws/src
git clone https://github.com/<organization>/uam_hmi.git
# ここで uam_hmi/frontend/build/web に画面のファイルを置く（Windows でビルドしたものをコピー）
source /opt/ros/humble/setup.bash
cd ~/ros2_ws && colcon build --packages-select uam_hmi
source install/setup.bash
ros2 run uam_hmi uam_hmi --listen 0.0.0.0
```

## テスト

`build.ps1`／`build.sh` は、サーバーのテスト（`server/test/tests.cpp`）も実行します。通信フレーム、スキャン応答の解釈、gRPC-Web の枠組み、領域の変換、XML の読み書き（修正していない部分が変わらないこと）を確かめます。環境変数 `UAM_TEST_STEP` に STEP ファイルを指定すると、その変換も試します。

## API

`proto/uam/v1/uam.proto` が定義です。

- 主な RPC は、設定の取得・更新、スキャンの配信（サーバーストリーミング）、領域の取得・保存・スキャナからの読出し、XML/JSON の読込と出力、チェック、診断、3D モデルの登録です。
- 配信は約 15 Hz です。ブラウザは1本の応答を全部メモリに持ち続けるため、1回の配信は20秒で終わり、画面がすぐ呼び直します。
- セキュリティソフトの中には、ブラウザの HTTP 応答を最後まで溜めてから渡すものがあります。画面は起動時に2秒だけ試しに受信して判定し、そうした環境では短い配信（`max_duration_ms`）を毎秒約15回呼ぶ方式に自動で切り替えます。
- `frontend/lib/gen/` は proto から生成したコードです。build.ps1 は、protoc と protoc-gen-dart があれば作り直します。

## 動作確認

2026 年 11 月 13 日に、Software Version 0.1.0 で次の環境を確認しました（マニュアルにも同じ内容を載せています。原稿は `docs/verified.typ`）。

| 項目 | 確認した環境 |
| --- | --- |
| サーバー（Windows） | Windows 11 Pro 25H2（ビルド 26200）、Visual Studio 2022（MSVC 19.44）、CMake 4.3.3、Protocol Buffers 36.2（vcpkg）、OpenCASCADE 8.0.1（conda-forge） |
| サーバー（Linux） | Ubuntu 26.04 LTS（WSL2）、GCC 15.2.0、CMake 4.2.3、protobuf 3.21.12、OpenCASCADE 7.9.2（apt）。ROS なし |
| 画面のビルド | Flutter 3.47.9（Dart 3.13.7） |
| ブラウザ | Google Chrome 157（Windows 11） |
| UAM（実機） | UAM-05LPA 1 台（UAM-05LPA-T301、ファームウェア 01.02.00）、Ethernet で直結 |
| UAM（実機以外） | シミュレーション（LP／LPA／LECA）、疑似スキャナ（LPA。正常に応答するもの、0x66 を返すもの） |

確認した内容：サーバーのテスト、API の全機能（40 項目）、画面の操作（モニタ、保存・録画、エリア編集、機器設定、接続の診断、STEP の読み込み、サーバー停止時の表示）を Windows と Linux の両方で確認しました。実機の UAM-05LPA では、接続の診断、測距データの表示、エリアの読出しを確認しました。

**確認していない事項**（使う前に、使う側で確認してください）

| 項目 | 確認していないこと |
| --- | --- |
| OS・ROS | Ubuntu 22.04／ROS 2 Humble での colcon ビルドと実行（GCC 11、protobuf 3.12、OpenCASCADE 7.5）、Windows 10、ARM の PC |
| UAM の機種 | UAM-05LP と UAM-05LECA の実機（シミュレーションのみ）、UAM-05LECA の EoE 経由の接続 |
| UAM の台数 | 実機 2 台以上の同時接続 |
| 安全に関わる確認 | 実機の領域に物を入れたときの画面の表示と OSSD の一致、試験片による確認、実機でのエラー（ロックアウト、光学窓の汚れ、レーザー停止）の表示 |
| Project Designer | 出力した XML を Project Designer に取り込んで UAM に書き込む作業 |
| ブラウザ・端末 | Edge、Firefox、Safari、タブレットとタッチ操作、別の PC からネットワーク越しに開くこと |
| インストール | クリーンな PC でインストールの手順を最初から最後まで通すこと（確認したのは vcpkg・Flutter・micromamba・OpenCASCADE の導入とビルド・起動まで。Git・CMake・Visual Studio の導入、スクリプト実行の許可、GitHub からの取得は未実行）、開発ツールのない PC への配置 |
| 運用 | 長時間の連続運転、無線 LAN での利用 |

## 制約

- 侵入判定は表示用の近似です。停止判断には必ずスキャナの OSSD を使ってください。
- XML を開いて直した場合、修正していないゾーンや応答時間などは元のまま出力します。LECA の防護3〜5・警告3〜4は XML 形式に定義がないため出力しません。
- スキャナとの通信は、北陽電機の通信仕様書（UAM-05LPA: C-64-00132、UAM-05LECA: C-64-00204）の読み取り専用コマンドだけを使います。LECA は EoE 経由の TCP 接続を前提にしています。

## マニュアル

- **ユーザーマニュアル**（[docs/uam_hmi_users_manual.pdf](docs/uam_hmi_users_manual.pdf)）：画面の使い方、Project Designer への書き込み手順、トラブルシューティング。利用者と、納入先の開発・保守担当者向けです。
- **開発者マニュアル**（[docs/uam_hmi_developer_manual.pdf](docs/uam_hmi_developer_manual.pdf)）：構成、ビルド、内部の動き、API、拡張の手順。

原稿は Typst で、`docs/` で `typst compile uam_hmi_users_manual.typ`（または `uam_hmi_developer_manual.typ`）を実行すると作り直せます（日本語フォントは原ノ味フォントを推奨。Ubuntu では `fonts-haranoaji`）。

## ライセンス

Apache License 2.0 です（[LICENSE](LICENSE)）。同梱している第三者のソフトウェアと、ビルドした実行ファイルを配布するときに必要な表示は、[NOTICE](NOTICE) にまとめています。

Copyright 2026 HOKUYO AUTOMATIC CO., LTD.
