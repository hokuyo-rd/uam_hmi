// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
#import "utils.typ": *
#import "verified.typ": *

= インストール <sec-setup>

== 必要なもの

#figure(
  stable(
    columns: (auto, auto, 1fr),
    [*ソフトウェア*], [*用途*], [*備考*],
    [C++17 コンパイラ], [サーバー], [Visual Studio 2022、または GCC 11 以降],
    [CMake 3.16 以降], [サーバー], [CMake 4 でも動作確認済み],
    [Protocol Buffers], [サーバー・画面], [ライブラリと `protoc`。3.12〜最新で動くように書いている],
    [Flutter（stable）], [画面], [Web 向けビルドだけを使う。Dart 3.13 以降],
    [`protoc-gen-dart`], [画面], [proto を変えたときだけ必要（`dart pub global activate protoc_plugin`）],
    [OpenCASCADE 7.5〜8.0], [STEP モデル], [Windows は micromamba で、Ubuntu は apt で入れる],
    [micromamba], [STEP モデル（Windows）], [OpenCASCADE のビルド済みパッケージ（conda-forge）を入れるためのツール],
  ),
  caption: [必要なソフトウェア],
)

HTTP サーバー（cpp-httplib）、XML（pugixml）、JSON（nlohmann/json）のライブラリは、#path[server/third_party/] に同梱しているので用意は要りません。

== Windows：クリーンな PC からのインストール <sec-install-win>

Windows 11（x64）に、何も入っていない状態から入れる手順です。上から順に進めてください。

#figure(
  stable(
    columns: (auto, 1fr),
    [*項目*], [*目安*],
    [権限], [管理者権限のあるアカウント（Git、CMake、Visual Studio のインストールに使う）],
    [ネットワーク], [インターネット接続（各ツールと、vcpkg・Flutter・conda-forge のダウンロードに使う）],
    [空き容量], [20 GB 以上（Visual Studio、vcpkg、Flutter（約 1.6 GB）、OpenCASCADE とビルド結果）],
    [所要時間], [1〜2 時間（Visual Studio のインストールと、初回の protobuf のビルド（約 20 分）が大半）],
  ),
  caption: [Windows でのインストールの前提],
)

#fstep(1, [Git、CMake、Visual Studio 2022 をインストーラーで入れる])[
  それぞれの公式のインストーラーで入れます。
  - *Git*（https://git-scm.com/）
  - *CMake 3.16 以降*（https://cmake.org/download/）：「PATH に追加する」設定で入れます。
  - *Visual Studio 2022*：ワークロード「C++ によるデスクトップ開発」を選んで入れます。#path[build.ps1] は「Visual Studio 17 2022」の生成器を使うので、2022 が必要です。すでに Visual Studio 2022 がある場合は、Visual Studio Installer でこのワークロードを追加します。
  入れたあと、PowerShell を開き直します（PATH を読み直すため）。`git --version` と `cmake --version` が表示されれば完了です。
]

以下の手順のコマンドは、すべて PowerShell で実行します。

