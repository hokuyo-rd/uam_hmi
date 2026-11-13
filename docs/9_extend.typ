// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
#import "utils.typ": *

= 拡張の手引き <sec-extend>

== RPC を追加する

#fstep(1, [proto に定義を足す])[
  #path[proto/uam/v1/uam.proto] の `service UamService` に RPC を、必要ならメッセージを追加します。既存のフィールド番号は変えないでください。
]
#fstep(2, [サーバーに処理を書く])[
  `Service`（#path[service.hpp]／#path[service.cpp]）にメンバー関数を追加します。引数は要求のメッセージ、戻り値は応答のメッセージです。エラーは `RpcError(Code::..., "日本語の説明")` で投げます。C++ の proto コードは CMake が生成するので、手で作る必要はありません。
]
#fstep(3, [gRPC-Web の受け口に登録する])[
  #path[grpc_web.cpp] の `registerGrpcWeb()` で、`h["新しい RPC 名"] = unary(svc, &Service::新しい関数);` を加えます。
]
#fstep(4, [Dart のコードを作り直す])[
  #path[build.ps1] を実行すると #path[frontend/lib/gen/] が作り直されます（`protoc` と `protoc-gen-dart` が必要）。
]
#fstep(5, [画面から呼ぶ])[
  `AppModel.client` の同じ名前のメソッドを呼びます（例: `client.validate(...)`）。
]
#fstep(6, [テストを足す])[
  処理の中心が `area` などの部品にあれば、#path[server/test/tests.cpp] にテストを追加します。
]

#tip[
  サーバーストリーミングの RPC を足す場合は、`StreamScans` と同じように一定時間で終える作りにしてください。ブラウザは 1 本の応答を最後までメモリに持ち続けます（@sec-api）。
]

== スキャンの取得元を増やす（ROS 2 のトピックなど）

ワーカーは `Sensor` インターフェースだけを使います（@sec-server）。たとえば ROS 2 の `sensor_msgs/LaserScan` から表示したい場合は、次のようにします。

+ `Sensor` を実装したクラスを作る（`scan()`／`stream()` でトピックの最新値を返す。`readZone()` は対応しないなら `Error` を投げる）。
+ #path[config.json] と `Scanner` メッセージに取得元を表す項目を足す（現在の `simulate` と同じ考え方）。
+ `Service::apply()` の、センサーを作る関数（`sensor` ラムダ）で、その項目を見て新しいクラスを返す。
+ ROS 2 に依存するコードは、ament_cmake が見つかったときだけビルドする（#path[server/CMakeLists.txt] の `ament_cmake_FOUND` の分岐）。

#warn[
  ROS 2 に依存するコードを `uam_hmi_core` に入れると、ROS のない Windows でビルドできなくなります。別のライブラリかソースに分けてください。
]

== ネイティブの gRPC で公開する

`Service` は通信方式に依存しないので、gRPC（HTTP/2）の受け口も足せます。grpc++ をリンクし、生成したサービスの各メソッドから `Service` の同じ関数を呼びます。ポートは gRPC-Web と分けてください。

== 機種を増やす

新しい機種に対応するには、次の箇所を合わせて変えます。

#figure(
  stable(
    columns: (auto, 1fr),
    [*場所*], [*内容*],
    [`protocol.cpp`], [`kBlockKind`（安全ブロックの長さ）、`kLimits`、`parseScan()` の解釈],
    [`client.cpp`], [`readZone()` のゾーン種別の番号、`kindOf()`],
    [`area.cpp`], [`kLimits`（距離の上限、エリア数、ゾーン数）],
    [`editor_model.dart`], [`limits`],
    [`settings_page.dart`／`editor_page.dart`], [機種の選択肢],
  ),
  caption: [機種の追加で変える箇所],
)

== よく変える値

#figure(
  stable(
    columns: (auto, auto, 1fr),
    [*値*], [*場所*], [*内容*],
    [三角形数の上限], [`service.cpp` の `maxTriangles`], [ロボット 40,000、UAM 8,000],
    [UAM の初期姿勢], [`service.cpp` の `hokuyoScannerPose`], [roll 90°、yaw 90°、z −65 mm],
    [配信の周期と長さ], [`grpc_web.cpp` の `kStreamPeriod`、`kStreamLifetime`], [66 ms、20 秒],
    [HTTP のスレッド数], [`httplib_config.hpp`], [32],
    [取得の周期], [`worker.cpp` の `poll()`], [AR00 は 60 ms ごと],
    [仮のロボットの形], [`view3d.dart` の `addPlaceholderRobot`], [土台・柱・腕],
    [色], [`palette.dart`], [ゾーン・状態・画面の色],
    [録画], [`monitor_page.dart`], [200 ms ごと、最長 600 コマ、横 960 ピクセル],
  ),
  caption: [よく変える値と場所],
)

== コードを書くときの決めごと

- 利用者に見せる文言（エラー、画面の表示）は日本語で書きます。ソースのコメントと識別子は英語です。
- 新しいファイルの先頭には、ほかのファイルと同じ SPDX の表示（著作権者とライセンス）を入れます。
- サーバーは C++17 の範囲で書きます（Ubuntu 22.04 の GCC 11 でビルドできるように）。OpenCASCADE や protobuf の版で API が違う箇所は、版を見て書き分けます（@sec-notes）。
- 画面を変えたら `flutter analyze` で警告がないことを確かめます。
