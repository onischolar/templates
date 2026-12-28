#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  let has(x) = x not in (none, "", [], [ ])
  let s(k) = slots.at(k, default: none)
  let m(k, default: "") = {
    let x = meta.at(k, default: default)
    if x == none { default } else { x }
  }
  let blind = m("is_blind", default: false)
  let grant = m("grant_type", default: "Starting Grant 2027")
  let part = m("part", default: "Part B1")
  let b1 = part == "Part B1"
  let authors = m("authors", default: ())
  let pi = if blind { "" } else if has(m("pi_name")) { m("pi_name") } else { authors.first(default: (:)).at("name", default: "") }
  let surname = if blind { "" } else { m("pi_surname") }
  let host = if blind { "" } else { m("host_institution") }
  let acronym = if blind { "" } else { m("acronym") }
  let title = m("title")
  let cv-keys = ("personal-details","education","current-positions","previous-positions","research-achievements","peer-recognition","career-breaks","other-contributions","cv")
  let filled = ("abstract","body","cross-panel","bibliography","appendix").any(k => has(s(k))) or cv-keys.any(k => has(s(k))) or has(pi) or has(host) or has(acronym) or has(m("duration_months")) or has(s("current-grants")) or has(s("pending-grants"))
  set document(title: title, author: if has(pi) { (pi,) } else { () })
  set page(paper: "a4", margin: (x: 2cm, top: 2cm, bottom: 1.5cm), numbering: "1",
    number-align: if grant == "Advanced Grant 2026" { center + bottom } else { right + bottom },
    header: text(font: ("Times New Roman",) + latin-serif, size: 11pt, grid(columns: (1fr, auto, 1fr), gutter: 8pt, align: (left,center,right),
      if has(surname) { emph(surname) }, if filled or has(title) { part }, acronym)))
  set text(font: ("Times New Roman",) + latin-serif, size: 11pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 1.7pt, spacing: 2pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none)
  let narrative(c) = {
    set par(first-line-indent: 1.2em)
    show heading: set par(first-line-indent: 0pt)
    c
  }
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(sticky: true, above: 12.7pt, below: 2pt)
  show heading.where(level: 2): set text(style: "italic")
  set figure(gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: image): set figure(supplement: [Figure], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [Table], numbering: "1")
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, justify: false)
  set math.equation(numbering: "(1)")
  let line-field(label, value) = if has(value) {
    grid(columns: (8pt, 1fr), gutter: 4pt, align: left + top, text("-"), [#label: #value])
  }
  let frame(body, min-height) = context {
    let w = 170mm - 10pt
    let ht = measure(block(width: w, body)).height + 10pt
    block(width: 100%, height: if ht > min-height { auto } else { min-height },
      breakable: ht > min-height, stroke: .5pt, inset: 5pt, body)
  }
  let grant-title = [ERC #grant]
  let part-title = if b1 { [Part I of the Scientific Proposal (max. 5 pages, references do not count towards the page limit).] }
    else { [Part II of the Scientific Proposal (max. 7 pages, references do not count towards the page limit).] }
  if b1 {
    if has(title) or filled {
      v(43pt)
      align(center)[
        #text(size: 12pt, weight: "bold", grant-title) #linebreak()
        #text(size: 12pt, weight: "bold", part)
        #if has(title) {
          v(12pt)
          text(size: 18pt, title)
        }
        #if has(acronym) {
          v(10pt)
          text(size: 18pt, acronym)
        }
      ]
      if has(pi) or has(host) or has(m("duration_months")) {
        v(20pt)
        text(weight: "bold", [Cover Page:])
        line-field([Name of the Principal Investigator (PI)], pi)
        line-field([Name of the PI’s Host Institution for the project], host)
        line-field([Proposal duration in months], m("duration_months"))
      }
      if has(s("abstract")) {
        v(32pt)
        frame(s("abstract"), 250pt)
      }
      if has(s("cross-panel")) {
        v(18pt)
        frame(s("cross-panel"), 72pt)
      }
    }
    if has(s("body")) {
      pagebreak(weak: true)
      heading(numbering: none, part-title)
      narrative(s("body"))
    }
  } else {
    if filled or has(title) {
      v(24pt)
      align(center)[
        #text(size: 12pt, weight: "bold", grant-title) #linebreak()
        #text(size: 12pt, weight: "bold", part) #linebreak()
        #text(size: 12pt, weight: "bold", style: "italic", [(not evaluated in Step 1)])
      ]
      if has(title) and not has(s("body")) {
        v(8pt)
        block(sticky:true, text(weight: "bold", title))
      }
      if has(s("body")) {
        v(9pt)
        heading(numbering: none, part-title)
        if has(s("abstract")) { s("abstract"); parbreak() }
        narrative(s("body"))
      } else if has(s("abstract")) { s("abstract") }
      if has(s("cross-panel")) { s("cross-panel") }
    }
  }
  if has(s("appendix")) { narrative(s("appendix")) }
  if has(s("bibliography")) {
    heading(numbering: none, [References])
    render-bib(s("bibliography"), size: 11pt, leading: 1.7pt, entry-spacing: 2pt)
  }
  let cv-section(label, key) = if has(s(key)) {
    block(sticky: true, above: 12.7pt, below: 2pt, strong(label))
    s(key)
  }
  let cv-major(label) = block(sticky: true, above: 12.7pt, below: 2pt, underline(strong(label)))
  if b1 and not blind and cv-keys.any(k => has(s(k))) {
    pagebreak(weak: true)
    heading(numbering: none, [Curriculum vitae and Track Record (max. 4 pages)])
    if ("personal-details","education","current-positions","previous-positions").any(k => has(s(k))) {
      cv-major([PERSONAL DETAILS])
      if has(s("personal-details")) { s("personal-details") }
      cv-section([Education and key qualifications], "education")
      cv-section([Current position(s)], "current-positions")
      cv-section([Previous position(s)], "previous-positions")
    }
    if has(s("research-achievements")) or has(s("peer-recognition")) {
      cv-major([RESEARCH ACHIEVEMENTS AND PEER RECOGNITION])
      cv-section([Research achievements], "research-achievements")
      cv-section([Peer recognition], "peer-recognition")
    }
    if has(s("career-breaks")) or has(s("other-contributions")) {
      cv-major([ADDITIONAL INFORMATION])
      cv-section([Career breaks, diverse career paths and major life events], "career-breaks")
      cv-section([Other contributions to the research community], "other-contributions")
    }
    if has(s("cv")) { s("cv") }
  }
  let id-table(body) = {
    set table(stroke: .45pt + luma(145), inset: (x: 4pt, top: 3pt, bottom: 7pt), fill: (x,y) => if y == 0 { luma(200) })
    show table.cell: set align(left + top)
    show table.cell.where(y: 0): it => {
      show strong: set text(weight: "regular")
      set text(style: "italic", weight: "regular")
      set align(center + horizon)
      it
    }
    set table(columns: (.85fr, 1.1fr, .95fr, .9fr, 1.05fr, 1.4fr))
    body
  }
  if not b1 and not blind and (has(s("current-grants")) or has(s("pending-grants"))) {
    pagebreak(weak: true)
    align(center)[
      #text(size: 12pt, weight: "bold", style: "italic", [Appendix: All current grants and on-going / submitted grant applications of the PI (Funding ID)]) #linebreak()
      #emph([Mandatory information (does not count towards page limits)])
    ]
    if has(s("current-grants")) {
      block(sticky:true, above:12.7pt, below:4pt, strong[Current research grants])
      id-table(s("current-grants"))
    }
    if has(s("pending-grants")) {
      block(sticky:true, above:20pt, below:4pt, strong[On-going / submitted grant applications])
      id-table(s("pending-grants"))
    }
  }
  if (b1 and not blind) and ("current-grants","pending-grants",).any(key=>slots.at(key,default:none) not in (none, "", [], [ ], ())) {
    let language=meta.at("lang",default:"en")
    let code=meta.at("lang_code",default:"en")
    let notice=if language in ("zh-TW","zh-HK","zh-Hant") { "當前和待批基金資訊在B2中。請選擇“B2 實施與基金資訊”檢視。" }
      else if code=="zh" { "当前和待批基金信息在B2中。请选择“B2 实施与基金信息”查看。" }
      else if code=="ja" { "The Funding ID tables are part of Part B2. Select “Part B2 (implementation and funding ID)” to include them." }
      else if code=="de" { "The Funding ID tables are part of Part B2. Select “Part B2 (implementation and funding ID)” to include them." }
      else { "The Funding ID tables are part of Part B2. Select “Part B2 (implementation and funding ID)” to include them." }
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
