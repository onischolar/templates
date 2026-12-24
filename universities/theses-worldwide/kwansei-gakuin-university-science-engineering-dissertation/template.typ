#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let ja = meta.lang_code != "en"
  let tr(a, b) = if ja { a } else { b }
  let j(t) = oni-passage("ja", t)
  let e(t) = text(font: latin-serif, lang: "en", t)
  let named = not meta.is_blind
  let names = meta.authors.map(a => a.name).filter(a => a != "" and a != none)
  let author = if named and names.len() > 0 { names.first() } else { "" }
  let size = tr(10.6pt, 12pt)
  let baseline = tr(20.7pt, 18pt)
  let lead = baseline - size
  let c(t) = block(width: 100%, align(center, t))
  let next() = pagebreak(weak: true)
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  set document(title: meta.title, author: if author != "" { (author,) } else { () })
  set page(paper: "a4", margin: (left: tr(30mm, 19mm), right: tr(30mm, 19mm), top: tr(36mm, 27mm), bottom: 30mm), numbering: none)
  set text(font: tr(zh-serif, latin-serif), lang: tr("ja", "en"), region: tr("JP", "US"), size: size, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: size, all: true), leading: lead, spacing: lead)
  {
    set par(justify: false, first-line-indent: 0pt, leading: 14pt, spacing: 0pt)
    set text(weight: "bold")
    if ja {
      c(text(size: 22pt, j([関西学院大学審査博士学位論文])))
      v(65pt)
      c(text(size: 18pt, meta.title))
      if g("translated_title") != "" {
        v(18pt)
        c(text(size: 16pt, e(g("translated_title"))))
      }
      v(1fr)
      c(text(size: 18pt, j([関西学院大学大学院])))
      v(16pt)
      c(text(size: 18pt, j([理工学研究科　#g("department")])))
      v(36pt)
      if author != "" { c(text(size: 18pt, author)); v(18pt) }
      c(text(size: 18pt, j(g("award_date"))))
      v(40pt)
    } else {
      set text(weight: "regular")
      c(text(size: 18pt, j([関西学院大学大学院理工学研究科])))
      v(18pt)
      c(text(size: 18pt, j(g("award_date"))))
      v(18pt)
      c(text(size: 18pt, j([関西学院大学審査博士学位論文])))
      v(1fr)
      c(text(size: 16pt, weight: "bold", meta.title))
      if g("translated_title") != "" {
        v(36pt)
        c(text(size: 16pt, j(g("translated_title"))))
      }
      v(1fr)
      c(text(size: 18pt, j([#g("department")　#if named { g("student_id") }])))
      v(18pt)
      if author != "" { c(text(size: 18pt, author)) }
      v(45pt)
    }
  }
  next()
  if ja { counter(page).update(1) }
  set page(numbering: if ja { "1" } else { none }, footer-descent: 5mm)
  set heading(numbering: (..n) => {
    let ns = n.pos()
    if ns.len() == 1 { tr([第 #ns.first() 章], [Chapter #ns.first().]) }
    else if ja and ns.len() == 2 { [第 #ns.last() 節] }
    else { numbering("1-1", ..ns) }
  }, supplement: tr([節], [Section]))
  show heading: set text(size: size, weight: "bold")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 1): set text(size: tr(18pt, 18pt))
  show heading.where(level: 1): set block(above: baseline - 18pt, below: lead)
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 2): set block(above: baseline - 14pt, below: lead)
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      outline(title: c(text(size: 18pt, tr([目次], [Table of Contents]))), depth: 3, indent: 12pt)
      next()
    }
  }
  if not ja { counter(page).update(1) }
  set page(numbering: "1", footer-descent: 5mm)
  if has("symbols") {
    h0(tr([略語集], [List of Abbreviations]))
    s("symbols")
    next()
  }
  if has("abstract") {
    h0(tr([要旨], [Abstract]))
    s("abstract")
    if meta.keywords != "" { parbreak(); [#tr([キーワード], [Keywords]): #meta.keywords] }
    next()
  }
  if ja and has("abstract-en") { h0([Abstract]); e(s("abstract-en")); next() }
  if not ja and has("abstract-ja") { h0(j([要旨])); j(s("abstract-ja")); next() }
  counter(heading).update(0)
  let ap = state("kwansei-sci-appendix", "")
  let objnum(n) = {
    let a = ap.get()
    if a != "" { a + "." + str(n) } else { str(n) }
  }
  let eqnum(n) = {
    let a = ap.get()
    if a != "" { a + "." + str(n) } else { str(counter(heading).get().first()) + "." + str(n) }
  }
  show figure.where(kind: image): set figure(numbering: objnum, supplement: tr([図], [Figure]))
  show figure.where(kind: table): set figure(numbering: objnum, supplement: tr([表], [Table]))
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: cap => block(width: 100%, sticky: cap.position == top, align(if ja { center } else { left }, cap))
  show figure: set block(above: lead, below: lead)
  set table(align: left + top)
  show table.cell: set align(left + top)
  show table.cell: set par(first-line-indent: 0pt, justify: false)
  set math.equation(numbering: n => [(#eqnum(n))], supplement: tr([式], [Equation]))
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt)
  show heading.where(level: 1): h => {
    if h.numbering != none {
      next()
      counter(math.equation).update(0)
    }
    h
  }
  s("body")
  if has("appendix") {
    next()
    counter(heading).update(0)
    {
      set heading(numbering: (..n) => if n.pos().len() == 1 { tr([付録 #numbering("A", n.pos().first())], [Appendix #numbering("A", n.pos().first())]) } else { numbering("A.1", ..n.pos()) }, supplement: tr([付録], [Appendix]))
      show heading.where(level: 1): h => context {
        ap.update(numbering("A", counter(heading).get().first()))
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        h
      }
      s("appendix")
    }
  }
  if has("bibliography") or has("bib_manual") {
    next()
    h0(tr([参考文献], [References]))
    render-bib(s("bibliography"), size: size, leading: lead, hanging-indent: 18pt)
  }
  if named and has("acknowledgements") {
    next()
    h0(tr([謝辞], [Acknowledgments]))
    s("acknowledgements")
  }
}
