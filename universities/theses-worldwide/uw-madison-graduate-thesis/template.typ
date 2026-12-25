#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, fallback: "") = {
    let a = meta.at(k, default: fallback)
    if a in (none, "") { fallback } else { a }
  }
  let src(k) = slots.at(k, default: [])
  let has(x) = x not in (none, "", [], [ ])
  let present(k) = has(src(k))
  let doctoral = get("degree_type", fallback: "doctoral") == "doctoral"
  let degree = get("degree", fallback: if doctoral { "Doctor of Philosophy" } else { "Master of Science" })
  let major = get("major")
  let year = get("year")
  let public-names = if meta.is_blind { () } else { meta.authors.map(a => a.name) }
  let author = public-names.join(", ")
  let date = if meta.is_blind { "" } else { get("oral_date") }
  let team = if meta.is_blind { () } else { get("committee").split("\n").map(str.trim).filter(has) }
  let db = 13.7pt
  let sg = 1.6pt
  let next() = pagebreak(weak: true)
  let has-bib = present("bibliography") or slots.at("bib_entries", default: ()).len() > 0
  let has-main = present("body") or present("introduction") or present("appendix") or has-bib
  let tight(c) = {
    set par(leading: sg, spacing: sg, first-line-indent: 0pt, justify: false)
    c
  }
  let line(c, gap: 0pt) = block(width: 100%, above: 0pt, below: gap, sticky: true, {
    set par(leading: db, spacing: db, first-line-indent: 0pt, justify: false)
    align(center, c)
  })
  set document(title: meta.title, author: public-names, keywords: meta.at("keywords", default: ()))
  set text(font: if doctoral { latin-sans } else { latin-serif }, size: 12pt, top-edge: 1em, bottom-edge: 0pt, fill: black, lang: "en", region: "US")
  set par(leading: db, spacing: db, first-line-indent: (amount: 36pt, all: true), justify: false)
  show link: set text(fill: black)
  set page(paper: "us-letter", margin: 1in, header: none, footer: none, numbering: none)

  // Independent cover layout matching the university's 2027 degree-specific samples.
  page(paper: "us-letter", margin: 1in, header: none, footer: none, numbering: none, {
    if doctoral {
      v(26pt)
      line(meta.title, gap: 41pt)
      line([By], gap: 12pt)
      if has(author) { line(author, gap: 44pt) }
      line([A dissertation submitted in partial fulfillment of], gap: 20pt)
      line([the requirements for the degree of], gap: 20pt)
      line(degree, gap: 20pt)
      if has(major) { line([(#major)], gap: 20pt) }
      line([at the], gap: 20pt)
      line([UNIVERSITY OF WISCONSIN–MADISON], gap: 20pt)
      if has(year) { line(year) }
      if has(date) or team.len() > 0 {
        v(1fr)
        block(width: 100%, {
          set par(leading: sg, spacing: sg, first-line-indent: 0pt)
          if has(date) {
            [Date of final oral examination: #date]
            v(17pt)
          }
          if team.len() > 0 {
            [The dissertation is approved by the following members of the Final Oral Committee:]
            block(inset: (left: 36pt), team.join(linebreak()))
          }
        })
        v(44pt)
      }
    } else {
      set text(size: 13pt)
      v(1fr)
      line(meta.title, gap: 23pt)
      line([by], gap: 16pt)
      if has(author) { line(author, gap: 67pt) }
      line([A thesis submitted in partial fulfillment of], gap: 16pt)
      line([the requirements for the degree of], gap: 36pt)
      line(degree, gap: 16pt)
      if has(major) { line([(#major)], gap: 62pt) }
      line([at the], gap: 16pt)
      line([UNIVERSITY OF WISCONSIN–MADISON], gap: 16pt)
      if has(year) { line(year) }
      v(1fr)
    }
    counter(page).update(0)
  })
  if not meta.is_blind and meta.at("copyright", default: false) and has(author) {
    page(paper: "us-letter", margin: 1in, header: none, footer: none, numbering: none, {
      set text(font: latin-serif, size: 14pt)
      v(1fr)
      line([© Copyright by #author#if has(year) { [ #year] }], gap: 12pt)
      line([All Rights Reserved])
      v(43pt)
      counter(page).update(0)
    })
  }
  let section(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  show heading: it => block(width: 100%, above: db, below: db, sticky: true, {
    set text(weight: "bold")
    set par(first-line-indent: 0pt, leading: db, spacing: db)
    align(if it.level == 1 { center } else { left }, it)
  })
  let prelim(k,t) = if present(k) { section(t); src(k); next() }
  let list-page(t, selector) = context {
    if query(selector).len() > 0 {
      section(t)
      tight(outline(title: none, target: selector))
      next()
    }
  }
  if has-main or present("abstract") or present("dedication") or present("acknowledgements") {
    set page(numbering: "i", header: auto, number-align: top + right, header-ascent: 4pt)
    counter(page).update(1)
    if not meta.is_blind {
      prelim("dedication", [Dedication])
      prelim("acknowledgements", [Acknowledgments])
    }
    context if query(heading.where(outlined: true)).len() > 0 {
      section([Table of Contents], listed: false)
      tight(outline(title: none, target: heading.where(outlined: true), depth: 4, indent: 18pt))
      next()
    }
    list-page([List of Figures], figure.where(kind: image, outlined: true))
    list-page([List of Tables], figure.where(kind: table, outlined: true))
    prelim("symbols", [List of Symbols])
    prelim("nomenclature", [List of Abbreviations])
    prelim("abstract", [Abstract])
    if has-main {
      set page(numbering: "1", header: auto, number-align: top + right, header-ascent: 4pt)
      counter(page).update(1)
      next()
      show quote.where(block: true): set par(leading: sg, spacing: sg, first-line-indent: 0pt)
      show footnote.entry: it => tight(it)
      set table(align: left + top)
      show table.cell: set par(leading: sg, spacing: sg, first-line-indent: 0pt)
      set figure(gap: 7pt)
      show figure.caption: it => block(width: 100%, sticky: it.kind == table, tight(it))
      let seq(x) = if x.has("children") { x.children } else { (x,) }
      let chapter(x) = x.func() == heading and (x.fields().at("level", default: auto) == 1 or (x.fields().at("level", default: auto) == auto and x.fields().at("depth", default: 1) == 1))
      let flow(x) = {
        for item in seq(x) {
          if chapter(item) { next() }
          item
        }
      }
      if present("introduction"){
        set heading(numbering:none)
        if not seq(src("introduction")).any(chapter){section([Introduction])}
        src("introduction")
        next()
      }
      if present("body") {
        counter(heading).update(0)
        set heading(numbering: "1.1", supplement: [Chapter])
        flow(src("body"))
      }
      if has-bib {
        next()
        section([References])
        render-bib(src("bibliography"), size: 12pt, leading: sg, entry-spacing: db, hanging-indent: 36pt)
      }
      if present("appendix") {
        next()
        counter(heading).update(0)
        set heading(numbering: (..n) => {
          let ns = n.pos()
          if ns.len() == 1 { [Appendix #numbering("A", ns.first())] } else { numbering("A.1",..ns) }
        }, supplement: [Appendix])
        flow(src("appendix"))
      }
    }
  }
}
