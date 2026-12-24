#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let ja = meta.lang_code != "en"
  let tr(a, b) = if ja { a } else { b }
  let j(t) = oni-passage("ja", t)
  let e(t) = text(font: latin-serif, lang: "en", t)
  let named = not meta.is_blind
  let names = meta.authors.map(a => a.name).filter(a => a != "" and a != none)
  let author = if named and names.len() > 0 { names.first() } else { "" }
  let degree = g("degree", default: "master")
  let doctoral = degree in ("doctor-course", "doctor-thesis")
  let program = if degree == "doctor-thesis" { "" } else if doctoral { "博士後期課程" } else { "博士前期課程" }
  let doctype = if doctoral { "東洋大学審査学位論文" } else if degree == "master-project" { "東洋大学特定課題研究論文" } else { "東洋大学修士学位論文" }
  let c(t) = block(width: 100%, align(center, t))
  let next() = pagebreak(weak: true)
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let size = 12pt
  let baseline = 23.34pt
  let lead = baseline - size
  set document(title: meta.title, author: if author == "" { () } else { (author,) })
  set page(paper: "a4", margin: (top: 25mm, bottom: 23mm, left: 29mm, right: 23mm), numbering: none)
  set text(font: tr(zh-serif, latin-serif), lang: tr("ja", "en"), region: tr("JP", "US"), size: size, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: size, all: true), leading: lead, spacing: lead)
  if g("output", default: "thesis") == "abstract" {
    set page(numbering: "1", footer-descent: 5mm)
    {
      set par(justify: false, first-line-indent: 0pt, leading: 8pt, spacing: 8pt)
      c(text(size: 14pt, weight: "bold", j(if doctoral { [東洋大学博士学位申請論文要旨] } else if degree == "master-project" { [特定課題研究論文要旨] } else { [修士学位論文要旨] })))
      c(text(size: 16pt, weight: "bold", meta.title))
      if g("subtitle") != "" { c(text(size: 14pt, g("subtitle"))) }
      c(j([東洋大学理工学研究科　#g("department")　#program]))
      if named { c([#g("student_id")　#author]) }
      if doctoral and g("course_semester") != "" { c(j(g("course_semester"))) }
    }
    if has("abstract") { s("abstract") }
    if meta.keywords != "" { parbreak(); [#tr([キーワード], [Keywords]): #meta.keywords] }
  } else {
    {
      set par(justify: false, first-line-indent: 0pt, leading: 18pt, spacing: 0pt)
      v(34pt)
      if g("fiscal_year") != "" { c(text(size: 20pt, j([#g("fiscal_year") 年度]))); v(18pt) }
      c(text(size: 20pt, j(doctype)))
      v(1fr)
      c(text(size: 20pt, weight: "bold", meta.title))
      if g("subtitle") != "" { v(18pt); c(text(size: 18pt, g("subtitle"))) }
      v(1fr)
      if degree != "doctor-thesis" {
        c(text(size: 20pt, j([理工学研究科#g("department")#program])))
        v(18pt)
      }
      if author != "" { c(text(size: 20pt, [#if degree != "doctor-thesis" { g("student_id") }　#author])) }
      v(68pt)
    }
    next()
    set heading(numbering: (..n) => if n.pos().len() == 1 { tr([第 #n.pos().first() 章], [Chapter #n.pos().first()]) } else { numbering("1-1", ..n.pos()) }, supplement: tr([節], [Section]))
    show heading: set text(size: size, weight: "bold")
    show heading: set par(first-line-indent: 0pt)
    show heading: set block(sticky: true, above: lead, below: lead)
    show heading.where(level: 1): set text(size: 14pt)
    show heading.where(level: 1): set align(center)
    show heading.where(level: 1): set block(above: baseline - 14pt, below: lead)
    context {
      if query(heading.where(outlined: true)).len() > 0 {
        outline(title: c(text(size: 14pt, tr([目次], [Contents]))), depth: 3, indent: 24pt)
        next()
      }
    }
    counter(page).update(1)
    set page(numbering: "1", footer-descent: 5mm)
    if has("abstract") {
      h0(tr([要旨], [Abstract]))
      s("abstract")
      if meta.keywords != "" { parbreak(); [#tr([キーワード], [Keywords]): #meta.keywords] }
      next()
    }
    if ja and has("abstract-en") { h0([Abstract]); e(s("abstract-en")); next() }
    if not ja and has("abstract-ja") { h0(j([要旨])); j(s("abstract-ja")); next() }
    if has("symbols") { h0(tr([記号一覧], [List of Symbols])); s("symbols"); next() }
    counter(heading).update(0)
    let ap = state("toyo-appendix", "")
    let num(n) = {
      let a = ap.get()
      if a != "" { a + "-" + str(n) } else { str(counter(heading).get().first()) + "-" + str(n) }
    }
    show figure.where(kind: image): set figure(supplement: [Fig.], numbering: num)
    show figure.where(kind: table): set figure(supplement: tr([表], [Table]), numbering: num)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.caption: cap => block(width: 100%, sticky: cap.position == top, align(center, cap))
    show figure: set block(above: lead, below: lead)
    set table(align: left + top)
    show table.cell: set align(left + top)
    show table.cell: set par(first-line-indent: 0pt, justify: false)
    set math.equation(numbering: n => [(#num(n))], supplement: tr([式], [Equation]))
    show footnote.entry: set text(size: 9pt)
    show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt)
    show heading.where(level: 1): h => {
      if h.numbering != none {
        next()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    s("body")
    if has("appendix") {
      next()
      counter(heading).update(0)
      {
        set heading(numbering: (..n) => if n.pos().len() == 1 { tr([付録 #numbering("A", n.pos().first())], [Appendix #numbering("A", n.pos().first())]) } else { numbering("A-1", ..n.pos()) }, supplement: tr([付録], [Appendix]))
        show heading.where(level: 1): h => context {
          ap.update(numbering("A", counter(heading).get().first()))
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
}
