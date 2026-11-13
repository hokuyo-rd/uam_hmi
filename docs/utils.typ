// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
// =============================================================
// utils.typ : UAM HMI 開発者マニュアル・ユーザーマニュアル 共通スタイル定義
// (hokuyo_navigation2 ユーザーマニュアルの書式に合わせている)
// =============================================================

// ---------- フォント ----------
// 原ノ味フォント（Ubuntu: fonts-haranoaji）を優先し、なければ Windows 標準の静的フォントを使う。
// Noto Sans JP の可変フォントは Typst で正しく描けないため候補に入れない。
#let mincho = ("Times New Roman", "Harano Aji Mincho", "BIZ UDMincho", "Yu Mincho")
#let gothic = ("Times New Roman", "Harano Aji Gothic", "BIZ UDGothic", "Yu Gothic")
#let mono = ("DejaVu Sans Mono", "Consolas", "Courier New")

// ---------- 配色 ----------
#let c-brand   = rgb("#00A1E9")   // 北陽電機ブルー
#let c-ink     = rgb("#1B1F23")
#let c-note    = rgb("#0B6BCB")   // 補足 (青)
#let c-tip     = rgb("#1F8A4C")   // ヒント (緑)
#let c-warn    = rgb("#B7791F")   // 注意 (橙)
#let c-danger  = rgb("#C62828")   // 警告 (赤)
#let c-term-bg = rgb("#1E1E1E")   // 端末の背景
#let c-term-fg = rgb("#E6E6E6")   // 端末の文字

#let tsuyo(it) = {
  set text(font: gothic, weight: "bold")
  it
}

// ---------- 端末・コード ----------
// 入力するコマンドやファイルの中身を示すブロック。改ページで分断しない。
#let terminal(it) = block(
  fill: luma(240),
  inset: 8pt,
  radius: 2pt,
  width: 100%,
  breakable: false,
  stroke: 0.5pt + luma(210),
  text(font: mono, size: 8.5pt, it),
)

// 長いソースや設定ファイル。ページをまたいでよい。
#let listing(it, title: none) = block(
  fill: luma(246),
  inset: 8pt,
  radius: 2pt,
  width: 100%,
  breakable: true,
  stroke: 0.5pt + luma(210),
  {
    if title != none {
      text(font: gothic, weight: "bold", size: 8pt, fill: luma(90), title)
      v(3pt, weak: true)
    }
    text(font: mono, size: 8pt, it)
  },
)

// ---------- コールアウト ----------
#let _callout(body, label: "", accent: black, icon: "") = block(
  width: 100%,
  inset: (left: 9pt, right: 9pt, top: 7pt, bottom: 7pt),
  radius: 2pt,
  fill: accent.lighten(93%),
  stroke: (left: 2.5pt + accent),
  breakable: true,
  {
    text(font: gothic, weight: "bold", size: 9pt, fill: accent.darken(10%))[#icon #label]
    v(3pt, weak: true)
    set text(size: 9.5pt)
    set par(first-line-indent: 0em)
    body
  },
)

#let note(body)   = _callout(body, label: "補足",   accent: c-note,   icon: "ℹ")
#let tip(body)    = _callout(body, label: "ヒント", accent: c-tip,    icon: "✓")
#let warn(body)   = _callout(body, label: "注意",   accent: c-warn,   icon: "▲")
#let danger(body) = _callout(body, label: "警告",   accent: c-danger, icon: "■")

// 設計方針を言い切るための囲み。
#let policy(body) = block(
  width: 100%,
  inset: (left: 11pt, right: 11pt, top: 9pt, bottom: 9pt),
  radius: 3pt,
  fill: c-brand.lighten(94%),
  stroke: 1.2pt + c-brand,
  breakable: true,
  {
    text(font: gothic, weight: "bold", size: 9.5pt, fill: c-brand.darken(35%))[◆ 設計方針]
    v(4pt, weak: true)
    set text(size: 9.5pt)
    set par(first-line-indent: 0em)
    body
  },
)

// ---------- インライン部品 ----------
// 画面のボタン名   例: #btn[モニタに反映]
// 行の高さを変えないよう inset は横だけにし、縦は outset で囲む。
#let _btn(body) = box(
  inset: (x: 3.5pt, y: 0pt),
  outset: (y: 2pt),
  radius: 2pt,
  fill: luma(246),
  stroke: 0.4pt + luma(175),
  text(font: gothic, size: 0.85em, weight: "bold", fill: luma(40), body),
)
#let btn(body) = [#h(1.5pt, weak: true)#_btn(body)#h(1.5pt, weak: true)]

// ファイルパス
#let path(body) = box(text(font: mono, size: 0.9em, fill: rgb("#5A3E85"), body))

// ---------- 表 ----------
#let stable(columns: auto, ..cells) = table(
  columns: columns,
  inset: 6pt,
  align: left + horizon,
  fill: (x, y) => if y == 0 { c-brand.lighten(90%) } else { none },
  stroke: (x, y) => if y == 0 { (bottom: 1.2pt + c-brand) } else { (bottom: 0.3pt + luma(200)) },
  ..cells,
)

