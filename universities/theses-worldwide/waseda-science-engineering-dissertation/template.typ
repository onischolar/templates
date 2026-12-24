#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let ja = meta.lang_code != "en"
  let tr(a, b) = if ja { a } else { b }
  let named = not meta.is_blind
  let names = meta.authors.map(a => a.name).filter(x => x != "" and x != none)
  let author = if named and names.len() > 0 { names.first() } else { "" }
  let other-name = if named { g("other_name") } else { "" }
  let title-other = g("translated_title")
  let school = g("school", default: "advanced")
  let school-ja = (fundamental: "基幹理工学研究科", creative: "創造理工学研究科", advanced: "先進理工学研究科", environment: "環境・エネルギー研究科").at(school, default: "先進理工学研究科")
  let school-en = (fundamental: "Graduate School of Fundamental Science and Engineering", creative: "Graduate School of Creative Science and Engineering", advanced: "Graduate School of Advanced Science and Engineering", environment: "Graduate School of Environment and Energy Engineering").at(school, default: "Graduate School of Advanced Science and Engineering")
  let size = if ja { 11pt } else { 12pt }
  let baseline = 18.25pt
  let lead = baseline - size
  let c(t) = block(width: 100%, align(center, t))
  let next() = pagebreak(weak: true)
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let pubs = if has("publications") { s("publications") } else if has("research_outputs") { s("research_outputs") } else if g("research_outputs") != "" { g("research_outputs").split("|").filter(v => v != "").map(v => block(width: 100%, v)).join() } else { none }
  set document(title: meta.title, author: if author != "" { (author,) } else { () })
  set page(paper: "a4", margin: (top: 19mm, bottom: 19mm, left: 19mm, right: 19mm), numbering: none)
  set text(font: tr(zh-serif, latin-serif), size: size, lang: tr("ja", "en"), region: tr("JP", "GB"), top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: lead, first-line-indent: (amount: size, all: true))
  let alternate(t, pt) = if ja { text(font: latin-serif, lang: "en", size: pt, t) } else { text(size: pt, oni-passage("ja", t)) }
  let cover(inner: false) = {
    set par(justify: false, first-line-indent: 0pt, leading: 3pt, spacing: 0pt)
    set page(margin: (top: 19mm, bottom: 19mm, left: 18mm, right: 18mm), numbering: none, header: none, footer: none)
    v(if inner { 105pt } else { 65pt })
    c(text(size: if ja and not inner { 17.4pt } else { 15.7pt }, meta.title))
    if title-other != "" {
      v(95pt)
      c(alternate(title-other, if ja { 17.4pt } else { 15.7pt }))
    }
    v(1fr)
    if g("degree_date") != "" { c(text(size: 15.7pt, g("degree_date"))) }
    if inner {
      v(42pt)
      c(text(size: 15.7pt, if ja { [早稲田大学大学院 #school-ja] } else { [Waseda University #school-en] }))
      if g("joint_school") != "" { c(text(size: 15.7pt, g("joint_school"))) }
      if g("department") != "" or g("research_guidance") != "" {
        v(6pt)
        c(text(size: 15.7pt, if ja { [#g("department") #g("research_guidance")] } else { [#g("department")#if g("department") != "" and g("research_guidance") != "" { [, ] }#g("research_guidance")] }))
      }
      v(29pt)
    } else { v(115pt) }
    if author != "" { c(text(size: 15.7pt, author)) }
    if other-name != "" { c(alternate(other-name, 15.7pt)) }
    v(95pt)
  }
  cover()
  next()
  cover(inner: true)
  next()
  counter(page).update(1)
  set page(margin: (top: if ja { 26mm } else { 37mm }, bottom: 24mm, left: if ja { 19mm } else { 32mm }, right: if ja { 19mm } else { 24mm }), numbering: if ja { "1" } else { "i" }, footer: context align(center, counter(page).display(if ja { "1" } else { "i" })), footer-descent: 6mm, header: none)
  set heading(numbering: (..n) => if n.pos().len() == 1 { tr([第 #n.pos().first() 章], [Chapter #n.pos().first()]) } else { numbering("1.1", ..n.pos()) }, supplement: tr([節], [Section]))
  show heading: set text(size: size, weight: "bold")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 1): set text(size: if ja { 20pt } else { 24pt })
  show heading.where(level: 1): set align(if ja { center } else { left })
  show heading.where(level: 1): set block(above: lead, below: lead)
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 2): set block(above: baseline - 14pt, below: lead)
  show heading.where(level: 3): set text(size: 12pt)
  show heading.where(level: 3): set block(above: baseline - 12pt, below: lead)
  if has("abstract") {
    h0(tr([概要], [Abstract]), listed: not ja)
    s("abstract")
    if meta.keywords != "" { parbreak(); [#tr([キーワード], [Keywords]): #meta.keywords] }
    next()
  }
  if ja and has("abstract-en") {
    h0([Abstract], listed: false)
    text(font: latin-serif, lang: "en", s("abstract-en"))
    next()
  }
  if not ja and has("abstract-ja") {
    h0([概要], listed: false)
    oni-passage("ja", s("abstract-ja"))
    next()
  }
  if not ja and named and has("acknowledgements") {
    h0([Acknowledgments])
    s("acknowledgements")
    next()
  }
  if has("symbols") {
    h0(tr([記号一覧], [List of Acronyms]), listed: not ja)
    s("symbols")
    next()
  }
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      outline(title: tr([目次], [Contents]), depth: 3)
      next()
    }
  }
  if g("list_figures", default: "yes") == "yes" {
    context {
      if query(figure.where(kind: table)).len() > 0 {
        outline(title: tr([表目次], [List of Tables]), target: figure.where(kind: table))
        next()
      }
      if query(figure.where(kind: image)).len() > 0 {
        outline(title: tr([図目次], [List of Figures]), target: figure.where(kind: image))
        next()
      }
    }
  }
  if not ja { counter(page).update(1) }
  set page(numbering: "1", footer: context align(center, counter(page).display("1")))
  counter(heading).update(0)
  let ap = state("waseda-science-engineering-appendix", "")
  let num(n) = {
    let a = ap.get()
    if a != "" { a + "." + str(n) } else { str(counter(heading).get().first()) + "." + str(n) }
  }
  show heading.where(level: 1): h => if h.numbering != none {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    h
  } else { h }
  show figure.where(kind: image): set figure(supplement: tr([図], [Figure]), numbering: num)
  show figure.where(kind: table): set figure(supplement: tr([表], [Table]), numbering: num)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: cap => block(width: 100%, sticky: cap.position == top, align(center, cap))
  show figure: set block(above: lead, below: lead)
  set table(align: left + top)
  show table.cell: set align(left + top)
  show table.cell: set par(justify: false, first-line-indent: 0pt)
  set math.equation(numbering: n => [(#num(n))], supplement: tr([式], [Equation]))
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(leading: 2pt, first-line-indent: 0pt)
  {
    show heading.where(level: 1): h => if h.numbering != none { next(); h } else { h }
    s("body")
  }
  if has("bibliography") or has("bib_manual") {
    next()
    h0(tr([参考文献], [References]))
    render-bib(s("bibliography"), size: size, leading: lead, hanging-indent: 18pt)
  }
  if ja and named and has("acknowledgements") {
    next()
    h0([謝辞])
    s("acknowledgements")
  }
  if has("appendix") {
    next()
    h0(tr([付録], [Appendix]))
    counter(heading).update(0)
    {
      set heading(numbering: "A.1", supplement: tr([付録], [Appendix]))
      show heading.where(level: 1): h => context {
        ap.update(numbering("A", counter(heading).get().first()))
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        h
      }
      s("appendix")
    }
  }
  if named and pubs not in (none, []) {
    next()
    h0(tr([研究業績一覧], [Publication List]))
    pubs
  }
}
