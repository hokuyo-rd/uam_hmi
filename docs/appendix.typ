// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
#import "utils.typ": *

= ライセンス <sec-license>

UAM HMI は Apache License 2.0 で公開しています（#path[LICENSE]）。Copyright 2026 HOKUYO AUTOMATIC CO., LTD.

自分たちで書いたソースファイルの先頭には、次の SPDX の表示を入れています。新しいファイルにも同じ表示を入れてください。

#terminal[```
// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
```]

== 同梱している第三者のソフトウェア

#figure(
  stable(
    columns: (auto, auto, 1fr),
    [*名前*], [*ライセンス*], [*場所*],
    [cpp-httplib 0.18.3], [MIT], [#path[server/third_party/httplib/]],
    [pugixml 1.14], [MIT], [#path[server/third_party/pugixml/]],
    [nlohmann/json 3.11.3], [MIT], [#path[server/third_party/nlohmann/]],
    [Noto Sans JP], [SIL OFL 1.1], [#path[frontend/assets/fonts/]],
  ),
  caption: [同梱している第三者のソフトウェア],
)

== ビルドした実行ファイルを配布するとき

実行ファイルには、リポジトリに含まれないライブラリも組み込まれます。配布するときは、それらの表示も一緒に配ってください。

- Protocol Buffers（BSD 3-Clause）：サーバーに組み込まれる。
- Open Cascade Technology（LGPL 2.1 と OCCT の例外）：STEP を使う場合。conda-forge 版は共有ライブラリ（DLL）として配る。
- Flutter、Dart と各パッケージ（主に BSD 3-Clause）：画面のビルド結果の #path[assets/NOTICES] に一覧がある。

詳しくは #path[NOTICE] を見てください。

= 用語

/ UAM: 北陽電機の安全レーザースキャナ UAM-05LP／UAM-05LPA／UAM-05LECA。
/ エリア: スキャナに設定する、防護・警告ゾーンの組。外部入力で切り替える。1 始まりの番号で呼ぶ。
/ ゾーン: エリアの中の 1 つの領域（防護 1、警告 1 など）。
/ OSSD: 安全出力。防護ゾーンで検出すると OFF になる。
/ ステップ: 1 回のスキャンの中の測定方向。0.25° ごとに 1081 個。
/ プロファイル: ゾーンの境界を、ステップごとの距離の列で表したもの。
/ ワーカー: UAM 1 台との接続を受け持つサーバー内のスレッド。
/ gRPC-Web: ブラウザから gRPC を使うための、HTTP/1.1 上の方式。
/ STEP: CAD の形状データの標準形式（ISO 10303）。拡張子は `.step`／`.stp`。
