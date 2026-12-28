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
  let output = g("output", default: "thesis")
  let size = 12pt
  let baseline = 22pt
  let lead = baseline - size
  let c(t) = block(width: 100%, align(center, t))
  let next() = pagebreak(weak: true)
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let master-title = if degree == "master-project" { j([特定の課題についての研究成果]) } else { j([修士論文]) }
  let alt-title = if g("translated_title") != "" { if ja { e([（#g("translated_title")）]) } else { j([（#g("translated_title")）]) } } else { none }
  set document(title: meta.title, author: if author == "" { () } else { (author,) })
  set page(paper: "a4", margin: (left: 25mm, right: 15mm, top: 25mm, bottom: 25mm), numbering: none)
  set text(font: tr(zh-serif, latin-serif), lang: tr("ja", "en"), region: tr("JP", "US"), size: size, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: size, all: true), leading: lead, spacing: lead)
  let master-cover(inner: false, summary: false) = {
    set par(justify: false, first-line-indent: 0pt, leading: 14pt, spacing: 0pt)
    v(45pt)
    c(text(size: 20pt, master-title))
    if not inner {
      v(35pt)
      if g("fiscal_year") != "" { c(text(size: 18pt, j([#g("fiscal_year") 年度]))) }
    }
    if inner or summary {
      v(if inner { 92pt } else { 28pt })
      if summary { c(text(size: 18pt, j(if degree == "master-project" { [研究成果内容の要旨] } else { [論文内容の要旨] }))); v(12pt) }
      c(text(size: 18pt, meta.title))
      if alt-title != none { v(12pt); c(text(size: 14pt, alt-title)) }
    }
    if not inner {
      v(1fr)
      c(text(size: 16pt, j([近畿大学大学院])))
      v(10pt)
      c(text(size: 16pt, j([#g("graduate_school") #g("department")])))
      v(12pt)
      if named and g("student_id") != "" { c(text(size: 16pt, g("student_id"))); v(12pt) }
      if author != "" { c(text(size: 16pt, author)) }
      v(90pt)
    }
  }
  let doctoral-cover(inner: false, summary: false) = {
    set par(justify: false, first-line-indent: 0pt, leading: 15pt, spacing: 0pt)
    v(35pt)
    let english-inner = not ja and inner
    c(text(size: 42pt, if english-inner { e([Doctoral Dissertation]) } else { j([博士学位論文]) }))
    if summary { v(22pt); c(text(font: tr(zh-sans, latin-sans), size: 22pt, weight: "bold", if english-inner { [Abstract] } else { j([論文要旨]) })) }
    v(55pt)
    c(text(font: tr(zh-sans, latin-serif), size: 18pt, weight: if ja { "bold" } else { "regular" }, meta.title))
    if alt-title != none and not english-inner { v(12pt); c(text(size: 18pt, alt-title)) }
    v(1fr)
    if inner and g("submission_date") != "" { c(text(size: 12pt, if english-inner { e(g("submission_date")) } else { j(g("submission_date")) })); v(32pt) }
    if degree != "doctor-thesis" {
      c(text(size: 16pt, if english-inner { e([Kindai University Graduate School]) } else { j([近畿大学大学院]) }))
      v(10pt)
      if english-inner {
        if g("graduate_school_en") != "" { c(text(size: 16pt, e(g("graduate_school_en")))) }
        if g("department_en") != "" { c(text(size: 16pt, e(g("department_en")))) }
      } else { c(text(size: 16pt, j([#g("graduate_school") #g("department")]))) }
      v(24pt)
    }
    if author != "" {
      let n = if english-inner and g("author_latin") != "" { g("author_latin") } else { author }
      c(text(font: tr(zh-sans, latin-serif), size: 18pt, weight: if ja { "bold" } else { "regular" }, n))
    }
    v(60pt)
  }
  if output == "summary" {
    {
      set text(font: latin-serif, lang: "en")
      set par(justify: false, first-line-indent: 0pt, leading: 14pt, spacing: 0pt)
      v(95pt)
      c(text(size: 18pt, [SUMMARY]))
      v(65pt)
      c(text(size: 14pt, if ja and g("translated_title") != "" { g("translated_title") } else { meta.title }))
      v(1fr)
      if author != "" { c(text(size: 18pt, if g("author_latin") != "" { g("author_latin") } else { author })) }
      v(110pt)
    }
    next()
    counter(page).update(1)
    set page(numbering: "1")
    if has("abstract-en") { e(s("abstract-en")) } else if not ja and has("abstract") { e(s("abstract")) }
  } else if output == "abstract" {
    if doctoral { doctoral-cover(inner: true, summary: true) } else { master-cover(summary: true) }
    next()
    counter(page).update(1)
    set page(numbering: "1")
    if has("abstract") { s("abstract") }
    if ja and has("abstract-en") { parbreak(); e(s("abstract-en")) }
    if not ja and has("abstract-ja") { parbreak(); j(s("abstract-ja")) }
    if doctoral and named and has("publications") {
      next()
      c(text(size: 14pt, weight: "bold", tr([研究業績一覧表], [List of Research Publications])))
      v(lead)
      s("publications")
    }
  } else {
    if doctoral { doctoral-cover() } else { master-cover() }
    next()
    let omitted-section-notice={
      if has("abstract") or has("abstract-en") or has("abstract-ja") {
        block(width:100%,above:8pt,below:8pt,tr(
        [この提出用本文PDFには論文要旨が含まれません。出力形式から「要旨」または「英文要旨」を選択して別ファイルを作成してください。],
        [The abstract is not included in this thesis PDF. Select Separate abstract or English summary in the export options to create the separate file.]
        ))
      }
    }
    if doctoral { doctoral-cover(inner: true) } else { master-cover(inner: true) }
    next()
    counter(page).update(1)
    set page(numbering: "i", footer-descent: 5mm)
    set heading(numbering: (..n) => if n.pos().len() == 1 { tr([第 #n.pos().first() 章], [Chapter #n.pos().first()]) } else { numbering("1.1", ..n.pos()) }, supplement: tr([節], [Section]))
    show heading: set text(font: tr(zh-sans, latin-serif), size: size, weight: "bold")
    show heading: set par(first-line-indent: 0pt)
    show heading: set block(sticky: true, above: lead, below: lead)
    show heading.where(level: 1): set text(size: 16pt)
    show heading.where(level: 1): set block(above: baseline - 16pt, below: lead)
    show heading.where(level: 2): set text(size: 14pt)
    show heading.where(level: 2): set block(above: baseline - 14pt, below: lead)
    context {
      if query(heading.where(outlined: true)).len() > 0 {
        {outline(title: tr([目次], [Table of Contents]), depth: 3, indent: 16pt);omitted-section-notice}
        next()
      }else{omitted-section-notice}
    }
    if has("symbols") { h0(tr([記号一覧], [List of Symbols])); s("symbols"); next() }
    counter(page).update(1)
    set page(numbering: "1", footer-descent: 5mm)
    counter(heading).update(0)
    let ap = state("kindai-appendix", "")
    let num(n) = {
      let a = ap.get()
      if a != "" { a + "." + str(n) } else { str(counter(heading).get().first()) + "." + str(n) }
    }
    show figure.where(kind: image): set figure(supplement: tr([図], [Figure]), numbering: num)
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
        set heading(numbering: (..n) => if n.pos().len() == 1 { tr([付録 #numbering("A", n.pos().first())], [Appendix #numbering("A", n.pos().first())]) } else { numbering("A.1", ..n.pos()) }, supplement: tr([付録], [Appendix]))
        show heading.where(level: 1): h => context { ap.update(numbering("A", counter(heading).get().first())); h }
        s("appendix")
      }
    }
    if has("bibliography") or has("bib_manual") {
      next()
      h0(tr([文献], [References]))
      render-bib(s("bibliography"), size: size, leading: lead, hanging-indent: 18pt)
    }
    if named and has("acknowledgements") {
      next()
      set page(numbering: if doctoral { none } else { "1" })
      h0(tr([謝辞], [Acknowledgments]), listed: not doctoral)
      s("acknowledgements")
    }
  }
}
