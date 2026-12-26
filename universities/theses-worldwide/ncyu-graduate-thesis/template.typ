#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let doc = m("degree") == "doctor"
  let degree = if doc {"博士"} else {"碩士"}
  let priv(k) = if meta.is_blind {""} else {m(k)}
  let name = if meta.is_blind {""} else {meta.authors.map(a => a.name).first(default: "")}
  let sheet = (paper: "a4", margin: (top: 23mm, bottom: 30mm, x: 20mm))
  let body-sheet = (paper: "a4", margin: (top: 25mm, bottom: 25mm, left: 30mm, right: 25mm))
  let center-line(t, size: 16pt, font: zh-kai, weight: "regular") = block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false, leading: 7pt, spacing: 0pt)
    align(center, text(font: font, size: size, weight: weight, t))
  })
  let body = slots.body
  let seq(c) = if c.has("children") {c.children} else {(c,)}
  let has-heads = seq(body).any(x => x.func() == heading)
  let work = body not in (none, [])
  let next() = pagebreak(weak: true)
  set document(title: meta.title, author: if name == "" {()} else {(name,)})
  set text(font: zh-serif, size: 12pt, lang: "zh", region: "TW", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: 8pt, spacing: 8pt)
  page(..sheet, header: none, footer: none, numbering: none, {
    v(9mm)
    center-line("國立嘉義大學" + m("department"), size: 20pt)
    v(9pt)
    center-line(degree + "論文", size: 20pt)
    v(7pt)
    center-line(m("department_en"), font: latin-serif)
    v(4pt)
    center-line([National Chiayi University], font: latin-serif)
    v(10pt)
    center-line(if doc {[Doctoral Dissertation]} else {[Master's Thesis]}, font: latin-serif)
    v(1.25fr)
    center-line(meta.title, size: if meta.title.len() > 30 {20pt} else {22pt})
    v(10pt)
    center-line(m("title_en"), size: 16pt, font: latin-serif)
    v(2fr)
    center-line("研 究 生：" + name, size: 18pt)
    v(10pt)
    center-line("指導教授：" + priv("supervisor"), size: 18pt)
    v(16pt)
    center-line("中華民國 " + m("date"), size: 16pt)
    v(8pt)
    center-line(m("date_en"), size: 16pt, font: latin-serif)
  })
  if not meta.is_blind and has("authorization") {
    page(..sheet, header: none, footer: none, numbering: none, {
      s("authorization")
    })
  }
  if not meta.is_blind and (has("approval") or name != "") {
    page(..sheet, header: none, footer: none, numbering: none, {
      set text(font: zh-kai, size: 14pt)
      set par(first-line-indent: 0pt, leading: 7pt, spacing: 0pt, justify: false)
      if has("approval") {s("approval")} else {
        center-line("國立嘉義大學" + degree + "學位考試委員會審定書", size: 22pt)
        v(15pt)
        let tick(k, label) = (if m("degree") == k {"☑"} else {"□"}) + label
        center-line(m("department") + "（" + tick("doctor", "博士班") + tick("master", "碩士班") + tick("master-professional", "碩士在職專班") + "）", size: 20pt)
        v(5pt)
        center-line("研究生　" + name + "　所提之論文", size: 18pt)
        v(6pt)
        center-line(meta.title, size: 18pt)
        v(8pt)
        center-line("經本委員會審議，認定符合" + degree + "學位標準。", size: 18pt)
        v(32mm)
        align(left, [學位考試委員會])
        v(5pt)
        let signature(label, value) = grid(columns: (54mm, 1fr, auto), column-gutter: 3pt, align: left + bottom,
          text(size: 14pt, label),
          block(width: 100%, {
            align(left, value)
            v(15pt)
            line(length: 100%, stroke: .6pt)
          }),
          [簽名])
        block(width: 100%, inset: (x: 13mm), {
          v(10pt)
          signature([委員兼召集人：], priv("convener"))
          v(20pt)
          let committee = priv("committee").split("\n").filter(x => x != "")
          let fill = calc.max(0, 3 - committee.len())
          for (i,c) in (committee + range(fill).map(_ => "")).enumerate() {
            signature(if i == 0 {[審 查 委 員：]} else {[]}, c)
            v(20pt)
          }
          signature([指 導 教 授：], priv("supervisor"))
          v(20pt)
          signature([系（學位學程）主任：], priv("chair"))
        })
        v(1fr)
        center-line("學位考試及格日期：中華民國 " + priv("defense_date"), size: 16pt)
      }
    })
  }
  if has("abstract") or has("abstract-en") or has-heads {
    set page(..body-sheet, header: none, numbering: "i", number-align: center + bottom, footer-descent: 10mm)
    counter(page).update(1)
    let front-heading(t, font: zh-sans, listed: true) = {
      show heading: it => center-line(it.body, size: 16pt, font: font, weight: "bold")
      heading(t, numbering: none, outlined: listed)
    }
    if has("abstract") {
      front-heading([中文摘要])
      v(8pt)
      s("abstract")
      if meta.keywords_list.len() > 0 {block(above: 12pt, [關鍵字：#meta.keywords_list.join("、")])}
      next()
    }
    if has("abstract-en") {
      front-heading([Abstract], font: latin-serif)
      v(8pt)
      {
        set text(font: latin-serif)
        s("abstract-en")
        if meta.keywords_en_list.len() > 0 {block(above: 12pt, [Keywords: #meta.keywords_en_list.join(", ")])}
      }
      next()
    }
    if has("preface") {front-heading([序言]);s("preface");next()}
    if not meta.is_blind and has("acknowledgements") {
      front-heading([誌謝辭])
      s("acknowledgements")
      next()
    }
    if has-heads {
      front-heading([目次], listed: false)
      show outline.entry: e => block(width: 100%, above: if e.level == 1 {6pt} else {0pt}, below: 6pt, e)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
      outline(title: none, depth: 3, indent: 1em)
      next()
    }
  }
  set page(..body-sheet, header: none, numbering: if work {"1"} else {none}, number-align: center + bottom, footer-descent: 10mm)
  if work {counter(page).update(1)}
  let hn(..ns) = {
    let n = ns.pos()
    if n.len() == 1 {[第#numbering("一", n.first())章]} else {numbering("1.1", ..n)}
  }
  set heading(numbering: hn)
  show heading: set text(font: zh-sans, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 5pt, spacing: 0pt)
  show heading: set block(above: 12pt, below: 9pt, sticky: true)
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(width: 100%, above: 12pt, below: 14pt, sticky: true)
  show heading.where(level: 2): set text(size: 14pt)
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
  show table.cell: set text(size: 11pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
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
      if not first {next()}
      first = false
      reset()
    }
    x
  }
  if has("bibliography") {
    next()
    heading([參考文獻], numbering: none)
    render-bib(slots.bibliography, size: 12pt, leading: 8pt, entry-spacing: 8pt)
  }
  if has("appendix") {
    next()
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
    let ap-first = true
    reset()
    if not ap.any(x => x.func() == heading and x.at("depth", default: 1) == 1) {heading([附錄], numbering: none)}
    for x in ap {
      if x.func() == heading and x.at("depth", default: 1) == 1 {
        if not ap-first {next()}
        ap-first = false
        reset()
      }
      x
    }
  }
}