// ---------- 図 ----------
// 横方向のステップ図   #flow("取得", "変換", "表示")
#let flow(..steps, accent: c-brand) = {
  let items = steps.pos()
  let cells = ()
  let cols = ()
  for (i, s) in items.enumerate() {
    if i > 0 {
      cols.push(auto)
      cells.push(box(inset: (x: 4pt), text(fill: accent, size: 11pt)[→]))
    }
    cols.push(auto)
    cells.push(box(inset: (x: 7pt, y: 6pt), radius: 3pt, fill: accent.lighten(88%), stroke: 0.6pt + accent.lighten(30%), s))
  }
  set text(font: gothic, size: 8.5pt)
  align(center, box(grid(columns: cols, align: horizon, gutter: 0pt, ..cells)))
}

// 構成図の箱
#let node(body, accent: c-brand, width: auto) = box(
  width: width,
  inset: (x: 8pt, y: 7pt),
  radius: 3pt,
  fill: accent.lighten(90%),
  stroke: 0.8pt + accent.lighten(20%),
  align(center, text(font: gothic, size: 8.5pt, body)),
)

// 構成図の矢印とその説明
#let arrow(label: none, dir: "→") = align(center + horizon, stack(
  spacing: 2pt,
  text(fill: c-brand.darken(20%), size: 13pt, dir),
  if label != none { text(font: gothic, size: 7pt, fill: luma(90), label) },
))

// 縦方向の手順   #fstep(1, [タイトル])[本文]
#let fstep(n, title, body) = block(
  width: 100%,
  above: 0.9em,
  below: 0.9em,
  grid(
    columns: (16pt, 1fr),
    gutter: 7pt,
    align: (center + top, left + top),
    move(dy: -1.5pt, box(width: 15pt, height: 15pt, radius: 50%, fill: c-brand, inset: 0pt,
      align(center + horizon, text(font: gothic, size: 8pt, weight: "bold", fill: white, str(n))))),
    {
      set par(first-line-indent: 0em, justify: true, leading: 0.7em)
      block(below: 0.55em, text(font: gothic, weight: "bold", size: 9.5pt, title))
      set text(size: 9.5pt)
      body
    },
  ),
)

// ---------- ユーザマニュアル用 ----------
// 対処する人のバッジ   #role-user  #role-dev
#let _badge(label, accent) = box(
  inset: (x: 3.5pt, y: 0pt),
  outset: (y: 2pt),
  radius: 2pt,
  fill: accent.lighten(85%),
  stroke: 0.5pt + accent.lighten(40%),
  text(font: gothic, size: 8pt, weight: "bold", fill: accent.darken(25%), label),
)
#let c-user = rgb("#1F8A4C")
#let c-dev  = rgb("#6A3FA0")
#let role-user = _badge("利用者", c-user)
#let role-dev  = _badge("開発担当", c-dev)

// トラブルシューティングの1項目。<err-xxx> ラベルで参照できる。
//   #errorcard([題名], id: "T-01", who: (role-user,), symptom: [...], shown: [...],
//              cause: [...], fix: [...], verify: [...], level: "warn")
#let errorcard(
  title,
  id: none,
  who: (),
  symptom: none,
  shown: none,
  cause: none,
  fix: none,
  verify: none,
  level: "warn",
) = {
  let accent = if level == "danger" { c-danger } else if level == "info" { c-note } else { c-warn }
  figure(
    kind: "errorcard",
    supplement: none,
    numbering: _ => if id != none { id } else { "" },
    caption: none,
    block(
      width: 100%,
      breakable: true,
      radius: 3pt,
      stroke: 0.7pt + accent.lighten(35%),
      clip: true,
      inset: 0pt,
      {
        set align(left)
        set par(first-line-indent: 0em, justify: false)
        block(
          width: 100%,
          fill: accent.lighten(88%),
          inset: (x: 9pt, y: 6pt),
          sticky: true,
          grid(
            columns: (auto, 1fr, auto),
            gutter: 7pt,
            align: horizon + left,
            if id != none {
              box(inset: (x: 4pt, y: 1.5pt), radius: 2pt, fill: accent,
                text(font: mono, size: 7.5pt, fill: white, weight: "bold", id))
            } else { [] },
            text(font: gothic, weight: "bold", size: 10pt, fill: accent.darken(25%), title),
            who.join(h(3pt)),
          ),
        )
        block(
          width: 100%,
          inset: (x: 9pt, y: 7pt),
          {
            set text(size: 9.5pt)
            let row(lbl, body) = if body != none {
              grid(
                columns: (46pt, 1fr),
                gutter: 7pt,
                align: (right + top, left + top),
                text(font: gothic, weight: "bold", size: 8.5pt, fill: accent.darken(15%), lbl),
                body,
              )
              v(4pt, weak: true)
            }
            row("症状", symptom)
            row("画面表示", shown)
            row("原因", cause)
            row("対処", fix)
            row("確認", verify)
          },
        )
      },
    ),
  )
}

// 画面に出る文言をそのまま示す
#let msg(body) = box(
  inset: (x: 3pt, y: 0pt),
  outset: (y: 2pt),
  radius: 1.5pt,
  fill: rgb("#FDECEC"),
  text(font: gothic, size: 0.92em, fill: rgb("#8A1C1C"), body),
)
