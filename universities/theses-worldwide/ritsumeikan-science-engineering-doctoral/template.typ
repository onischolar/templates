#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let ja = meta.lang_code != "en"
  let tr(a, b) = if ja { a } else { b }
  let course = g("degree", default: "course") == "course"
  let named = not meta.is_blind
  let names = meta.authors.map(a => a.name).filter(a => a != "" and a != none)
  let author = if named and names.len() > 0 { names.first() } else { "" }
  let j(t) = oni-passage("ja", t)
  let e(t) = text(font: latin-serif, lang: "en", t)
  let c(t) = block(width: 100%, spacing: 6pt, align(center, t))
  let next() = pagebreak(weak: true)
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let size = tr(12pt, 11pt)
  let baseline = tr(27pt, 16.92pt)
  let lead = baseline - size
  set document(title: meta.title, author: if author != "" { (author,) } else { () })
  set page(paper: "a4", margin: (top: 32mm, bottom: 25mm, left: 30mm, right: 30mm), numbering: none)
  set text(font: tr(zh-serif, latin-serif), size: size, lang: tr("ja", "en"), region: tr("JP", "US"), top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: lead, first-line-indent: (amount: size, all: true))
  let degree-ja = j([立命館大学大学院理工学研究科])
  let major-ja = j([#g("major_ja") 博士課程後期課程])
  let degree-en = e([Graduate School of Science and Engineering])
  let major-en = e([Doctoral Program in #g("major_en")])
  let inst-en = e([Ritsumeikan University])
  let other(t) = if ja { e(t) } else { j(t) }
  {
    set par(justify: false, first-line-indent: 0pt, leading: 11pt, spacing: 0pt)
    set text(size: 16pt)
    v(50pt)
    c(text(size: 20pt, tr([博 士 論 文], [Doctoral Thesis])))
    v(38pt)
    c(text(size: 20pt, meta.title))
    if ja and g("translated_title") != "" { c(text(size: 20pt, e([(#g("translated_title"))]))) }
    v(1fr)
    c(if ja { j(g("date_ja")) } else { e(g("date_en")) })
    if course {
      v(42pt)
      if ja {
        c(degree-ja)
        c(major-ja)
      } else {
        c(major-en)
        c(degree-en)
        c(inst-en)
      }
    }
    v(1fr)
    if author != "" { c(text(size: 20pt, author)) }
    v(40pt)
  }
  next()
  {
    set par(justify: false, first-line-indent: 0pt, leading: 8pt, spacing: 0pt)
    set text(size: 16pt)
    v(20pt)
    c(text(size: 20pt, tr([立命館大学審査博士論文], [Doctoral Thesis Reviewed \ by Ritsumeikan University])))
    v(22pt)
    c(text(size: 20pt, meta.title))
    if g("translated_title") != "" { c(text(size: 20pt, other([（#g("translated_title")）]))) }
    v(1fr)
    c(if ja { j(g("date_ja")) } else { e(g("date_en")) })
    c(other(if ja { g("date_en") } else { g("date_ja") }))
    v(25pt)
    if course {
      if ja {
        c(degree-ja)
        c(major-ja)
        c(major-en)
        c(degree-en)
        c(inst-en)
      } else {
        c(major-en)
        c(degree-en)
        c(inst-en)
        c(degree-ja)
        c(major-ja)
      }
    } else {
      c(degree-ja)
      c(inst-en)
    }
    v(1fr)
    if named {
      if author != "" { c(author) }
      if g("alternate_name") != "" { c(other(g("alternate_name"))) }
      v(20pt)
      if ja {
        if g("supervisor_ja") != "" { c(j([研究指導教員：#g("supervisor_ja")])) }
        if g("supervisor_en") != "" { c(e([Supervisor: #g("supervisor_en")])) }
      } else {
        if g("supervisor_en") != "" { c(e([Supervisor: #g("supervisor_en")])) }
        if g("supervisor_ja") != "" { c(j([研究指導教員：#g("supervisor_ja")])) }
      }
    }
    v(30pt)
  }
  counter(page).update(0)
  next()
  set page(numbering: "i", header: if ja { line(length: 100%, stroke: .45pt) } else { context align(right, counter(page).display("i")) }, footer: if ja { context { line(length: 100%, stroke: .45pt); align(center, counter(page).display("i")) } } else { none }, footer-descent: 4mm)
  set heading(numbering: (..n) => if n.pos().len() == 1 { tr([第 #n.pos().first() 章], [Chapter #n.pos().first()]) } else { numbering("1.1", ..n.pos()) }, supplement: tr([節], [Section]))
  show heading: set par(first-line-indent: 0pt)
  show heading: set text(font: tr(zh-sans, latin-serif), weight: "bold", size: tr(14pt, 11pt))
  show heading: set block(sticky: true, above: baseline - tr(14pt, 11pt), below: lead)
  show heading.where(level: 1): set text(size: tr(18pt, 16pt))
  show heading.where(level: 1): set block(above: baseline - tr(18pt, 16pt), below: lead)
  show heading.where(level: 2): set text(size: tr(16pt, 12pt))
  show heading.where(level: 2): set block(above: baseline - tr(16pt, 12pt), below: lead)
  if has("abstract") {
    h0(tr([要旨], [Abstract]), listed: false)
    s("abstract")
    if meta.keywords != "" { parbreak(); [#tr([キーワード], [Keywords]): #meta.keywords] }
    next()
  }
  if ja and has("abstract-en") {
    h0([Abstract], listed: false)
    e(s("abstract-en"))
    next()
  }
  if not ja and has("abstract-ja") {
    h0(j([要旨]), listed: false)
    j(s("abstract-ja"))
    next()
  }
  if has("symbols") {
    h0(tr([記号一覧], [List of Symbols]), listed: false)
    s("symbols")
    next()
  }
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      outline(title: tr([目次], [Contents]), depth: 3)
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
  counter(page).update(1)
  set page(numbering: "1", header: if ja { line(length: 100%, stroke: .45pt) } else { context align(right, counter(page).display("1")) }, footer: if ja { context { line(length: 100%, stroke: .45pt); align(center, counter(page).display("1")) } } else { none })
  counter(heading).update(0)
  let ap = state("ritsumeikan-sse-appendix", "")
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
  show table.cell: set par(justify: false, first-line-indent: 0pt)
  set math.equation(numbering: n => [(#num(n))], supplement: tr([式], [Equation]))
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 4pt, first-line-indent: 0pt)
  show heading.where(level: 1): h => {
    next()
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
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
