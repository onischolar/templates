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
  let size = tr(10.6pt, 12pt)
  let baseline = tr(18pt, 22.4pt)
  let lead = baseline - size
  let c(t) = block(width: 100%, align(center, t))
  let next() = pagebreak(weak: true)
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  set document(title: meta.title, author: if author == "" { () } else { (author,) })
  set page(paper: "a4", margin: (top: 36mm, bottom: 28mm, left: 30mm, right: 30mm), numbering: none)
  set text(font: tr(zh-serif, latin-serif), lang: tr("ja", "en"), region: tr("JP", "US"), size: size, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: tr(10.6pt, 28pt), all: true), leading: lead, spacing: lead)
  {
    set par(justify: false, first-line-indent: 0pt, leading: 11pt, spacing: 0pt)
    v(if ja { 26pt } else { 62pt })
    c(text(size: 18pt, j([中央大学博士論文])))
    v(38pt)
    c(text(size: tr(18pt, 16pt), weight: if ja { "regular" } else { "bold" }, meta.title))
    if g("translated_title") != "" {
      v(45pt)
      c(text(size: 18pt, if ja { e(g("translated_title")) } else { j(g("translated_title")) }))
    }
    v(1fr)
    if author != "" { c(text(size: 18pt, author)) }
    if named and g("author_latin") != "" and g("author_latin") != author { v(12pt); c(text(size: 18pt, e(g("author_latin")))) }
    v(1fr)
    c(text(size: 18pt, j(g("degree_name", default: "博士（工学）"))))
    v(45pt)
    c(text(size: 18pt, j([中央大学大学院])))
    v(4pt)
    c(text(size: 18pt, j([理工学研究科])))
    v(4pt)
    c(text(size: 18pt, j(g("department"))))
    v(50pt)
    if g("fiscal_year") != "" { c(text(size: 14pt, j(g("fiscal_year")))); v(8pt) }
    c(text(size: 14pt, j(g("award_date"))))
    v(45pt)
  }
  next()
  counter(page).update(1)
  set page(numbering: if ja { none } else { "I" }, footer-descent: 5mm)
  set heading(numbering: (..n) => if n.pos().len() == 1 { tr([第 #n.pos().first() 章], [Chapter #n.pos().first()]) } else { if ja { numbering("1.1", ..n.pos()) } else { numbering("1-1.", ..n.pos()) } }, supplement: tr([節], [Section]))
  show heading: set text(size: size, weight: "bold")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 1): set text(size: tr(14pt, 18pt))
  show heading.where(level: 1): set block(above: baseline - tr(14pt, 18pt), below: lead)
  show heading.where(level: 2): set text(size: tr(12pt, 14pt))
  show heading.where(level: 2): set block(above: baseline - tr(12pt, 14pt), below: lead)
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      outline(title: c(text(size: 14pt, tr([目次], [Contents]))), depth: 4, indent: 14pt)
      next()
    }
  }
  if has("abstract") {
    h0(tr([要旨], [Abstract]), listed: not ja)
    s("abstract")
    if meta.keywords != "" { parbreak(); [#tr([キーワード], [Keywords]): #meta.keywords] }
    next()
  }
  if ja and has("abstract-en") { h0([Abstract], listed: false); e(s("abstract-en")); next() }
  if not ja and has("abstract-ja") { h0(j([要旨])); j(s("abstract-ja")); next() }
  if has("symbols") { h0(tr([略語一覧], [Abbreviation List]), listed: not ja); s("symbols"); next() }
  let ap = state("chuo-sci-appendix", "")
  let num(n) = {
    let a = ap.get()
    if a != "" { a + "-" + str(n) } else { str(counter(heading).get().first()) + "-" + str(n) }
  }
  show figure.where(kind: image): set figure(supplement: tr([図], [Figure]), numbering: num)
  show figure.where(kind: table): set figure(supplement: tr([表], [Table]), numbering: num)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: cap => block(width: 100%, sticky: cap.position == top, align(if ja { center } else { left }, cap))
  if g("figure_lists", default: "yes") == "yes" {
    context {
      if query(figure.where(kind: image)).len() > 0 {
        outline(title: tr([図番号], [List of Figures]), target: figure.where(kind: image))
        next()
      }
      if query(figure.where(kind: table)).len() > 0 {
        outline(title: tr([表番号], [List of Tables]), target: figure.where(kind: table))
        next()
      }
    }
  }
  counter(page).update(1)
  set page(numbering: "1", footer-descent: 5mm, header: if ja { context {
    let hs = query(heading.where(level: 1)).filter(h => h.location().page() <= here().page())
    if hs.len() > 0 {
      let h = hs.last()
      align(center, text(size: 10pt, if h.numbering == none { h.body } else { [第 #counter(heading).at(h.location()).first() 章 #h.body] }))
    }
  } } else { none })
  counter(heading).update(0)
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
    set page(header: none)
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
  if named and has("publications") { next(); h0(tr([研究業績一覧], [Publication List])); s("publications") }
  if named and has("acknowledgements") { next(); h0(tr([謝辞], [Acknowledgement])); s("acknowledgements") }
}
