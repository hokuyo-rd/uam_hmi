// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
#import "utils.typ": *

= サーバーの実装 <sec-server>

サーバーは C++17 で書かれ、名前空間 `uam`（通信・API）と `area`（領域の計算）に分かれています。ヘッダーは #path[server/include/uam_hmi/]、実装は #path[server/src/] にあり、ファイル名は 1 対 1 で対応します。

== スキャナとの通信（protocol／client／socket）

`Client` は UAM 1 台との TCP 接続です。北陽電機の通信仕様書（UAM-05LPA: C-64-00132、UAM-05LECA: C-64-00204）の読み取り専用コマンドだけを実装しています。

#figure(
  stable(
    columns: (auto, 1fr),
    [*コマンド*], [*用途*],
    [`VR00`], [機種・ファームウェア・シリアル。接続直後に必ず送る（仕様）],
    [`AR00`], [スキャン 1 回分（安全ブロック＋1081 点の距離）],
    [`AR02`／`AR03`], [連続取得の開始と停止],
    [`YR`], [設定済みゾーンの境界（1081 点）。エリア番号とゾーン種別を指定する],
  ),
  caption: [使用するコマンド],
)

- フレームは `STX + 長さ(4) + コマンド + CRC16(KERMIT, 4) + ETX` です（`buildFrame`／`parseFrame`）。
- スキャン応答の機種は、安全ブロックの長さで判別します（LP: 39 文字、LPA: 71 文字、LECA: 119 文字）。VR00 の機種名ではなく、応答の形で解釈を選ぶので、同じコードで 3 機種を読めます（`parseScan`）。
- YR の値の最上位ビットは距離ではなくフラグです（ゾーンの角のステップに立つ）。`0xFFFC` 未満の値は下位 15 ビットだけを使います。
- スキャナが拒否した応答は `StatusError`（コード付き）、通信の失敗は `Error` として投げます。`explain()` は、0x66（設定未完了）と 0x73（設定モード）に対処法付きの日本語を返します。
- 接続は 4 回まで、1 秒おきに再試行します。UAM-05LPA はアイドル時に約 10 秒ごとに Ethernet をリセットするためです。スキャナ自身が拒否した場合（0x66 など）は再試行しません。

== センサーの抽象化（Sensor）

`Sensor` はスキャンの取得元を表すインターフェースで、実機の `Client` とシミュレータの `Sim` が実装しています。ワーカーはこのインターフェースだけを使うので、別の取得元（たとえば ROS 2 のトピック）を足すときは `Sensor` を実装するだけで済みます（@sec-extend）。

