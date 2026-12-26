#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let ja = meta.lang_code != "en"
  let tr(a, b) = if ja { a } else { b }
  let degree = g("degree", default: "master-general")
  let iaud = degree == "master-iaud"
  let doctoral = degree.starts-with("doctor")
  let synopsis = degree.starts-with("doctor-summary")
  let course = degree.ends-with("course")
  let named = not meta.is_blind
  let names = meta.authors.map(a => a.name).filter(x => x != "" and x != none)
  let author = if named and names.len() > 0 { names.first() } else { "" }
  let j(t) = oni-passage("ja", t)
  let c(t) = block(width: 100%, align(center, t))
  let next() = pagebreak(weak: true)
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let size = tr(10pt, 11pt)
  let baseline = tr(16.45pt, 19.45pt)
  let lead = baseline - size
  set document(title: meta.title, author: if author != "" { (author,) } else { () })
  set page(paper: "a4", margin: (top: 30mm, bottom: 25mm, left: tr(35mm, 30mm), right: 30mm), numbering: none)
  set text(font: tr(zh-serif, latin-serif), size: size, lang: tr("ja", "en"), region: tr("JP", "US"), top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: lead, first-line-indent: (amount: size, all: true))
  if synopsis {
    let ss = tr(10.5pt, 12pt)
    let sl = tr(16.55pt, 22pt) - ss
    set page(margin: 20mm, numbering: "1", footer: context align(center, counter(page).display("1")), footer-descent: 5mm)
    set text(size: ss)
    set par(leading: sl, spacing: sl, first-line-indent: (amount: ss, all: true))
    set heading(numbering: "1")
    show heading: set text(size: 12pt, weight: "bold")
    show heading: set par(first-line-indent: 0pt)
    show heading: set block(sticky: true, above: sl, below: sl)
    c(text(size: 16pt, weight: "bold", j([#if g("academic_year")!=""{[#g("academic_year") 年度 ]}理工学研究科])))
    v(8pt)
    c(text(size: 16pt, weight: "bold", j([博士学位請求論文（要旨）])))
    v(24pt)
    c(text(size: 16pt, meta.title))
    if g("subtitle") != "" { c(text(size: 16pt, g("subtitle"))) }
    v(12pt)
    {
      set par(first-line-indent: 0pt)
      if course and g("department") != "" { align(right, g("department")) }
      if author != "" { align(right, author) }
    }
    v(12pt)
    if has("abstract") { s("abstract") } else { s("body") }
    if has("bibliography") or has("bib_manual") {
      h0(tr([参考文献], [References]))
      render-bib(s("bibliography"), size: ss, leading: sl, hanging-indent: ss)
    }
  } else {
    {
      set page(margin: (top: 30mm, bottom: 25mm, left: if doctoral {30mm} else {41mm}, right: if doctoral {30mm} else {41mm}))
      set par(justify: false, first-line-indent: 0pt, leading: 5pt, spacing: 0pt)
      if doctoral {
        v(47pt)
        c(text(size: 20pt, j([明治大学大学院 理工学研究科])))
        v(11pt)
        if g("academic_year")!=""{c(text(size:20pt,j([#g("academic_year") 年度])))}else{hide(c(text(size:20pt,j([年度]))))}
        v(11pt)
        c(text(size: 20pt, j([博士学位請求論文])))
        v(30pt)
        c(text(size: 20pt, meta.title))
        if g("subtitle") != "" { c(text(size: 20pt, g("subtitle"))) }
        if g("translated_title") != "" {
          v(28pt)
          c(text(size: 20pt, if ja { text(font: latin-serif, lang: "en", g("translated_title")) } else { j(g("translated_title")) }))
          if g("translated_subtitle") != "" {
            c(text(size: 20pt, if ja { text(font: latin-serif, lang: "en", g("translated_subtitle")) } else { j(g("translated_subtitle")) }))
          }
        }
        v(1fr)
        if named {
          c(text(size: 20pt, j([学位請求者 #if course { g("department") }])))
          v(12pt)
          if author != "" { c(text(size: 20pt, author)) }
        }
        v(43pt)
      } else {
        let box(t) = block(width: 100%, stroke: .4pt + rgb("b0b0b0"), inset: 8pt, breakable: false, t)
        v(if iaud {90pt} else {114pt})
        if iaud {
          set text(font: latin-sans, size: 22pt, lang: "en")
          c([MEIJI UNIVERSITY])
          v(10pt)
          pad(x: -40pt, c(text(size: 20pt, [Graduate School of Science and Technology])))
          v(10pt)
          if g("academic_year")!=""{c([AY #g("academic_year")])}else{hide(c([AY]))}
          v(10pt)
          c([Master's Thesis])
        } else {
          set text(size: 16pt)
          c(j([明治大学大学院 理工学研究科]))
          v(20pt)
          if g("academic_year")!=""{c(j([#g("academic_year") 年度]))}else{hide(c(j([年度])))}
          v(20pt)
          c(j([修士学位請求論文]))
        }
        v(if iaud {64pt} else {59pt})
        box({
          text(size: 12pt, if iaud { [Title:] } else { j([論文題名：]) })
          v(13pt)
          if iaud { align(left, text(size: 16pt, meta.title)) }
          else { c(text(size: 16pt, meta.title)) }
          if g("subtitle") != "" {
            if iaud { align(center, text(size: 14pt, [– #g("subtitle") –])) }
            else { c(text(size: 14pt, [―#g("subtitle")―])) }
          }
          v(18pt)
        })
        v(1fr)
        box(grid(columns: (auto, 1fr), column-gutter: 6pt, align: left + top, text(size: 12pt, if iaud { [Supervisor:] } else { j([指導教員名：]) }), text(size: 14pt, if named { g("supervisor") } else { "" })))
        v(18pt)
        box({
          if iaud {
            text(size: 13pt, [Architecture and Urbanism Program])
            parbreak()
            text(size: 13pt, [International Program in Architecture and Urban Design])
          } else {
            c(text(size: 14pt, [#g("department") #g("track")]))
          }
          v(15pt)
          text(size: 14pt, if iaud { [Name: #author] } else { j([請求者氏名：#author]) })
        })
        v(108pt)
      }
    }
    next()
    counter(page).update(1)
    set page(numbering: "I", footer: context align(center, counter(page).display("I")), footer-descent: 5mm)
    set heading(numbering: (..n) => if n.pos().len() == 1 { tr([第 #n.pos().first() 章], [Chapter #n.pos().first():]) } else { numbering("1.1", ..n.pos()) }, supplement: tr([節], [Section]))
    show heading: set par(first-line-indent: 0pt)
    show heading: set text(size: size, weight: "bold")
    show heading: set block(sticky: true, above: lead, below: lead)
    show heading.where(level: 1): set text(size: 14pt)
    show heading.where(level: 1): set block(above: baseline - 14pt, below: lead)
    if has("abstract") {
      h0(tr([要旨], [Abstract]), listed: false)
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
      h0(j([要旨]), listed: false)
      j(s("abstract-ja"))
      next()
    }
    if not ja and named and has("acknowledgements") {
      h0([Acknowledgements], listed: false)
      s("acknowledgements")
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
    set page(numbering: "1", footer: context align(right, counter(page).display("1")), footer-descent: 5mm)
    counter(heading).update(0)
    let ap = state("meiji-sst-appendix", "")
    let num(n) = {
      let a = ap.get()
      let sep = tr(".", "-")
      if a != "" { a + sep + str(n) } else { str(counter(heading).get().first()) + sep + str(n) }
    }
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
    if ja and named and has("acknowledgements") {
      next()
      h0([謝辞])
      s("acknowledgements")
    }
  }
}
