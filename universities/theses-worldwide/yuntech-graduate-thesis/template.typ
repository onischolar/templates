#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let doctor = m("degree") == "doctor"
  let degree = if doctor {"博士"} else {"碩士"}
  let name = if meta.is_blind {""} else {meta.authors.map(a => a.name).first(default: "")}
  let private(k) = if meta.is_blind {""} else {m(k)}
  let eng-name = private("author_en")
  let sheet = (paper: "a4", margin: 30mm)
  let mark = align(center + horizon, pdf.artifact(image("assets/watermark.png", width: 153.75pt, alt: "國立雲林科技大學浮水印")))
  let center-line(t, font: zh-kai, size: 18pt, bold: false) = block(width: 100%, {
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 4pt, justify: false)
    align(center, text(font: font, size: size, weight: if bold {"bold"} else {"regular"}, t))
  })
  let seq(c) = if c.has("children") {c.children} else {(c,)}
  let body = slots.body
  let has-heads = seq(body).any(x => x.func() == heading)
  let work = body not in (none, [])
  let pgbreak() = pagebreak(weak: true)
  set document(title: meta.title, author: if name == "" {()} else {(name,)})
  set text(font: zh-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: "zh", region: "TW")
  set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: 8pt, spacing: 8pt)
  page(..sheet, header: none, footer: none, background: none, numbering: none, {
    set par(first-line-indent: 0pt, justify: false, leading: 6pt, spacing: 0pt)
    center-line("國立雲林科技大學" + m("department"))
    v(8pt)
    center-line(degree + "論文")
    v(8pt)
    center-line(m("department_en"), font: latin-serif)
    center-line([National Yunlin University of Science & Technology], font: latin-serif)
    center-line(if doctor {[Doctoral Dissertation]} else {[Master Thesis]}, font: latin-serif)
    v(1.3fr)
    center-line(meta.title)
    if m("title_en") != "" {center-line(m("title_en"), font: latin-serif)}
    v(1.6fr)
    center-line(name)
    if eng-name != "" {v(4pt);center-line(eng-name, font: latin-serif)}
    v(.7fr)
    center-line("指導教授：" + private("supervisor"))
    if private("supervisor_en") != "" {v(4pt);center-line("Advisor: " + private("supervisor_en"), font: latin-serif)}
    v(.8fr)
    center-line("中華民國 " + m("date"))
    if m("date_en") != "" {center-line(m("date_en"), font: latin-serif)}
  })
  if not meta.is_blind and has("recommendation") {
    page(..sheet, header: none, footer: none, numbering: none, background: mark, {
      center-line([論文指導教授推薦書], size: 18pt, bold: true)
      v(10pt)
      s("recommendation")
    })
  }
  if not meta.is_blind and (has("approval") or name != "") {
    page(..sheet, header: none, footer: none, numbering: none, background: mark, {
      set text(font: zh-kai, size: 14pt)
      set par(first-line-indent: 0pt, justify: false, leading: 7pt, spacing: 7pt)
      if has("approval") { s("approval") } else {
        center-line([國立雲林科技大學], size: 18pt, bold: true)
        center-line(degree + "班學位論文考試委員會審定書", size: 18pt, bold: true)
        center-line([National Yunlin University of Science and Technology], font: latin-serif, size: 14pt, bold: true)
        center-line([Thesis Oral Defense Approval Form], font: latin-serif, size: 14pt, bold: true)
        v(12mm)
        block(width: 100%, {
          set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: 8pt, spacing: 8pt)
          [本論文係 #name 君在本校 #m("department") 所提論文 #meta.title ，符合 #degree 資格水準，業經本委員會評審認可，特此證明。]
          v(6pt)
          text(font: latin-serif, size: 12pt, [The student #eng-name enrolled in the #if doctor {[doctoral]} else {[Master’s]} program in #m("department_en") has satisfactorily passed the oral defense of the thesis #m("title_en").])
        })
        v(7mm)
        let members = m("committee").split("\n").filter(x => x != "")
        let fill = calc.max(0, 4 - members.len())
        let signature(value) = block(width: 100%, {
          v(8pt)
          grid(columns: (1fr, 48mm), column-gutter: 5pt, align: left + bottom, value, line(length: 100%, stroke: .6pt))
        })
        grid(columns: (40mm, 1fr), row-gutter: 8pt, column-gutter: 2pt, align: left + top,
          [口 試 委 員：#linebreak()#text(font: latin-serif, size: 11pt, [Oral defense committee members])],
          block(width: 100%, {for x in members + range(fill).map(_ => "") {signature(x);v(7pt)}}),
          [指 導 教 授：#linebreak()#text(font: latin-serif, size: 11pt, [Advisor(s)])],
          signature(private("supervisor")),
          [所　　　長：#linebreak()#text(font: latin-serif, size: 11pt, [Dean of Graduate Institute])],
          signature(private("dean")))
        v(10mm)
        align(center, [中 華 民 國　#private("approval_date")])
      }
    })
  }
  if has("abstract") or has("abstract-en") or has-heads {
    set page(..sheet, header: none, background: mark, numbering: "i", number-align: center + bottom, footer-descent: 13.5mm)
    counter(page).update(1)
    let front-heading(t, font: zh-kai, listed: true) = {
      show heading: it => center-line(it.body, font: font, size: 14pt, bold: true)
      heading(t, numbering: none, outlined: listed)
    }
    if has("abstract") {
      front-heading([摘要])
      {
        set text(font: zh-kai)
        s("abstract")
        if meta.keywords_list.len() > 0 {block(above: 12pt, [關鍵字：#meta.keywords_list.join("、")])}
      }
      pgbreak()
    }
    if has("abstract-en") {
      front-heading([ABSTRACT], font: latin-serif)
      {
        set text(font: latin-serif)
        s("abstract-en")
        if meta.keywords_en_list.len() > 0 {block(above: 12pt, [Keywords: #meta.keywords_en_list.join(", ")])}
      }
      pgbreak()
    }
    if not meta.is_blind and has("acknowledgements") {
      front-heading([誌謝])
      s("acknowledgements")
      pgbreak()
    }
    if has("preface") {front-heading([序言]);s("preface");pgbreak()}
    if has-heads {
      front-heading([目錄], listed: false)
      show outline.entry: e => block(width: 100%, above: if e.level == 1 {6pt} else {0pt}, below: 5pt, e)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
      outline(title: none, depth: 3, indent: 1em)
      pgbreak()
      context {
        let ts = figure.where(kind: table, outlined: true)
        let fs = figure.where(kind: image, outlined: true)
        if query(ts).len() > 0 {
          front-heading([表目錄], listed: false)
          outline(target: ts, title: none)
          pgbreak()
        }
        if query(fs).len() > 0 {
          front-heading([圖目錄], listed: false)
          outline(target: fs, title: none)
          pgbreak()
        }
      }
    }
    if has("symbols") {front-heading([符號說明]);s("symbols");pgbreak()}
  }
  set page(..sheet, header: none, background: if work {mark} else {none}, numbering: if work {"1"} else {none}, number-align: center + bottom, footer-descent: 13.5mm)
  if work { counter(page).update(1) }
  let hn(..ns) = {
    let n = ns.pos()
    if n.len() == 1 {[第#numbering("一", n.first())章]} else {numbering("1.1", ..n)}
  }
  set heading(numbering: hn)
  show heading: set text(font: zh-sans, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 5pt, spacing: 0pt)
  show heading: set block(above: 12pt, below: 10pt, sticky: true)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(width: 100%, above: 12pt, below: 14pt, sticky: true)
  show heading.where(level: 2): set text(size: 13pt)
  let num(n) = numbering("1-1", calc.max(1, counter(heading).get().first()), n)
  show figure.where(kind: image): set figure(supplement: [圖], numbering: num, gap: 6pt)
  show figure.where(kind: table): set figure(supplement: [表], numbering: num, gap: 6pt)
  show figure: set block(above: 8pt, below: 8pt)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 11pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 0pt)
  show figure.caption: it => block(width: 100%, sticky: it.kind == table, align(center, it))
  show figure.where(kind: table): set figure.caption(position: top)
  set table(align: left + top, inset: 4pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show table.cell: set text(size: 11pt)
  set math.equation(numbering: n => [(#num(n))], number-align: right)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  let reset() = {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
  }
  let first = true
  for x in seq(body) {
    if x.func() == heading and x.at("depth", default: 1) == 1 {
      if not first {pgbreak()}
      first = false
      reset()
    }
    x
  }
  if has("bibliography") {
    pgbreak()
    heading([參考文獻], numbering: none)
    render-bib(slots.bibliography, size: 12pt, leading: 8pt, entry-spacing: 8pt)
  }
  if has("appendix") {
    pgbreak()
    counter(heading).update(0)
    set heading(numbering: (..ns) => {
      let n = ns.pos()
      if n.len() == 1 {[附錄 #numbering("A", n.first())]} else {numbering("A.1", ..n)}
    })
    let appnum(n) = numbering("A-1", calc.max(1, counter(heading).get().first()), n)
    show figure.where(kind: image): set figure(numbering: appnum)
    show figure.where(kind: table): set figure(numbering: appnum)
    set math.equation(numbering: n => [(#appnum(n))])
    let ap = seq(s("appendix"))
    let first-ap = true
    reset()
    if not ap.any(x => x.func() == heading and x.at("depth", default: 1) == 1) {heading([附錄], numbering: none)}
    for x in ap {
      if x.func() == heading and x.at("depth", default: 1) == 1 {
        if not first-ap {pgbreak()}
        first-ap = false
        reset()
      }
      x
    }
  }
}