#fstep(2, [PowerShell のスクリプト実行を許可する])[
  Windows 11 の既定ではスクリプトを実行できないため、#path[build.ps1] が動きません。自分のアカウントだけ、ローカルのスクリプトを実行できるようにします。
  #terminal[```
  Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
  ```]
]
#fstep(3, [vcpkg を入れる])[
  protobuf のライブラリに使います。#path[%USERPROFILE%\\vcpkg] に置きます。protobuf そのものは、#path[build.ps1] が初回に入れます。
  #terminal[```
  git clone https://github.com/microsoft/vcpkg $env:USERPROFILE\vcpkg
  & $env:USERPROFILE\vcpkg\bootstrap-vcpkg.bat -disableMetrics
  ```]
]
#fstep(4, [Flutter を入れる])[
  画面のビルドに使います。#path[%USERPROFILE%\\flutter] に置きます（#path[build.ps1] はこの場所を使います。別の場所なら `-Flutter` で指定）。PATH への追加は要りません。
  #terminal[```
  git clone --depth 1 -b stable https://github.com/flutter/flutter.git $env:USERPROFILE\flutter
  & $env:USERPROFILE\flutter\bin\flutter.bat precache --web
  ```]
]
#fstep(5, [micromamba を入れる])[
  OpenCASCADE のビルド済みパッケージ（conda-forge）を入れるためのツールです。実行ファイル 1 つだけで、インストーラーはありません。#path[%USERPROFILE%\\micromamba] に置きます。
  #terminal[```
  New-Item -ItemType Directory -Force $env:USERPROFILE\micromamba
  $url = "https://github.com/mamba-org/micromamba-releases" +
         "/releases/latest/download/micromamba-win-64"
  Invoke-WebRequest $url -OutFile $env:USERPROFILE\micromamba\micromamba.exe
  & $env:USERPROFILE\micromamba\micromamba.exe --version
  ```]
]
#fstep(6, [OpenCASCADE を入れる])[
  micromamba で、OpenCASCADE 8.0.1（VTK なしの版）を #path[%USERPROFILE%\\occt-env] に入れます（数分）。#path[build.ps1] はこの場所の OpenCASCADE を使い、必要な DLL を実行ファイルの横にコピーします。別の場所に入れたときは、その中の #path[Library] フォルダを `-Occt` で指定します（例: `.\build.ps1 -Occt D:\occt-env\Library`）。
  #terminal[```
  & $env:USERPROFILE\micromamba\micromamba.exe create -y -p $env:USERPROFILE\occt-env `
    -c conda-forge "occt=8.0.1=novtk*"
  ```]
]
#fstep(7, [UAM HMI のソースを取得する])[
  #terminal[```
  git clone https://github.com/<organization>/uam_hmi.git $env:USERPROFILE\uam_hmi
  cd $env:USERPROFILE\uam_hmi
  ```]
  `<organization>` は、公開している GitHub の組織名（またはユーザー名）に置き換えてください。GitHub から ZIP でダウンロードした場合は、展開したフォルダで `Get-ChildItem -Recurse | Unblock-File` を実行してから進みます（インターネットから取得したスクリプトは、RemoteSigned では実行できないため）。
]
#fstep(8, [ビルドする])[
  #terminal[```
  .\build.ps1
  ```]
  #path[build.ps1] は、最初に必要なもの（Git、CMake 3.16 以降、Visual Studio 2022 の C++、vcpkg、Flutter、OpenCASCADE）がそろっているかを調べます。足りないものがあると、その一覧と入れ方（vcpkg、Flutter、micromamba、OpenCASCADE はコマンド）を表示して、ビルドを始めずに止まります（終了コード 1）。表示に従って入れてから、もう一度実行してください。

  そろっていればビルドが始まります。初回は protobuf のビルドに約 20 分かかります。画面とサーバーのビルド、テストが続き、最後に `OK: …\server\build\Release\uam_hmi.exe` と出れば成功です。CMake の出力に `STEP models: OpenCASCADE 8.0.1` と出ていることも確かめてください。
]
#fstep(9, [起動して確かめる])[
  #terminal[```
  .\server\build\Release\uam_hmi.exe
  ```]
  `UAM HMI: http://127.0.0.1:8080/` と出たら、Google Chrome でこのアドレスを開きます。シミュレーションの UAM 2 台（左前・右後）で、安全領域モニタが動けば完了です。止めるときは、サーバーの画面で Ctrl ＋ C を押します。続けて @sec-first-run の設定をします。
]

#tip[
  proto を変える場合だけ、Dart のコード生成に `protoc` と `protoc-gen-dart` を使います。Protocol Buffers のリリースページ（https://github.com/protocolbuffers/protobuf/releases）から Windows 版の `protoc` を入れて PATH を通し、`& $env:USERPROFILE\flutter\bin\cache\dart-sdk\bin\dart.exe pub global activate protoc_plugin` を実行します。#path[build.ps1] は、両方があれば #path[frontend/lib/gen/] を作り直します。
]

#note[
  vcpkg の `opencascade` でも使えますが、ソースからのビルドに 1 時間以上かかります。ビルド済みパッケージ（手順 5・6）のほうが数分で済みます。
]

#warn[
  #path[build.ps1] は、OpenCASCADE が見つからないとビルドを始めません。#path[build.sh] や colcon、CMake を直接使う場合は、OpenCASCADE がなくてもビルドは通りますが、CMake が警告（`OpenCASCADE was not found`）を出し、STEP を読めないサーバーになります。このサーバーでは 3D 表示は仮の形だけになり、STEP を読み込むと「このサーバーは STEP 読込なし（OpenCASCADE なし）でビルドされています」と出ます。
]

