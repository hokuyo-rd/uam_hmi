// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
#import "utils.typ": *
#import "verified.typ": *

= 開発環境の準備 <sec-setup>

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
    [OpenCASCADE 7.5〜8.0], [STEP モデル], [任意。なければ STEP の読込だけが無効になる],
  ),
  caption: [必要なソフトウェア],
)

HTTP サーバー（cpp-httplib）、XML（pugixml）、JSON（nlohmann/json）のライブラリは、#path[server/third_party/] に同梱しているので用意は要りません。

== Windows

Visual Studio 2022（「C++ によるデスクトップ開発」）と CMake を入れたうえで、次を用意します。

#fstep(1, [vcpkg と protobuf])[
  #terminal[```
  git clone https://github.com/microsoft/vcpkg $env:USERPROFILE\vcpkg
  & $env:USERPROFILE\vcpkg\bootstrap-vcpkg.bat -disableMetrics
  ```]
  protobuf は #path[build.ps1] が初回に `x64-windows-static-md` で入れます（約 20 分）。
]
#fstep(2, [Flutter])[
  #terminal[```
  git clone --depth 1 -b stable https://github.com/flutter/flutter.git $env:USERPROFILE\flutter
  & $env:USERPROFILE\flutter\bin\flutter.bat precache --web
  ```]
]
#fstep(3, [protoc-gen-dart（proto を変える場合）])[
  `protoc` は `winget install Google.Protobuf` で入れます。続けて `dart pub global activate protoc_plugin` を実行します。
]
#fstep(4, [OpenCASCADE（STEP を使う場合）])[
  conda-forge のビルド済みパッケージを、micromamba で #path[%USERPROFILE%\\occt-env] に入れます。#path[build.ps1] はこの場所にあれば自動で使い、必要な DLL を実行ファイルの横にコピーします。
  #terminal[```
  micromamba create -y -p $env:USERPROFILE\occt-env -c conda-forge "occt=8.0.1=novtk*"
  ```]
]

#tip[
  vcpkg の `opencascade` でも使えますが、ソースからのビルドに 1 時間以上かかります。ビルド済みパッケージのほうが数分で済みます。
]

== Ubuntu（WSL を含む）

Ubuntu では apt で揃います。WSL の Ubuntu も同じ手順です。

#terminal[```
sudo apt install g++ cmake make libprotobuf-dev protobuf-compiler
# STEP モデルを使う場合
sudo apt install libocct-data-exchange-dev libocct-ocaf-dev libocct-visualization-dev \
                 libocct-modeling-algorithms-dev libocct-modeling-data-dev libocct-foundation-dev
```]

Flutter は Linux でも入れられますが、画面のビルド結果（#path[frontend/build/web]）は OS に依存しません。Windows でビルドしたものをコピーして使えます。

#note[
  WSL では、ソースを WSL 側のファイルシステム（例: #path[\$HOME/uam_hmi]）に置いてビルドしてください。#path[/mnt/c] 上のままだと、ファイル入出力が遅くビルドに時間がかかります。WSL で起動したサーバーには、Windows のブラウザから `http://localhost:<ポート>/` で接続できます。
]

== ROS 2 Humble

#path[server/] は ament_cmake のパッケージを兼ねています。ament_cmake が見つかると ROS 2 パッケージとしてインストールし、見つからないと通常の CMake プロジェクトとしてビルドします（#path[server/CMakeLists.txt] の末尾）。ROS のトピック通信は行いません。

#terminal[```
cd ~/ros2_ws/src && ln -s /path/to/uam_hmi .
cd ~/ros2_ws && colcon build --packages-select uam_hmi
ros2 run uam_hmi uam_hmi --listen 0.0.0.0
```]

ビルド時に #path[frontend/build/web] があれば、実行ファイルの横（#path[lib/uam_hmi/web]）に一緒にインストールされます。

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
