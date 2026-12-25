#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let value(key, default: "") = {
    let x = meta.at(key, default: default)
    if x in (none, "") { default } else { x }
  }
  let slot(key) = slots.at(key, default: [])
  let has(x) = x not in (none, [], "", [ ])
  let filled(key) = has(slot(key))
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name) }
  let author = names.join(", ")
  let doctoral = value("degree_type", default: "doctoral") == "doctoral"
  let work = if doctoral { "dissertation" } else { "thesis" }
  let degree = value("degree", default: if doctoral { "Doctor of Philosophy" } else { "Master of Science" })
  let major = value("major")
  let year = value("year")
  let lines(k) = if meta.is_blind { () } else { value(k).split("\n").map(str.trim).filter(has) }
  let chairs = lines("chairs")
  let members = lines("committee")
  let role = if chairs.len() > 1 { "Co-Chair" } else { "Chair" }
  let has-bib = filled("bibliography") or slots.at("bib_entries", default: ()).len() > 0
  let substantial = filled("body") or filled("abstract") or filled("introduction") or filled("appendix") or has-bib
  let double = 13.7pt
  let single = 1.6pt
  let next() = pagebreak(weak: true)
  let folio(fmt) = context place(top + center, dy: 1pt, counter(page).display(fmt))
  let centerline(c) = align(center, {
    set par(first-line-indent: 0pt, leading: double, spacing: double, justify: false)
    c
  })
  let plain(c) = {
    set par(first-line-indent: 0pt, leading: single, spacing: single)
    c
  }
  set document(title: meta.title, author: names, keywords: meta.at("keywords", default: ()))
  set text(font: latin-serif, size: 12pt, fill: black, lang: "en", region: "US", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: double, spacing: double, first-line-indent: (amount: 36pt, all: true), justify: false)
  set page(paper: "us-letter", margin: 1in, numbering: none, header: none, footer: none)
  show link: set text(fill: black)

  // Sample pages 30 and 35: groups of double-spaced lines with flexible intervening space.
  page(margin: 1in, paper: "us-letter", numbering: none, header: none, footer: none, {
    set par(first-line-indent: 0pt, leading: double, spacing: double)
    v(13pt)
    centerline([UNIVERSITY OF CALIFORNIA\ Los Angeles])
    v(1fr)
    centerline(meta.title)
    v(1fr)
    if doctoral {
      centerline([A dissertation submitted in partial satisfaction of the\ requirements for the degree #degree#if has(major) { [\ in #major] }])
    } else {
      centerline([A thesis submitted in partial satisfaction\ of the requirements for the degree #degree#if has(major) { [\ in #major] }])
    }
    v(25.7pt)
    centerline([by])
    v(25.7pt)
    if has(author) { centerline(author) }
    v(1fr)
    if has(year) { centerline(year) }
    v(4pt)
  })
  // The mandatory copyright leaf is not counted (even if blank).
  if substantial or has(author) {
    page(margin: 1in, paper: "us-letter", numbering: none, header: none, footer: none, {
      if not meta.is_blind and meta.at("copyright", default: true) and has(author) {
        v(1fr)
        centerline([© Copyright by\ #author\ #value("copyright_year", default: year)])
        v(4pt)
      }
    })
  }

  let section(t, listed: true) = heading(level: 1, outlined: listed, numbering: none, t)
  show heading: it => block(width: 100%, above: double, below: double, sticky: true, {
    set par(first-line-indent: 0pt, leading: double, spacing: double)
    set text(weight: if it.level == 1 and it.numbering == none { "regular" } else { "bold" })
    align(if it.level == 1 { center } else { left }, it)
  })
  let prelim(k, t) = if filled(k) { section(t); slot(k); next() }
  let list-index(t, selector) = context {
    if query(selector).len() > 0 {
      section(t)
      plain(outline(title: none, target: selector))
      next()
    }
  }

  if substantial {
    set page(numbering: "i", footer: folio("i"), footer-descent: 0pt)
    counter(page).update(2)
    // Samples 32 and 37.
    if filled("abstract") {
      v(39pt)
      section([ABSTRACT OF THE #upper(work)], listed: false)
      v(if doctoral { 25.7pt } else { 51.4pt })
      centerline(meta.title)
      v(25.7pt)
      centerline([by])
      v(25.7pt)
      if has(author) { centerline(author) }
      if not doctoral { v(25.7pt) }
      centerline([#degree#if has(major) { [ in #major] }])
      centerline([University of California, Los Angeles#if has(year) { [, #year] }])
      for chair in chairs { centerline([Professor #chair, #role]) }
      v(25.7pt)
      slot("abstract")
      next()
    }
    if not meta.is_blind and (has(author) or members.len() > 0 or chairs.len() > 0) {
      set par(first-line-indent: 0pt, leading: double, spacing: double)
      v(13pt)
      align(left, [The #work of #author is approved.])
      for member in members { centerline(member) }
      for chair in chairs { centerline([#chair, Committee #role]) }
      v(4 * double + 48pt)
      centerline([University of California, Los Angeles])
      if has(year) { centerline(year) }
      next()
      set par(first-line-indent: (amount: 36pt, all: true))
    }
    if not meta.is_blind and filled("dedication") { section([DEDICATION], listed: false); centerline(slot("dedication")); next() }
    context if query(heading.where(outlined: true)).len() > 0 {
      section([TABLE OF CONTENTS], listed: false)
      plain(outline(title: none, target: heading.where(outlined: true), depth: 4, indent: 18pt))
      next()
    }
    list-index([LIST OF FIGURES], figure.where(kind: image, outlined: true))
    list-index([LIST OF TABLES], figure.where(kind: table, outlined: true))
    prelim("symbols", [LIST OF SYMBOLS])
    prelim("nomenclature", [LIST OF ABBREVIATIONS])
    if not meta.is_blind {
      prelim("acknowledgements", [ACKNOWLEDGMENTS])
      if doctoral and filled("biography") { prelim("biography", [VITA]) }
    }

    if filled("introduction") or filled("body") or filled("appendix") or has-bib {
      set page(numbering: "1", footer: folio("1"), footer-descent: 0pt)
      counter(page).update(1)
      show footnote.entry: it => plain(it)
      show quote.where(block: true): set par(leading: single, spacing: single, first-line-indent: 0pt)
      set table(align: left + top)
      show table.cell: set par(leading: single, spacing: single, first-line-indent: 0pt)
      set figure(gap: 7pt)
      show figure.where(kind: table): set figure.caption(position: top)
      show figure.where(kind: image): set figure.caption(position: bottom)
      show figure.caption: it => block(width: 100%, sticky: it.kind == table, plain(it))
      let content-seq(c) = if c.has("children") { c.children } else { (c,) }
      let major-heading(c) = c.func() == heading and (c.fields().at("level", default: auto) == 1 or (c.fields().at("level", default: auto) == auto and c.fields().at("depth", default: 1) == 1))
      let chapters(c) = {
        for item in content-seq(c) {
          if major-heading(item) { next() }
          item
        }
      }
      if filled("introduction") {
        set heading(numbering:none)
        if not content-seq(slot("introduction")).any(major-heading){section([INTRODUCTION])}
        slot("introduction")
      }
      if filled("body") {
        if filled("introduction") { next() }
        counter(heading).update(0)
        set heading(numbering: "1.1", supplement: [Chapter])
        chapters(slot("body"))
      }
      if filled("appendix") {
        next()
        counter(heading).update(0)
        set heading(numbering: (..n) => {
          let ns = n.pos()
          if ns.len() == 1 { [Appendix #numbering("A", ns.first())] }
          else { numbering("A.1", ..ns) }
        }, supplement: [Appendix])
        chapters(slot("appendix"))
      }
      if has-bib {
        next()
        section([REFERENCES])
        render-bib(slot("bibliography"), size: 12pt, leading: single, entry-spacing: double, hanging-indent: 36pt)
      }
    }
  }
}
