// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
#import "utils.typ": *

= 座標系とファイル形式 <sec-formats>

== 座標系

単位はすべて mm と度です。

/ センサー基準: 原点は UAM の光学中心（走査面の中心）。+x が正面、+y が左、+z が上です。領域のデータ（ゾーンの頂点）はこの座標で持ちます。
/ ロボット基準: +x が前方、+y が左、+z が上、床が z = 0 です。UAM の取付位置、ロボットの外形と 3D モデルはこの座標で持ちます。

UAM の取付位置 `mount` は、ロボット基準での位置 (x, y, z) と、z 軸まわりの向き `yaw_deg`（左回りが正）です。センサー基準の点 $p$ は、ロボット基準では次のようになります（#path[geometry.dart] の `toRobot`）。

$ p_"robot" = R_z ("yaw") p_"sensor" + (x, y, z) $

=== ステップと距離

UAM の 1 回のスキャンは 1081 点（ステップ）です。ステップ $i$ の向きは $(i - 540) times 0.25 degree$ で、0 が右後方 −135°、540 が正面、1080 が左後方 +135° です。後方の 90° は死角で、ゾーンの頂点を置けません。

距離が `0xFFFC`〜`0xFFFF` の値は特別な意味を持つ値で、距離ではありません（表示と判定から外します）。

=== 機種ごとの上限

#figure(
  stable(
    columns: (auto, auto, auto, auto),
    [], [*UAM-05LP*], [*UAM-05LPA*], [*UAM-05LECA*],
    [エリア数], [32], [128], [176],
    [ゾーン], [防護 1〜2、警告 1〜2], [防護 1〜2、警告 1〜2], [防護 1〜5、警告 1〜4],
    [防護の距離の上限], [5 m], [5 m], [5 m],
    [警告の距離の上限], [20 m], [30 m], [30 m],
    [スキャン応答の安全ブロック], [39 文字], [71 文字], [119 文字],
  ),
  caption: [機種ごとの違い],
)

エリア番号は表示器や Project Designer と同じ 1 始まりです。通信では 0 始まりなので、`client` で変換しています。

== 設定ファイル（config.json） <sec-config>

人が直接編集できる JSON です。#btn[保存して接続し直す] で画面から書き換えたときも、同じ形で保存されます。

