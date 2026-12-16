#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).join(", ") } else { "" }
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let degree = g("degree_name")
  let doctoral = degree == "" or degree.starts-with("Doctor of ") or degree in ("Ph.D.", "PhD", "D.M.A.", "DMA", "J.S.D.", "JSD")
  let (degree, suffix) = if degree in ("Doctor of Musical Arts", "D.M.A.", "DMA") { ("Doctor of Musical Arts", "D.M.A.") }
    else if degree in ("Doctor of the Science of Law", "J.S.D.", "JSD") { ("Doctor of the Science of Law", "J.S.D.") }
    else if doctoral { (if degree.starts-with("Doctor of ") { degree } else { "Doctor of Philosophy" }, "Ph.D.") }
    else { (degree, "") }
  let mfa = g("degree_name") in ("Master of Fine Arts", "M.F.A.", "MFA")
  let one(c) = {
    set par(leading: 2.5pt, spacing: 2.5pt, first-line-indent: 0pt)
    c
  }
  let next() = pagebreak(weak: true)
  let head(t, listed: true) = align(center, heading(
    numbering: none, outlined: listed, text(size: 12pt, weight: "regular", upper(t))))
  let part(t, c, listed: true) = { next(); head(t, listed: listed); c }
  let opt(t, k, tight: false) = {
    if k in slots { part(t, if tight { one(s(k)) } else { s(k) }) }
  }
  let media-list(t, k) = context {
    let target = figure.where(kind: k)
    if query(target).any(x => x.outlined) {
      part(t, one(outline(title: none, target: target)))
    }
  }
  let area = (left: 1.6in, right: 1.1in, top: 1in, bottom: 1.1in)
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set page(paper: "us-letter", margin: area, numbering: none, footer-descent: 13.2pt)
  set text(font: latin-serif + zh-serif, lang: "en", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 12pt, spacing: 12pt)
  show quote.where(block: true): x => one(x)
  show list: it => one(it)
  show enum: it => one(it)
  show terms: it => one(it)
  show table: it => one(it)
  show figure.caption: it => one(it)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: "illustration"): set figure(supplement: [Illustration])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 2pt)
  set footnote.entry(gap: 9pt)
  align(center, {
    v(.5in)
    one(text(size: if meta.title.len() > 200 { 15pt } else { 18pt }, upper(meta.title)))
    v(1fr)
    let kind = if doctoral { "Dissertation" } else { "Thesis" }
    stack(dir: ttb, spacing: 12pt,
      [A #kind], [Presented to the Faculty of the Graduate School], [of Cornell University],
      [in Partial Fulfillment of the Requirements for the Degree of], degree)
    v(1fr)
    if names != "" { block[by]; block[#names] }
    block[#g("conferral_month") #g("conferral_year")]
    v(.25in)
  })
  next()
  if named { align(center + horizon, [© #g("conferral_year") #names]) } else { block(height: 1pt, []) }
  pagebreak()
  if not mfa or ("abstract" in slots and s("abstract") != []) {
    if doctoral {
      align(center, {
        v(.1in)
        stack(dir: ttb, spacing: 3pt, upper(meta.title),
          ..if named { ([#names, #suffix],) } else { () }, [Cornell University #g("conferral_year")])
      })
    } else { head("Abstract", listed: false) }
    {
      show figure: none
      show image: none
      show table: none
      s("abstract")
    }
    next()
  }
  set page(numbering: "i", number-align: center + bottom)
  counter(page).update(3)
  part("Biographical Sketch", if named { s("biographical-sketch") } else { [] })
  if named and "dedication" in slots {
    next()
    v(1fr)
    {
      show heading: _ => []
      heading(numbering: none)[DEDICATION]
    }
    align(center, s("dedication"))
    v(1fr)
  }
  part("Acknowledgements", if named { s("acknowledgements") } else { [] })
  part("Table of Contents", one(outline(title: none, indent: 15pt)), listed: false)
  media-list("List of Figures", image)
  media-list("List of Illustrations", "illustration")
  media-list("List of Tables", table)
  opt("List of Abbreviations", "abbreviations", tight: true)
  opt("List of Symbols", "symbols", tight: true)
  opt("Preface", "preface")
  next()
  set page(numbering: "1")
  counter(page).update(1)
  {
    set heading(numbering: (..ns) => {
      let n = ns.pos()
      if n.len() == 1 { [CHAPTER #n.first()] } else { numbering("1.1", ..n) }
    })
    show heading.where(level: 1): h => { next(); align(center, one(h)) }
    if "papers-option" in slots {
      show heading.where(level: 2): h => {
        if h.body == [References] { next(); align(center, text(size: 12pt, upper(h.body))) }
        else { h }
      }
      slots.body
    } else { slots.body }
  }
  if "volume-two" in slots { part("Volume II", s("volume-two")) }
  if "landscape-figure" in slots {
    next()
    align(center + horizon, rotate(-90deg, reflow: true,
      block(width: 8.5in, height: 5.7in, s("landscape-figure"))))
  }
  // Layout can preserve several author-supplied sheets under one caption and folio series.
  if "exhibit-caption" in slots {
    next()
    let k = if "exhibit-as-table" in slots { table } else { image }
    align(center + horizon, figure([], kind: k, caption: s("exhibit-caption")))
    for (i, key) in ("exhibit-first", "exhibit-second", "exhibit-third", "exhibit-fourth").enumerate() {
      if key in slots {
        next()
        if i > 0 { align(center, context [#if k == table [Table] else [Figure] #counter(figure.where(kind: k)).display("1") (Continued)]) }
        align(center + horizon, s(key))
      }
    }
  }
  if "foldout" in slots {
    next()
    page(width: 17in, height: 11in, margin: area, align(center + horizon, s("foldout")))
  }
  if "appendix" in slots {
    part("Appendix", {
      set heading(numbering: (..ns) => {
        let n = ns.pos().filter(x => x > 0)
        numbering("A.1", ..n)
      })
      counter(heading).update((0,))
      s("appendix")
    })
  }
  if slots.bibliography != none {
    let title = if "works-cited" in slots { "Works Cited" } else if "references-heading" in slots { "References" } else { "Bibliography" }
    part(title, render-bib(slots.bibliography, leading: 2.5pt, entry-spacing: 24pt))
  }
  opt("Glossary", "glossary", tight: true)
  opt("Index", "index", tight: true)
}