== Ubuntu：クリーンな PC からのインストール <sec-install-linux>

Ubuntu（WSL の Ubuntu を含む）に、ROS なしで入れる手順です。OpenCASCADE も apt で入るので、micromamba は要りません。

#fstep(1, [必要なパッケージを入れる])[
  #terminal[```
  sudo apt update
  sudo apt install -y git g++ cmake make libprotobuf-dev protobuf-compiler \
       libocct-data-exchange-dev libocct-ocaf-dev libocct-visualization-dev \
       libocct-modeling-algorithms-dev libocct-modeling-data-dev libocct-foundation-dev
  ```]
]
#fstep(2, [UAM HMI のソースを取得する])[
  #terminal[```
  git clone https://github.com/<organization>/uam_hmi.git ~/uam_hmi
  cd ~/uam_hmi
  ```]
]
#fstep(3, [画面のファイルを用意する])[
  画面のビルド結果（#path[frontend/build/web]）は OS に依存しません。次のどちらかで用意します。
  - Windows でビルドした #path[frontend/build/web] フォルダを、同じ場所にコピーする（動作確認した方法）。
  - Linux に Flutter を入れて、#path[build.sh] にビルドさせる。
  #terminal[```
  sudo apt install -y curl unzip xz-utils zip
  git clone --depth 1 -b stable https://github.com/flutter/flutter.git ~/flutter
  export PATH="$HOME/flutter/bin:$PATH"
  flutter precache --web
  ```]
]
#fstep(4, [ビルドする])[
  #terminal[```
  ./build.sh
  ```]
  最後に `OK: …/server/build/uam_hmi` と出れば成功です。
]
#fstep(5, [起動して確かめる])[
  #terminal[```
  ./server/build/uam_hmi
  ```]
  ブラウザで `http://127.0.0.1:8080/` を開き、シミュレーションの UAM 2 台で安全領域モニタが動けば完了です。続けて @sec-first-run の設定をします。
]

#note[
  WSL では、ソースを WSL 側のファイルシステム（例: #path[\$HOME/uam_hmi]）に置いてビルドしてください。#path[/mnt/c] 上のままだと、ファイル入出力が遅くビルドに時間がかかります。WSL で起動したサーバーには、Windows のブラウザから `http://localhost:<ポート>/` で接続できます。
]

== ROS 2 Humble：クリーンな PC からのインストール <sec-install-ros>

Ubuntu 22.04 の ROS 2 Humble のワークスペースで、ROS 2 パッケージ `uam_hmi` としてビルドする手順です。#path[server/] は ament_cmake のパッケージを兼ねており、ament_cmake が見つかると ROS 2 パッケージとしてインストールします（#path[server/CMakeLists.txt] の末尾）。ROS のトピック通信は行いません。

