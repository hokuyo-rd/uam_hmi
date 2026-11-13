// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
#import "utils.typ": *

= 画面の実装 <sec-frontend>

画面は Flutter Web で、#path[frontend/lib/] にあります。状態管理には Flutter 標準の `ChangeNotifier` と `ValueNotifier` だけを使い、追加の状態管理パッケージは使っていません。

== ファイルの構成

#figure(
  stable(
    columns: (auto, 1fr),
    [*ファイル*], [*役割*],
    [`main.dart`], [アプリと画面の骨組み（サイドバー、見出し、管理者モード、ページの切り替え）],
    [`app_model.dart`], [アプリの状態。サーバーとの通信、設定・フレーム・領域・3D モデルの保持],
    [`monitor_page.dart`], [安全領域モニタ。状態カード、画面の保存と録画],
    [`view2d.dart`／`view3d.dart`], [モニタの 2D 上面図と 3D 表示],
    [`editor_page.dart`], [エリア編集の画面（ツールバー、エリア一覧、右側のツール）],
    [`editor_model.dart`], [エリア編集の状態。編集操作、下書きの保存、XML／JSON の入出力],
    [`zone_canvas.dart`], [エリア編集の図（頂点の操作、実測点の重ね表示）],
    [`settings_page.dart`], [機器設定と接続診断、3D モデルの登録],
    [`plan_view.dart`], [上面図の座標変換、グリッド・目盛・ラベルの描画],
    [`geometry.dart`], [座標系の変換、モデルの姿勢の行列、凸包],
    [`palette.dart`], [色の定義（ゾーンの色、状態の色）],
    [`capture.dart`], [画面全体の取り込み],
    [`web_io.dart`], [ファイルの選択と保存、ブラウザの保存領域],
    [`gen/`], [proto から生成したコード（編集しない）],
  ),
  caption: [画面のソース],
)

== 状態とサーバーとの通信（AppModel）

`AppModel` が画面全体の状態です。gRPC-Web のチャネルは、画面を配信したのと同じオリジン（ホストとポート）に向けて作ります。

- 起動時に `GetConfig`、UAM ごとの `GetAreas`、3D モデルの `GetMesh` を呼びます。
- `StreamScans` を呼び続け、受け取ったフレームを `frames` に入れます。配信が終わると呼び直し、失敗すると 1 秒待って再試行します。サーバーに届かない間は、画面上部に接続できない旨を表示します。
- フレームが届くたびに `frameTick`（`ValueNotifier`）を進めます。描画（`CustomPainter`）と状態カードはこれを見て再描画します。画面の構成が変わるとき（ページの切り替え、設定の保存など）は `notifyListeners()` を使います。
- 3D モデルは `revision` が変わったときだけ取り直します。`sceneRevision` は 3D 表示の作り直しの合図です。

#tip[
  エラーの文言は `errorText()` で取り出します。サーバーが返す grpc-message はパーセントエンコードされた日本語なので、ここで元に戻しています。
]

== 2D 上面図

`PlanView` は、ワールド座標（mm）と画面の座標を変換します。画面の上が +x（前方）、左が +y（左）です。モニタはロボット基準、エリア編集はセンサー基準で同じ部品を使います。

- 測距点は `Canvas.drawRawPoints` でまとめて描きます。検出範囲に入った点は、防護（赤）・警告（橙）で色を変えます。
- マウスホイールの拡大・縮小は 1 ノッチあたり約 5 % です（`PlanView.wheelFactor`）。タッチではピンチで拡大・縮小、ドラッグで移動します。

== 3D 表示

#figure(image("img/monitor_3d.png", width: 90%), caption: [3D 表示（UAM の STEP モデルを読み込んだ状態）])

3D 表示は 3D エンジンを使わず、`CustomPainter` で描いています（ペインタのアルゴリズム）。どのブラウザでも、ネットワークなしで動きます。

- ロボットと UAM（STEP のメッシュ、または仮の図形）を三角形の集まり（`TriangleSoup`）にします。陰影は三角形ごとに一度だけ計算します。
- 三角形を投影して奥から順に並べ、`Canvas.drawVertices` の 1 回で描きます。視点が変わらない間は、並べ直した結果を使い回します（`_SceneCache`）。フレームの更新ではやり直しません。
- 防護・警告の「幕」（床からスキャナの高さまで）は半透明なので、別に並べて動かない部分の上に重ねます。
- 仮の図形は `addPlaceholderRobot()` で作っています。ロボットの STEP を読み込むと置き換わります。

#note[
  三角形数が多いと、視点を動かしたときの並べ直しが重くなります。サーバーが変換時に三角形数を抑えているのはこのためです（@sec-server）。
]

== エリア編集

#figure(image("img/editor.png", width: 90%), caption: [エリア編集])

`EditorModel` が、選んでいる UAM の領域を編集します。座標はセンサー基準です。

- 変更のたびに、下書きをブラウザの保存領域（`localStorage`、キー `uamHmi.draft.<UAM の ID>`）に保存します。ページを離れても、保存していない編集は次に開いたときに戻ります。
- 変更から 150 ms 後に `Validate` を呼び、チェック結果と Project Designer に必要な設定を表示します。
- #btn[モニタに反映] は `SaveAreas`、#btn[XML を保存] は `ExportXml` の結果をダウンロードします。XML を開いて直した場合は、開いたときの XML を一緒に送り、修正した部分だけを書き換えてもらいます（@sec-server）。
- 「保存済み」かどうかは、領域の内容から作った文字列（`sig`）を、保存時のものと比べて判断します。

== 機器設定

#figure(image("img/settings.png", width: 90%), caption: [機器設定（UAM の 3D モデルを読み込んだ状態）])

機器設定は、`AppModel.config` を複製した `pb.Config` を編集し、#btn[保存して接続し直す] で `UpdateConfig` に送ります。サーバーは設定を保存してワーカーを作り直すので、接続先や取付位置の変更がすぐに反映されます。

- 未設定の入れ子のメッセージ（例: `scanner_model`）は、読むと書き換えられない既定値になります。書き換える前に `ensure…()`（例: `cfg.ensureScannerModel()`）で実体を作ってください。
- #btn[STEP を読み込む] は、選んだファイルをすぐに `UploadModel` で送ります。位置合わせの欄は、#btn[保存して接続し直す] を押すまで送りません。
- #btn[外形をモデルから作る] は、ロボットのメッシュを位置合わせのとおりに置き、上から見た凸包を外形にします（`convexHull`）。

== 画面の保存と録画

`MaterialApp` の `builder` で、アプリ全体を `RepaintBoundary`（`screenKey`）で包んでいます。そのため、サイドバーやダイアログを含む画面全体を取り込めます。

- 画面の保存: その時点の画面を、表示と同じ解像度の PNG にします。
- 録画: 200 ms ごとに横 960 ピクセルの PNG として取り込み（最長 600 コマ = 2 分）、止めたときに GIF にまとめます。まとめる間も画面が固まらないよう、1 コマごとに処理を譲ります。

== 色と管理者モード

色は #path[palette.dart] にまとめています。ゾーンの種類ごとの色（`kindColors`）と、UAM の状態の色（`stateColor`）もここにあります。

管理者モードは、エリア編集と機器設定を表示するかどうかを切り替えるだけです。パスワードや権限の確認はありません（@sec-notes）。
