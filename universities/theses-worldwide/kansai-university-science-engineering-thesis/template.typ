#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let ja = meta.lang_code != "en"
  let tr(a, b) = if ja { a } else { b }
  let degree = g("degree", default: "master")
  let doctoral = degree != "master"
  let named = not meta.is_blind
  let names = meta.authors.map(a => a.name).filter(a => a != "" and a != none)
  let author = if named and names.len() > 0 { names.first() } else { "" }
  let j(t) = oni-passage("ja", t)
  let e(t) = text(font: latin-serif, lang: "en", t)
  let c(t) = block(width: 100%, align(center, t))
  let next() = pagebreak(weak: true)
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let size = if doctoral { tr(10.5pt, 12pt) } else { tr(11pt, 12pt) }
  let baseline = if doctoral { tr(18.97pt, 22pt) } else { 22pt }
  let lead = baseline - size
  set document(title: meta.title, author: if author != "" { (author,) } else { () })
  set page(paper: "a4", margin: (top: 30mm, bottom: 30mm, left: 30mm, right: 30mm), numbering: none)
  set text(font: tr(zh-serif, latin-serif), size: size, lang: tr("ja", "en"), region: tr("JP", "US"), top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: lead, first-line-indent: (amount: size, all: true))
  {
    set par(justify: false, leading: 10pt, spacing: 0pt, first-line-indent: 0pt)
    if doctoral {
      align(right, text(size: 16pt, j(if degree == "doctor-course" { [課程博士] } else { [論文博士] })))
      v(22pt)
      c(text(size: 16pt, j(g("award_date"))))
      v(15pt)
      c(text(size: 16pt, j([関西大学審査学位論文])))
      v(75pt)
      c(text(size: 20pt, weight: "bold", meta.title))
      if g("translated_title") != "" {
        v(25pt)
        c(text(size: 20pt, weight: "bold", if ja { e(g("translated_title")) } else { j(g("translated_title")) }))
      }
      v(1fr)
      align(left, grid(
        columns: (auto, 1fr),
        column-gutter: 8pt,
        row-gutter: 15pt,
        align: left + top,
        j([研究科・専攻：]), j([理工学研究科・総合理工学専攻]),
        j([研究領域：]), j(g("field")),
        j([学籍番号：]), if named { g("student_id") } else { "" },
        j([氏名：]), author,
        j([指導教授：]), if named { g("supervisor") } else { "" },
      ))
      v(50pt)
    } else {
      v(60pt)
      c(text(size: 18pt, j([論　題])))
      v(20pt)
      c(text(size: 18pt, meta.title))
      v(1fr)
      {
        set text(size: 16pt)
        align(left, j([理工学研究科　総合理工学専攻]))
        v(18pt)
        if g("field") != "" { align(left, g("field")) }
        v(18pt)
        if named { align(left, [#g("student_id")　#author]) }
        v(65pt)
        if named {
          grid(
            columns: (auto, 1fr, auto),
            column-gutter: 10pt,
            align: left + top,
            j([指導教員]), if g("supervisor") != "" { g("supervisor") } else { line(length: 100%, stroke: .5pt) }, j([印]),
          )
        }
      }
      v(68pt)
    }
  }
  next()
  counter(page).update(1)
  set page(numbering: if doctoral { "i" } else { none }, footer: if doctoral { context align(center, counter(page).display("i")) } else { none }, footer-descent: 5mm)
  set heading(numbering: (..n) => if n.pos().len() == 1 { tr([第 #n.pos().first() 章], [Chapter #n.pos().first()]) } else { numbering("1.1", ..n.pos()) }, supplement: tr([節], [Section]))
  show heading: set text(size: size, weight: "bold")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 1): set block(above: baseline - 14pt, below: lead)
  if has("abstract") {
    if doctoral {
      align(left, j([博士論文要旨]))
      {
        set par(first-line-indent: 0pt)
        align(right, j([理工学研究科総合理工学専攻]))
        if g("field") != "" { align(right, j(g("field"))) }
        if named {
          if g("student_id") != "" { align(right, g("student_id")) }
          if author != "" { align(right, author) }
        }
      }
      v(lead)
      c(meta.title)
      if g("translated_title") != "" { c(if ja { e(g("translated_title")) } else { j(g("translated_title")) }) }
      v(lead)
    } else {
      h0(tr([論文要旨], [Thesis Abstract]), listed: false)
    }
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
    h0(j([論文要旨]), listed: false)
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
  set page(numbering: "1", footer: context align(center, counter(page).display("1")))
  counter(heading).update(0)
  let ap = state("kansai-sse-appendix", "")
  let num(n) = {
    let a = ap.get()
    if a != "" { a + "." + str(n) }
    else if doctoral and ja { str(n) }
    else { str(counter(heading).get().first()) + "." + str(n) }
  }
  show figure.where(kind: image): set figure(supplement: if doctoral { [Figure] } else { tr([図], [Figure]) }, numbering: num)
  show figure.where(kind: table): set figure(supplement: if doctoral { [Table] } else { tr([表], [Table]) }, numbering: num)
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
    if h.numbering != none { next() }
    if not (doctoral and ja) {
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
      show heading.where(level: 1): h => context {
        ap.update(numbering("A", counter(heading).get().first()))
        if doctoral and ja {
          counter(figure.where(kind: image)).update(0)
          counter(figure.where(kind: table)).update(0)
          counter(math.equation).update(0)
        }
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
