#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let field(key) = meta.at(key, default: "")
  let jp(body) = text(top-edge: 0.95em, bottom-edge: 0.25em, oni-passage("ja", body))
  let ruled-heading(body) = block(width: 100%, inset: (x: 5pt, y: 2pt), stroke: 0.5pt, sticky: true, body)
  let guide(en, ja) = {
    set text(top-edge: 0.95em, bottom-edge: 0.25em)
    en
    linebreak()
    jp(ja)
  }
  let section-body(body, blank) = if body == none { v(blank) } else { body }
  set document(title: meta.title, author: (field("surname") + " " + field("given_name"),))
  set page(paper: "a4", margin: (top: 56pt, left: 56.7pt, right: 51.4pt, bottom: 62pt), footer: context align(center, text(size: 9pt, counter(page).display("- 1 -"))))
  set text(font: latin-serif, size: 10pt, lang: "en")
  set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 5pt, justify: false)
  set heading(numbering: "1.1")
  show heading: set text(size: 10pt, weight: "bold")
  show heading: set block(above: 9pt, below: 5pt, sticky: true)
  set figure(gap: 5pt)
  show figure: set block(above: 7pt, below: 7pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt)
  set table(align: left + top, inset: 4pt)
  show table.cell: set text(size: 9pt)
  show table.cell: set par(leading: 4.5pt)
  align(right, text(size: 9pt, jp[(様式)]))
  align(center, {
    set par(leading: 5pt)
    text(size: 12pt, jp[専攻分野及び研究計画])
    linebreak()
    text(size: 11pt)[Field of Study and Research Plan]
  })
  v(17pt)
  block(width: 100%, {
    set par(leading: 4pt, spacing: 1pt)
    grid(columns: (97pt, 1.2fr, 10pt, 1.2fr, 1fr), row-gutter: 2pt, align: center + bottom,
      grid.cell(rowspan: 2, align: left + top, pad(left: 9pt, [Name (in alphabet) #linebreak()#text(size: 8pt, jp[(氏名(ｱﾙﾌｧﾍﾞｯﾄ))])])),
      block(width: 100%, inset: (bottom: 2pt), text(size: 10pt, field("surname"))),
      [,],
      block(width: 100%, inset: (bottom: 2pt), text(size: 10pt, field("given_name"))),
      block(width: 100%, inset: (bottom: 2pt), text(size: 10pt, field("middle_name"))),
      grid.hline(start: 1, end: 2, stroke: 0.5pt),
      grid.hline(start: 3, stroke: 0.5pt),
      text(size: 9pt)[(Surname)], [], text(size: 9pt)[(Given name)], text(size: 9pt)[(Middle name)],
      grid.cell(align: left + top, pad(left: 9pt, [Nationality #linebreak()#jp[(国 籍)]])),
      grid.cell(colspan: 4, align: left + bottom, block(width: 100%, inset: (bottom: 3pt), field("nationality"))),
      grid.hline(start: 1, stroke: 0.5pt),
    )
  })
  v(15pt)
  block(width: 100%, stroke: (left: 0.6pt, right: 0.6pt), radius: 6pt, inset: (x: 5pt, y: 4pt), {
    set text(size: 8.5pt)
    set par(leading: 5pt, spacing: 4pt)
    align(center, [≪Guide for Creating a Field of Study and Research Plan Sheet/#jp[作成要領]≫])
    grid(columns: (14pt, 1fr), row-gutter: 5pt, align: left + top,
      [(1)], guide([As this sheet is one of the most important references for selection and university placement, outline your field of study and specify your research theme and plan in line with the following items 1 and 2. If plagiarism or fraud is discovered after selection, the selection will be cancelled retroactively.], [本様式は選考及び大学配置の重要な参考となるので、下記の項目1及び2に沿って専攻分野の概要及び研究計画の詳細を具体的に記入すること。なお、採用後に不正、盗用等が判明した場合は遡って採用を取り消す。]),
      [(2)], guide([This sheet must be typewritten or written in block letters. If possible, please write in Japanese.], [記入はタイプ又は楷書によるものとする。相当の日本語能力を有する者は日本語により記入すること。]),
      [(3)], guide([This sheet must be created within two pages. Additional materials may be attached if necessary. Both a single-side and dual-side printing will be acceptable.], [本様式は２ページ以内で作成すること。ただし必要な場合は別紙を付してもよい。印刷は片面印刷、両面印刷のどちらでも可。]),
    )
  })
  v(13pt)
  pad(x: 5pt, ruled-heading([1. Past and present field of study#jp[（これまでの専攻分野）]]))
  {
    set text(lang: meta.at("lang_code", default: "en"))
    section-body(slots.at("past-study", default: none), 137pt)
  }
  pad(x: 5pt, ruled-heading({
    [2. Research theme and plan in Japan#jp[（渡日後の研究テーマ及び研究計画）]]
    linebreak()
    text(size: 9pt)[Describe articulately the research theme and plan you wish to carry out in Japan. Specify particularly the ultimate goal(s) of your research in Japan.#jp[（日本において希望する研究テーマ及び研究計画を明確に記入すること。特に研究の最終目標を具体的に記入すること。）]]
  }))
  block(sticky: true, [(1) Research theme#jp[（研究テーマ）]])
  if meta.title != "" { text(lang: meta.at("lang_code", default: "en"), meta.title); v(35pt) } else { v(50pt) }
  block(sticky: true, [(2) Research plan#jp[（研究計画）]])
  text(lang: meta.at("lang_code", default: "en"), slots.body)
  if slots.bibliography != none {
    heading(numbering: none)[References]
    render-bib(slots.bibliography, size: 10pt)
  }
  if "appendix" in slots {
    pagebreak(weak: true)
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Appendix])
    slots.appendix
  }
}
