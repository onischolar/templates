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
  let degree = g("degree", default: "master")
  let doctoral = degree != "master"
  let names = meta.authors.map(a => a.name).filter(x => x != "" and x != none)
  let author = if named and names.len() > 0 { names.first() } else { "" }
  let department = g("department", default: "fundamental")
  let major-ja = (fundamental: "基礎理工学専攻", design: "総合デザイン工学専攻", open: "開放環境科学専攻").at(department, default: "基礎理工学専攻")
  let major-en = (fundamental: "Fundamental Science and Technology", design: "Integrated Design Engineering", open: "Science for Open and Environmental Systems").at(department, default: "Fundamental Science and Technology")
  let degree-ja = (doctor-science: "理学", doctor-engineering: "工学", doctor-academic: "学術").at(degree, default: "工学")
  let degree-en = (doctor-science: "Ph.D. in Science", doctor-engineering: "Ph.D. in Engineering", doctor-academic: "Ph.D.").at(degree, default: "Ph.D.")
  let size = if ja { 11.5pt } else { 12pt }
  let baseline = 21pt
  let lead = baseline - size
  let next() = pagebreak(weak: true)
  let c(t) = block(width: 100%, align(center, t))
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  set document(title: meta.title, author: if author != "" { (author,) } else { () })
  set page(paper: "a4", margin: 30mm, numbering: none)
  set text(font: tr(zh-serif, latin-serif), size: size, lang: tr("ja", "en"), region: tr("JP", "GB"), top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: lead, first-line-indent: (amount: size, all: true))
  if doctoral {
    let cover(inner: false) = {
      set par(justify: false, first-line-indent: 0pt, leading: 11pt, spacing: 0pt)
      if inner {
        v(30pt)
        c(text(size: if ja { 20pt } else { 16pt }, if ja { [学位論文　博士（#degree-ja）] } else { [A Thesis for the Degree of #degree-en] }))
        v(65pt)
      } else { v(115pt) }
      c(text(size: if ja { 23pt } else { 20pt }, meta.title))
      v(1fr)
      if g("degree_date") != "" { c(text(size: if ja { 20pt } else { 16pt }, g("degree_date"))) }
      if inner {
        v(20pt)
        c(text(size: if ja { 20pt } else { 16pt }, if ja { [慶應義塾大学大学院理工学研究科] } else { [Graduate School of Science and Technology \
Keio University] }))
        v(40pt)
      } else { v(75pt) }
      if author != "" { c(text(size: if ja { 24pt } else { 20pt }, author)) }
      v(45pt)
    }
    cover()
    next()
    cover(inner: true)
    next()
  } else {
    {
      set par(justify: false, first-line-indent: 0pt, spacing: 0pt, leading: 4pt)
      set page(margin: (top: 12mm, bottom: 20mm, left: 20mm, right: 20mm), numbering: none)
      grid(columns: (1fr, 1fr), align: (left, right),
        text(size: 12pt, tr([修士論文], [Master’s Thesis])),
        text(size: 12pt, if g("academic_year") == "" { [] } else if ja { [#g("academic_year") 年度] } else { [Academic Year #g("academic_year")] })
      )
      v(95pt)
      c(text(size: 20pt, meta.title))
      v(1fr)
      if author != "" { c(text(size: 20pt, author)) }
      if named and g("student_id") != "" { c(text(size: 12pt, tr([（学籍番号：#g("student_id")）], [(Student ID No.: #g("student_id"))]))) }
      v(1fr)
      if named and g("advisor_name") != "" { c(text(size: 13pt, tr([指導教員　#g("advisor_name")], [Advisor: #g("advisor_name")]))) }
      v(55pt)
      c(text(size: 13pt, g("degree_date")))
      v(60pt)
      c(text(size: 13pt, if ja { [慶應義塾大学大学院理工学研究科 \
#major-ja] } else { [Keio University \
Graduate School of Science and Technology \
School of #major-en] }))
      v(14pt)
    }
    next()
  }
  counter(page).update(1)
  set page(margin: (top: 30mm, bottom: 25mm, left: 27mm, right: 27mm), numbering: "i", footer: context align(center, counter(page).display("i")), footer-descent: 6mm)
  set heading(numbering: (..n) => if n.pos().len() == 1 { tr([第 #n.pos().first() 章], [Chapter #n.pos().first():]) } else { numbering("1.1", ..n.pos()) }, supplement: tr([節], [Section]), bookmarked: not doctoral)
  show heading: set text(size: size, weight: "bold")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 1): set text(size: if ja { 22pt } else { 18pt }, font: tr(zh-sans, latin-serif))
  show heading.where(level: 1): set align(left)
  show heading.where(level: 2): set text(size: 15pt)
  show heading.where(level: 2): set block(above: baseline - 15pt, below: lead)
  show heading.where(level: 3): set text(size: 13pt)
  show heading.where(level: 3): set block(above: baseline - 13pt, below: lead)
  let abstract-ja = if ja { s("abstract") } else { s("abstract-ja") }
  let abstract-en = if ja { s("abstract-en") } else { s("abstract") }
  if abstract-ja not in (none, []) {
    set par(leading: 18pt - size, spacing: 18pt - size)
    c(text(size: 14pt, weight: "bold", oni-passage("ja", [論文要旨])))
    oni-passage("ja", abstract-ja)
    if ja and meta.keywords != "" { parbreak(); [キーワード: #meta.keywords] }
    next()
  }
  if abstract-en not in (none, []) {
    set par(leading: 18pt - size, spacing: 18pt - size)
    c(text(font: latin-serif, lang: "en", size: 14pt, weight: "bold", [Thesis Abstract]))
    if ja and g("translated_title") != "" { c(text(font: latin-serif, lang: "en", size: 14pt, g("translated_title"))) }
    text(font: latin-serif, lang: "en", region: "GB", abstract-en)
    let keys = if ja { meta.keywords_en } else { meta.keywords }
    if keys != "" { parbreak(); text(font: latin-serif, lang: "en", [Keywords: #keys]) }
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
  if g("figure_lists", default: "yes") == "yes" {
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
  set page(numbering: "1", footer: context align(center, counter(page).display("1")))
  counter(heading).update(0)
  let ap = state("keio-science-technology-appendix", "")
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
  if named and has("acknowledgements") {
    next()
    h0(tr([謝辞], [Acknowledgments]))
    s("acknowledgements")
  }
  if has("appendix") {
    next()
    h0(tr([付録], [Appendix]))
    counter(heading).update(0)
    {
      set heading(numbering: "A.1", supplement: tr([付録], [Appendix]), bookmarked: not doctoral)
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
}
