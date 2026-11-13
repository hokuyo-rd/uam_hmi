// SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
// SPDX-License-Identifier: Apache-2.0
//
// UAM HMI ユーザーマニュアル（画面の使い方とトラブルシューティング）
//   typst compile uam_hmi_users_manual.typ
// 日本語フォントは原ノ味フォント（Harano Aji）を推奨（Ubuntu: sudo apt install fonts-haranoaji）。
#import "utils.typ": *

#set document(title: "UAM HMI ユーザーマニュアル", author: "HOKUYO AUTOMATIC CO., LTD.")
#set text(font: (..mincho, ..gothic), size: 10pt, lang: "ja")

#set page(
  paper: "a4",
  margin: (x: 25mm, y: 28.5mm),
  header: context {
    let page_num = counter(page).at(here()).first()
    if here().page-numbering() == "1" {
      let chapter = query(heading.where(level: 1))
        .filter(h => counter(page).at(h.location()).first() <= page_num)
        .at(-1, default: none)
      let section = query(heading.where(level: 2).before(here())).at(-1, default: none)
      if chapter != none {
        let chap_idx = counter(heading).at(chapter.location()).at(0)
        if chap_idx > 0 {
          let left_header = if section != none {
            let sect_nums = counter(heading).at(section.location())
            if sect_nums.at(0) == chap_idx {
              [#numbering(section.numbering, ..sect_nums.slice(0, 2)) #section.body]
            }
          }
          set text(font: gothic, weight: "bold", size: 9pt)
          stack(
            spacing: 4pt,
            grid(
              columns: (1fr, 1fr),
              align(left, left_header),
              align(right, [#numbering(chapter.numbering, chap_idx) #chapter.body]),
            ),
            line(length: 100%, stroke: 0.5pt),
          )
        }
      }
    }
  },
  footer: context {
    let pattern = here().page-numbering()
    if pattern != none {
      if pattern == "i" { align(center, counter(page).display()) } else { align(center, counter(page).display("1 / 1", both: true)) }
    }
  },
)

#set par(leading: 0.65em, spacing: 0.65em, first-line-indent: 1em, justify: true)

#show link: set text(fill: blue.darken(20%))
#show ref: it => {
  let el = it.element
  if el != none and el.func() == heading {
    let loc = el.location()
    link(loc, text(fill: blue.darken(20%))[#numbering(el.numbering, ..counter(heading).at(loc))#el.body])
  } else {
    text(fill: blue.darken(20%), it)
  }
}

#set heading(numbering: "1.1.1  ", supplement: none)
#show heading: it => {
  set text(font: gothic, weight: "bold")
  block(it, above: 1.5em, below: 1em)
}
// 章はページの頭から始める
#show heading.where(level: 1): it => {
  pagebreak(weak: true)
  it
}

#show figure.where(kind: table): set block(breakable: true)
#show figure.where(kind: "errorcard"): set block(breakable: true)
#show figure.where(kind: "errorcard"): set block(above: 1em, below: 1em)
#show table: set par(justify: false, first-line-indent: 0em)
#set figure(numbering: "1")
#show figure.caption: set text(size: 9pt)

// 用語の一覧: 項目ごとに段落を分け、見出し語を太字にする
#show terms.item: it => block(above: 0.5em, below: 0.5em, {
  set par(first-line-indent: 0em, hanging-indent: 1em)
  text(font: gothic, weight: "bold", it.term)
  [: ]
  it.description
})
#show raw.where(block: false): set text(font: mono, size: 1em)
#show raw.where(block: true): set par(first-line-indent: 0em, justify: false)


// --- タイトルページ ---
#align(center)[
  #v(2cm)
  #text(size: 24pt, font: gothic, weight: "bold")[
    UAM HMI \
    ユーザーマニュアル
  ]
  #v(0.5cm)
  #text(size: 13pt)[画面の使い方とトラブルシューティング] \
  #text(size: 13pt)[Software Version 0.1.0 / Document Version 0.1.0]
  #v(6cm)
  #datetime.today().display("[year]年[month]月[day]日") \
  #v(0.3cm)
  HOKUYO AUTOMATIC CO., LTD.
]

#pagebreak()

#set page(numbering: "i")
#counter(page).update(1)
#outline(indent: auto, target: heading)
#pagebreak()

#set page(numbering: "1")
#counter(page).update(1)

#include "u1_intro.typ"
#include "u2_screen.typ"
#include "u3_monitor.typ"
#include "u4_editor.typ"
#include "u5_settings.typ"
#include "u6_designer.typ"
#include "u7_trouble.typ"

#set heading(numbering: "A.1.1  ")
#counter(heading).update(0)
#include "u_appendix.typ"
