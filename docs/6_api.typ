// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
#import "utils.typ": *

= API <sec-api>

API は #path[proto/uam/v1/uam.proto] で定義した gRPC サービス `uam.v1.UamService` です。画面もこの API だけを使っています。

== RPC の一覧

#figure(
  stable(
    columns: (auto, auto, 1fr),
    [*RPC*], [*要求 → 応答*], [*内容*],
    [`GetConfig`], [`GetConfigRequest` → `Config`], [設定を取得],
    [`UpdateConfig`], [`Config` → `Config`], [設定を保存してワーカーを作り直す。3D モデルは位置合わせだけを受け付ける],
    [`StreamScans`], [`StreamScansRequest` → `ScanFrame` の列], [変化したフレームを配信（サーバーストリーミング）],
    [`GetAreas`], [`GetAreasRequest` → `AreaSet`], [UAM の領域を取得],
    [`SaveAreas`], [`SaveAreasRequest` → `AreaSet`], [UAM の領域を保存し、モニタとワーカーに使う],
    [`ReadAreasFromScanner`], [要求 → `AreaSet`], [YR でスキャナの設定済み領域を読み出す],
    [`ImportAreaFile`], [要求 → 応答], [XML または JSON を `AreaSet` にする。XML なら元の文書も返す],
    [`ExportXml`], [要求 → 応答], [Project Designer 用 XML を作る。元の XML があれば部分的に書き換える],
    [`ExportJson`], [要求 → 応答], [uam-area/1 JSON を作る（画面は自前で組み立てているため未使用）],
    [`Validate`], [要求 → 応答], [領域を検査し、Project Designer に必要な設定を返す],
    [`Diagnose`], [要求 → 応答], [接続を診断する（TCP、VR00、AR00、AR02、YR）],
    [`UploadModel`], [要求 → `Config`], [STEP を変換して保存する（時間がかかる）],
    [`RemoveModel`], [要求 → `Config`], [3D モデルを外す],
    [`GetMesh`], [要求 → `Mesh`], [変換済みのメッシュを取得],
  ),
  caption: [UamService の RPC],
)

`AreaSet` の `Area.xml_index` は、開いた XML の中での位置です。新しいエリアは −1 です。`ExportXml` はこの値で、元の文書のどの要素に対応するかを判断します。

== 通信方式（gRPC-Web）

サーバーは HTTP/1.1 で `application/grpc-web+proto` を受け付けます。

- 要求: `POST /uam.v1.UamService/<RPC 名>`。本文は 1 つのフレーム（フラグ 1 バイト＋長さ 4 バイト（ビッグエンディアン）＋メッセージ）です。
- 応答: メッセージのフレームの後に、フラグ `0x80` のトレーラーのフレームが続きます。中身は `grpc-status:<コード>` と、エラー時の `grpc-message:<パーセントエンコードした UTF-8>` です。
- `application/grpc-web-text`（Base64）には対応していません。

エラーは gRPC のステータスコードで返します（@tab-codes）。メッセージは日本語です。

#figure(
  stable(
    columns: (auto, auto, 1fr),
    [*コード*], [*名前*], [*主な場面*],
    [3], [INVALID\_ARGUMENT], [設定の誤り、読めないファイル、STEP の変換失敗],
    [5], [NOT\_FOUND], [設定にない UAM、モデルがない],
    [12], [UNIMPLEMENTED], [知らない RPC、OpenCASCADE なしのビルドでの STEP],
    [13], [INTERNAL], [ファイルの保存に失敗],
    [14], [UNAVAILABLE], [UAM に接続できない（領域の読出し）],
  ),
  caption: [返すステータスコード],
) <tab-codes>

== スキャンの配信（StreamScans）

StreamScans は約 66 ms ごとに、前回から変わった UAM のフレームだけを送ります。1 回の呼び出しは 20 秒で正常終了し、画面はすぐに呼び直します。ブラウザは 1 本の応答を最後までメモリに持ち続けるので、終わりのない配信にはしていません。

`max_duration_ms` を指定すると、1 回の呼び出しをそれより短く終えます。どんなに短くても、まず現在のフレームを送ってから終えます。

#warn[
  セキュリティソフト（例: Sophos Intercept X）の中には、ブラウザの HTTP 応答を最後まで溜めてから渡すものがあります。この場合、20 秒の配信は 20 秒おきにまとめて届きます。画面は起動時に 2 秒だけ試しに受信し、最初のデータが 1 秒以内に届かなければ、`max_duration_ms: 1` の短い呼び出しを毎秒約 15 回繰り返す方式に切り替えます（#path[frontend/lib/app_model.dart] の `progressive`）。
]

== 他のプログラムから使う

同じ proto から作ったクライアントで、gRPC-Web として呼び出せます。手作業で確かめるだけなら、フレームを自分で組み立てて HTTP で送ることもできます。

#listing(title: "Python（標準ライブラリだけ）で GetConfig を呼ぶ例")[```python
import struct, urllib.request
body = b"\x00" + struct.pack(">I", 0)          # 空のメッセージ 1 フレーム
req = urllib.request.Request(
    "http://127.0.0.1:8080/uam.v1.UamService/GetConfig", data=body,
    headers={"Content-Type": "application/grpc-web+proto"})
print(urllib.request.urlopen(req).read())       # Config のフレーム + トレーラー
```]

#note[
  ネイティブの gRPC（HTTP/2）の受け口はありません。ROS 2 などから使う場合は、gRPC-Web のクライアントを使うか、`Service` を呼ぶ受け口を追加してください（@sec-extend）。
]
