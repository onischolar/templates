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
  let doctoral = g("degree", default: "master") == "doctor"
  let c(t) = block(width: 100%, align(center, t))
  let next() = pagebreak(weak: true)
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let size = tr(11pt, 12pt)
  let baseline = tr(18pt, 23.9pt)
  let lead = baseline - size
  set document(title: meta.title, author: if author != "" { (author,) } else { () })
  set page(paper: "a4", margin: (top: tr(28mm, 30mm), bottom: 25mm, left: 30mm, right: 30mm), numbering: none)
  set text(font: tr(zh-serif, latin-serif), lang: tr("ja", "en"), region: tr("JP", "US"), size: size, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: tr(11pt, 17pt), all: true), leading: lead, spacing: lead)
  {
    set par(justify: false, first-line-indent: 0pt, leading: 11pt, spacing: 0pt)
    if doctoral {
      v(if ja { 95pt } else { 12pt })
      c(text(size: tr(16pt, 17.2pt), weight: if ja { "regular" } else { "bold" }, tr([法政大学審査学位論文], [Doctoral Dissertation Reviewed by\ Hosei University])))
      v(if ja { 90pt } else { 112pt })
      c(text(size: tr(19pt, 20.7pt), weight: "bold", meta.title))
      if g("translated_title") != "" {
        v(18pt)
        c(text(size: 12pt, if ja { e(g("translated_title")) } else { j(g("translated_title")) }))
      }
      v(1fr)
      if author != "" { c(text(size: 18pt, author)) }
      if named and g("author_latin") != "" and g("author_latin") != author { v(8pt); c(text(size: 12pt, e(g("author_latin")))) }
      v(68pt)
    } else {
      c(text(size: 18pt, j([#g("fiscal_year")年度修士論文])))
      v(22pt)
      grid(
        columns: (auto, 1fr),
        column-gutter: 14pt,
        row-gutter: 12pt,
        align: left + top,
        j([論文題名]), text(size: 16pt, meta.title),
        j([指導教員]), if named { text(size: 14pt, g("supervisor")) } else { "" },
      )
      v(1fr)
      c(text(size: 15pt, j([大学院理工学研究科])))
      v(12pt)
      c(text(size: 15pt, j(g("department"))))
      v(35pt)
      if named {
        c(text(size: 15pt, j([学生証番号 #g("student_id")])))
        v(30pt)
        c(text(size: 11pt, j(g("furigana"))))
        v(8pt)
        c(text(size: 16pt, [#j([氏名])　#author]))
      }
      v(52pt)
    }
  }
  next()
  counter(page).update(1)
  let roman = tr("I", "i")
  set page(numbering: roman, footer-descent: 5mm)
  set heading(numbering: (..n) => if n.pos().len() == 1 { tr([第 #n.pos().first() 章], [Chapter #n.pos().first()]) } else { numbering("1.1", ..n.pos()) }, supplement: tr([節], [Section]))
  show heading: set text(size: size, weight: "bold")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 1): set text(size: tr(16pt, 18pt))
  show heading.where(level: 1): set block(above: baseline - tr(16pt, 18pt), below: lead)
  show heading.where(level: 2): set text(size: tr(12pt, 14pt))
  show heading.where(level: 2): set block(above: baseline - tr(12pt, 14pt), below: lead)
  if has("abstract") {
    h0(tr([要旨], [Abstract]))
    s("abstract")
    if meta.keywords != "" { parbreak(); [#tr([キーワード], [Keywords]): #meta.keywords] }
    next()
  }
  if ja and has("abstract-en") { h0([Abstract]); e(s("abstract-en")); next() }
  if not ja and has("abstract-ja") { h0(j([要旨])); j(s("abstract-ja")); next() }
  if not ja and has("publications") and named { h0([List of Publications]); s("publications"); next() }
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      outline(title: tr([目次], [Table of Contents]), depth: 3, indent: 16pt)
      next()
    }
  }
  if g("figure_lists", default: "no") == "yes" {
    context {
      if query(figure.where(kind: image)).len() > 0 {
        outline(title: tr([図目次], [List of Figures]), target: figure.where(kind: image))
        next()
      }
      if query(figure.where(kind: table)).len() > 0 {
        outline(title: tr([表目次], [List of Tables]), target: figure.where(kind: table))
        next()
      }
    }
  }
  if has("symbols") { h0(tr([記号一覧], [Nomenclature])); s("symbols"); next() }
  counter(page).update(1)
  set page(numbering: "1", footer-descent: 5mm)
  counter(heading).update(0)
  let ap = state("hosei-sci-appendix", "")
  let num(n) = {
    let a = ap.get()
    if a != "" { a + "." + str(n) } else { str(counter(heading).get().first()) + "." + str(n) }
  }
  show figure.where(kind: image): set figure(supplement: tr([Fig.], [Figure]), numbering: num)
  show figure.where(kind: table): set figure(supplement: [Table], numbering: num)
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
      set heading(numbering: (..n) => if n.pos().len() == 1 { tr([付録 #numbering("A", n.pos().first())], [Appendix #numbering("A", n.pos().first())]) } else { numbering("A.1", ..n.pos()) }, supplement: tr([付録], [Appendix]))
      show heading.where(level: 1): h => context { ap.update(numbering("A", counter(heading).get().first())); h }
      s("appendix")
    }
  }
  if has("bibliography") or has("bib_manual") {
    next()
    h0(tr([参考文献], [References]))
    render-bib(s("bibliography"), size: size, leading: lead, hanging-indent: 18pt)
  }
  if ja and named and has("publications") {
    next()
    h0([学術業績一覧])
    s("publications")
  }
  if named and has("acknowledgements") { next(); h0(tr([謝辞], [Acknowledgments])); s("acknowledgements") }
}