#listing(title: "include/uam_hmi/client.hpp（抜粋）")[```cpp
class Sensor {
 public:
  virtual void open(const std::function<bool()>& keepGoing) = 0;
  virtual void close() = 0;
  virtual Version version() const = 0;
  virtual Scan scan() = 0;
  virtual void stream(const std::function<bool()>& keepGoing,
                      const std::function<void(const Scan&)>& fn) = 0;
  virtual std::vector<int> readZone(int area, const std::string& zone) = 0;
};
```]

`Sim` は、ロボットの周囲 8 m × 5 m の部屋（x −3000〜5000 mm、y ±2500 mm）、周回する人、固定の柱を、取付位置から見た距離として計算します。表示中のエリアは 4 秒ごとに切り替わり、検出は領域との幾何計算で求めます。

== ワーカー（worker）

`Worker` は UAM 1 台につき 1 つのスレッドです。接続を保ち、最新の状態を `Snapshot` として持ちます。`Snapshot::seq` は内容が変わるたびに増え、配信側はこれを見て変化したものだけを送ります。

#figure(
  stable(
    columns: (auto, 1fr),
    [*取得方式（mode）*], [*動き*],
    [`auto`（既定）], [AR00 を 60 ms ごとに送る。AR00 が 0x66／0x73 以外の理由で拒否されたら AR02 に切り替える],
    [`single`], [AR00 だけを使う],
    [`continuous`], [AR02 の連続取得だけを使う],
  ),
  caption: [取得方式],
)

- 通信が切れたら 1 秒待って接続し直します。スキャナが拒否している間（0x66 など）は、接続を保ったまま 1 秒おきに再試行します。
- スキャナからの領域の読出し（YR）のように接続を使う処理は、`Worker::run()` でワーカーのスレッドに渡します（ジョブ）。連続取得中は、ジョブが来るとストリームを止め、ジョブを実行してから再開します。ジョブの待ち時間は最大 30 秒です。
- 侵入点の強調には、スキャナが返す検出範囲（LPA／LECA）を優先して使います。返さない機種（LP）では、領域との幾何計算（連続 3 ステップ以上）で求めます。
- 表示中の領域で防護 1 に点が入っているかと、スキャナの OSSD の状態が食い違うと、`zoneMismatch` を立てます。画面はこれを「領域とスキャナの設定が異なる可能性」として表示します。

#policy[
  1 台の UAM への接続は、ワーカーの 1 本だけにしてください。画面からの要求はすべてワーカーを通します。接続診断（Diagnose）だけは独立した接続を使うため、モニタ中の UAM を診断すると、一時的に接続が競合することがあります。
]

== 領域（area）

`area::Set` が 1 台分の領域（エリアの集まり）、`area::Area` がエリア、`area::Zone` がゾーン（多角形）です。座標はセンサー基準の mm です（@sec-formats）。

- `polygonToProfile()` は多角形を、1081 ステップそれぞれの境界までの距離に変換します。スキャナの領域と同じ表現で、侵入判定と XML の出力に使います。辺に重なる光線は、内側として扱います（安全側）。
- `profileToPoints()` は逆に、距離の列を原点を通る多角形にします（2 mm の許容で頂点を間引く）。YR や XML から読んだ領域に使います。
- `validate()` は、上限距離、死角の頂点、原点を含まない形、エリア番号の範囲と重複、動作モードの混在、防護 1 の警告 1 からのはみ出しを検査し、日本語のメッセージを返します。

== Project Designer XML（pdxml）

XML の出力は、新規作成なら一から組み立て、開いた XML を直した場合は#tsuyo[その文書自体を部分的に書き換えます]。

- 修正していないエリア・ゾーン、応答時間・最小検出幅、知らない要素はそのまま残ります。
- 修正したゾーンでも、形が変わらなかった方向（ステップ）は、元の XML の値をそのまま使います（`zoneProfile`）。
- エリアの削除・番号変更・コメント変更、ゾーンの追加・削除にも対応し、必要ならエリアを番号順に並べ直します。
- 動作モードの混在（防護 2 と警告）は Project Designer が受け付けないため、出力しません（`blocked`）。
- 形式の規定により、90 mm 未満のステップは 0 にします。LECA の防護 3〜5・警告 3〜4 は形式に定義がないため出力しません。

XML の操作には pugixml を、空白をそのまま保つ設定（`parse_ws_pcdata`）で使っています。

== 3D モデル（model）

`tessellateStep()` は STEP を読み、表示用の三角形の集まりにします。OpenCASCADE がないビルドでは、`stepSupported()` が `false` を返し、アップロードは「使えません」で終わります。

#flow([STEP 読込 \ XCAF], [葉の部品を列挙 \ 位置と色], [メッシュ化 \ 三角形数の上限], [面ごとに色を解決 \ RWMesh], [保存 \ model\_\*.mesh])

- 位置と色は `XCAFPrs_DocumentExplorer`（葉の部品）と `RWMesh_FaceIterator`（面ごとの色）で求めます。色が部品・ボディ・面のどこに付いていても反映されます。
- 三角形数の上限はロボット 40,000、UAM 8,000 です。最初は対角線の 0.05 % の精度でメッシュ化し、上限を超えるたびに距離の精度を 2 倍、角度の精度を 1.4 倍（最大 1.2 rad）に粗くします（最大 8 回）。細かい面が多いモデルは、面ごとに最低限の三角形が要るため、これでも上限を下回らないことがあります。その場合は最後に `simplifyMesh()` で、近い頂点を格子ごとにまとめて三角形を減らします（頂点クラスタリング。格子を少しずつ大きくし、上限を下回ったところで止める。色と面の向きは保つ）。
- 北陽電機の UAM の CAD は、y が上、z が正面、原点が底面の中心です。UAM のモデルを初めて読み込んだとき、位置合わせが 0 のままなら roll 90°、yaw 90°、z −65 mm を入れます（`hokuyoScannerPose`）。

== API の処理（service）と gRPC-Web（grpc_web）

`Service` は API の各 RPC に対応する関数を持ちます。設定、UAM ごとの領域、ワーカー、3D モデルを保持し、1 つのミューテックスで守ります。設定を変えるとワーカーを作り直します。古いワーカーはロックの外で止めます。

`grpc_web.cpp` は cpp-httplib の上で gRPC-Web を実装しています。詳しくは @sec-api を見てください。HTTP のスレッドは 32 本です（#path[src/httplib_config.hpp]）。開いている StreamScans 1 本につき 1 本を使うので、同時に開くブラウザが多い場合は増やしてください。