#listing(title: "config.json の例")[```json
{
  "robot": {
    "name": "作業ロボット",
    "height_mm": 1500.0,
    "footprint": [[700.0, 500.0], [700.0, -500.0], [-700.0, -500.0], [-700.0, 500.0]],
    "model": { "file_name": "robot.step", "triangles": 38336, "revision": 1,
               "pose": { "x": 0, "y": 0, "z": 0, "roll_deg": 0, "pitch_deg": 0, "yaw_deg": 0, "scale": 1 } }
  },
  "scanner_model": { "file_name": "UAM-05LPA.STEP", "triangles": 10463, "revision": 1,
                     "pose": { "x": 0, "y": 0, "z": -65, "roll_deg": 90, "pitch_deg": 0, "yaw_deg": 90, "scale": 1 } },
  "scanners": [
    { "id": "front_left", "name": "左前 UAM", "mode": "auto", "simulate": "LPA",
      "mount": { "x": 700.0, "y": 500.0, "z": 200.0, "yaw_deg": 45.0 } },
    { "id": "rear_right", "name": "右後 UAM", "host": "192.168.0.10", "port": 10940, "mode": "auto",
      "mount": { "x": -700.0, "y": -500.0, "z": 200.0, "yaw_deg": -135.0 } }
  ]
}
```]

#figure(
  stable(
    columns: (auto, 1fr),
    [*項目*], [*内容*],
    [`scanners[].id`], [UAM の ID。英数字。領域のファイル名（`areas_<id>.json`）にも使う。空・重複・記号は不可],
    [`scanners[].host`／`port`], [実機の接続先。`port` の既定は 10940],
    [`scanners[].mode`], [取得方式（`auto`／`single`／`continuous`、@sec-server）],
    [`scanners[].simulate`], [`LP`／`LPA`／`LECA` を入れるとシミュレータで動く。空なら実機],
    [`robot.footprint`], [上から見たロボットの外形（ロボット基準）],
    [`robot.height_mm`], [仮の図形の高さ（3D 表示用）],
    [`model`／`scanner_model`], [3D モデル。`file_name`・`triangles`・`revision` はサーバーが書く。画面から変えられるのは `pose` だけ],
  ),
  caption: [設定ファイルの項目],
)

== 領域のファイル（uam-area/1） <sec-area-json>

UAM ごとの領域は #path[data/areas\_\<ID\>.json] に保存します。エリア編集で JSON として開く・保存する形式も同じです。

#listing(title: "uam-area/1 の例")[```json
{
 "format": "uam-area/1",
 "sensor": { "model": "UAM-05LPA", "mount": { "x": 0, "y": 0, "yaw_deg": 0 } },
 "areas": [
  { "number": 1, "name": "例：低速",
    "zones": {
     "protection1": { "points": [[0, -450], [600, -450], [600, 450], [0, 450]] },
     "warning1":    { "points": [[0, -600], [1500, -600], [1500, 600], [0, 600]] } } }
 ]
}
```]

- `number` は 1 始まりのエリア番号です。
- ゾーンの種類は `protection1`〜`protection5`、`warning1`〜`warning4` です。機種にないものは検査でエラーになります。
- 多角形は自動的に閉じます。スキャナの原点を含む形にしてください（スキャナから見て星形）。
- 座標は保存時に 0.1 mm に丸めます。

== Project Designer XML

UAM Project Designer 4.2.0 に同梱の「UAMProjectDesigner XML ファイルフォーマット」に従います。UAM HMI が読み書きする要素は次のとおりです。

#figure(
  stable(
    columns: (auto, 1fr),
    [*要素*], [*内容*],
    [`Area Type="NormalArea" Id`], [エリア。`Id` がエリア番号],
    [`AreaComment`], [エリアのコメント。英大文字と数字のみ、64 文字まで。それ以外の名前は `AREA<番号>` で出す],
    [`Region Type`], [`Protection1`／`Protection2`／`Warning1`／`Warning2`],
    [`Points`], [1081 ステップの距離（mm）をカンマ区切りで。90 mm 未満は 0],
    [`Vertices`], [頂点のあるステップ番号],
    [`OnDelay`／`OffDelay`], [応答時間（30 ms 単位）。新しく作った防護ゾーンに、指定したときだけ書く],
    [`MinDetectionWidth`], [最小検出幅のコード（φ30: 0、φ50: 1、φ70: 2、φ150: 3、φ40: 4）],
  ),
  caption: [扱う XML の要素],
)

それ以外の要素（`ScanSkipCount` や `NormalArea` 以外のエリアなど）は読み飛ばし、出力時は元の文書のまま残します。

== 3D モデル

=== 姿勢（ModelPose）

モデルの点 $p$ は、次の式でロボット基準（ロボットのモデル）またはセンサー基準（UAM のモデル）に置かれます。UAM のモデルは、さらに各 UAM の取付位置でロボット基準に移ります。

$ p' = R_z ("yaw") R_y ("pitch") R_x ("roll") (s p) + (x, y, z) $

`scale`（$s$）は CAD の単位を mm にする倍率です。0 は 1 として扱います。STEP の読込では OpenCASCADE が mm に変換するので、通常は 1 のままで構いません。

=== メッシュ（Mesh）

`GetMesh` が返すメッシュは、三角形をばらばらに並べた形です。

- `positions`: 三角形ごとに 3 頂点 × (x, y, z) を float32（リトルエンディアン）で並べたもの。モデル自身の座標（mm）です。
- `colors`: 三角形ごとの (r, g, b) を 1 バイトずつ。
- `triangles`: 三角形の数。