#fstep(1, [ROS 2 Humble と colcon を入れる])[
  ROS 2 の公式ドキュメント（docs.ros.org の Humble の「Installation」）の手順で `ros-humble-ros-base` を入れ、続けて colcon を入れます。
  #terminal[```
  sudo apt install -y python3-colcon-common-extensions
  ```]
]
#fstep(2, [必要なパッケージを入れる])[
  @sec-install-linux の手順 1 と同じパッケージを入れます。
]
#fstep(3, [ワークスペースにソースを置く])[
  #terminal[```
  mkdir -p ~/ros2_ws/src && cd ~/ros2_ws/src
  git clone https://github.com/<organization>/uam_hmi.git
  ```]
  ビルドの前に、#path[uam_hmi/frontend/build/web] に画面のファイルを用意します（@sec-install-linux の手順 3）。ビルド時にこのフォルダがあれば、実行ファイルの横（#path[install/uam_hmi/lib/uam_hmi/web]）に一緒にインストールされます。
]
#fstep(4, [ビルドする])[
  #terminal[```
  source /opt/ros/humble/setup.bash
  cd ~/ros2_ws && colcon build --packages-select uam_hmi
  ```]
]
#fstep(5, [起動する])[
  #terminal[```
  source ~/ros2_ws/install/setup.bash
  ros2 run uam_hmi uam_hmi --listen 0.0.0.0
  ```]
]

#warn[
  ROS 2 Humble（Ubuntu 22.04）でのビルドは、まだ確認していません（@sec-not-verified）。初めてビルドするときは @sec-notes の注意点を確認してください。
]

== 初めての起動と実機の設定 <sec-first-run>

インストールのあと、実機の UAM を使えるようにする手順です。画面の操作の詳細は、ユーザーマニュアルの「機器設定」と「エリア編集」を見てください。

#fstep(1, [PC のネットワークを UAM に合わせる])[
  UAM とつなぐ LAN ポートに、UAM と同じネットワークの固定 IP アドレスを設定します（例: UAM が 192.168.0.10 なら、PC は 192.168.0.100／255.255.255.0）。UAM の IP アドレスは、UAM Project Designer で確かめます。
]
#fstep(2, [起動のしかたを決める])[
  設定と領域データの場所が、起動したフォルダで変わらないよう、`--config` と `--data` で場所を決めて起動します。別の PC やタブレットから開く場合は `--listen 0.0.0.0` を付けます。
  #terminal[```
  uam_hmi.exe --listen 0.0.0.0 --config C:\uam_hmi_data\config.json --data C:\uam_hmi_data\data
  ```]
  Windows では、初回に出る「Windows セキュリティの重要な警告」で、使うネットワークへのアクセスを許可します。
]
#fstep(3, [UAM を登録する])[
  画面右上の #btn[管理者モード] を押し、#btn[機器設定] で各 UAM の種類を #btn[実機] にして、IP アドレスと取付位置（x、y、高さ、向き）を入れ、#btn[保存して接続し直す] を押します。使わないシミュレーションの行は削除します。
]
#fstep(4, [接続を確かめる])[
  #btn[機器設定] の「接続の診断」で、各 UAM が 5 段階すべて ✓ になることを確かめます。
]
#fstep(5, [領域を取り込む])[
  #btn[エリア編集] で UAM を選び、#btn[スキャナから読出し] で UAM に書き込まれているエリアを読み出して、#btn[モニタに反映] を押します。安全領域モニタに領域が描かれれば完了です。
]
#fstep(6, [3D モデルを登録する（任意）])[
  #btn[機器設定] の「3D モデル（STEP）」で、ロボットと UAM の STEP ファイルを読み込みます。
]

== 実行だけする PC への配置 <sec-deploy>

ビルドした PC とは別の PC（パネル PC など）でサーバーを動かす場合は、ビルド結果のフォルダをまとめてコピーします。開発用のツール（Visual Studio、vcpkg、Flutter、micromamba）は要りません。

- Windows: #path[server/build/Release/] から、#path[uam_hmi.exe]、#path[web/] フォルダ、OpenCASCADE の DLL（`TK*.dll` など、ビルド時にコピーされたもの）をまとめてコピーします。#path[uam_hmi_tests.exe] と `.lib`／`.exp`／`.pdb` は要りません。
- Windows のコピー先には、Microsoft Visual C++ 再頒布可能パッケージ（x64）が必要です。Microsoft の配布ページからインストーラーで入れます。#path[uam_hmi.exe] と OpenCASCADE の DLL が、そのランタイム（`msvcp140.dll`、`vcruntime140.dll`）を使います。
- Linux: #path[server/build/uam_hmi] と #path[web/] をコピーし、コピー先には apt で `libprotobuf` と OpenCASCADE の実行用パッケージ（`-dev` を入れておけば確実）を入れます。
- 配布するときは、#path[LICENSE] と #path[NOTICE] も一緒に渡してください（@sec-license）。

#note[
  開発ツールのない PC への配置は、まだ確認していません（@sec-not-verified）。
]

== 動作確認した環境 <sec-verified>

#verified-env

確認した内容は次のとおりです。

#verified-items

== 確認していない事項 <sec-not-verified>

次の事項は、#verified-date の時点で確認していません。使う前に、納入先で確認してください。

#not-verified

#warn[
  Ubuntu 22.04／ROS 2 Humble は対象の環境で、その版（GCC 11、protobuf 3.12、OpenCASCADE 7.5）に合わせて書いていますが、ビルドはまだ確認していません。初めてビルドするときは @sec-notes の注意点を確認してください。
]
