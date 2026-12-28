#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let g(k, d: "") = {
    let x = meta.at(k, default: d)
    if x == "" or x == none { d } else { x }
  }
  let s(k) = slots.at(k, default: [])
  let doc-kind = g("degree_type", d: "doctorate")
  let doctoral = doc-kind == "doctorate"
  let kind = if doctoral { "Dissertation" } else { "Thesis" }
  let joint = if doctoral { g("joint_program", d: "none") } else { "none" }
  let school = "University of California San Diego"
  let partner = (
    "none": "", sdsu: "San Diego State University",
    csusm: "California State University, San Marcos",
    uci: "University of California, Irvine",
  ).at(joint, default: "")
  let degree = g("degree_name", d: if doctoral { if joint == "csusm" { "Doctor of Education" } else { "Doctor of Philosophy" } } else { "Master of Science" })
  let major = g("major")
  let year = g("year")
  let mph = not doctoral and degree == "Master of Public Health"
  let next() = pagebreak(weak: true)
  let single(c) = { set par(leading: 1.8pt, spacing: 1.8pt, first-line-indent: 0pt); c }
  let lines(..args) = single(stack(dir: ttb, spacing: 1.8pt, ..args))
  let center-lines(..args) = align(center, lines(..args))
  let noindent(c) = { set par(first-line-indent: 0pt); c }
  let only-author = names.join(", ")
  let parse-members(raw) = raw.split("\n").map(str.trim).filter(x => x != "").map(x => {
    let a = x.split("|").map(str.trim)
    (name: a.at(0), surname: a.at(1, default: a.at(0).split(" ").last()), campus: a.at(2, default: "ucsd"))
  })
  let chairs = if named { parse-members(g("chair")) } else { () }
  let cochairs = if named { parse-members(g("cochair")) } else { () }
  let others = if named { parse-members(g("committee")).sorted(key: x => lower(x.surname)) } else { () }
  let chairs = chairs.map(x => (..x, role: "Chair")) + cochairs.map(x => (..x, role: "Co-Chair"))
  let faculty = chairs + others.map(x => (..x, role: ""))
  let member(x) = (if g("professor_titles", d: "true") == "false" { "" } else { "Professor " }) + x.name + (if x.role == "" { "" } else { ", " + x.role })
  set document(title: meta.title, author: names)
  set page(paper: "us-letter", margin: 1in, header: none, number-align: center + bottom)
  set text(font: latin-serif + zh-serif, lang: "en", size: 12pt, top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(leading: 15.6pt, spacing: 15.6pt, first-line-indent: (amount: 36pt, all: true), justify: false)
  show heading: set text(size: 12pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: 15.6pt, below: 15.6pt, sticky: true)
  show link: set text(fill: black)
  show footnote.entry: it => single(text(size: 10pt, it))
  show list: it => noindent(it)
  show enum: it => noindent(it)
  show table.cell: it => single(it)
  set table(align: left + top)
  show figure.caption: it => single(it)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure(gap: 12pt)
  show figure.where(kind: table): f => context {
    let table-height = measure(f.body, width: 468pt).height
    let caption-height = if f.caption == none { 0pt } else { measure(single(f.caption.body), width: 468pt).height + 12pt }
    set block(breakable: table-height + caption-height > 648pt)
    let t = f.body.fields().at("children", default: (f.body,)).first()
    let header = t.fields().at("children", default: ()).first(default: none)
    if f.caption == none or header == none or header.func() != table.header { f }
    else {
      let n = t.columns.len()
      // The source table, header, cells and their tags remain intact.
      // Only the visual, automatically repeated head gets a continuation caption.
      set table(stroke: (_, y) => (bottom: if y == 0 { 0.5pt } else { none }))
      show table.cell: cell => context {
        let header-row = cell.y == 0
        let continued = header-row and here().page() > f.location().page()
        let caption = if continued {
          let number = numbering(f.numbering, ..f.caption.counter.at(f.location()))
          block(width: 468pt, above: 0pt, below: 0pt,
            align(center, single([#f.supplement #number: #f.caption.body, Continued])))
        } else { [] }
        let header-gap = if continued { measure(caption, width: 468pt).height + 12pt } else { 0pt }
        block(width: 468pt / n, above: 0pt, below: 0pt, {
          if header-row and cell.x == 0 {
            if continued { place(top + left, pdf.artifact(caption)) }
            place(top + left, dy: header-gap, line(length: 468pt, stroke: 0.9pt))
          }
          if continued { v(header-gap, weak: false) }
          single(cell)
        })
      }
      f
    }
  }
  let no-indent-heading(t) = noindent(align(center, heading(t, numbering: none)))
  let part(t, c) = { next(); no-indent-heading(t); c }
  let optional(t, k) = { if named and k in slots { part(t, s(k)) } }
  let entry-lines(c) = {
    set par(leading: 1.8pt, spacing: 1.8pt, first-line-indent: 0pt)
    show outline.entry: it => pad(bottom: 13.8pt, it)
    c
  }
  let list-page(t, k) = context {
    let target = figure.where(kind: k)
    if query(target).any(x => x.outlined) { part(t, entry-lines(outline(title: none, target: target))) }
  }

  // Title page. Each space is an original native layout separation, not an imported asset.
  let jdp = partner != ""
  v(if jdp { 13.8pt } else { 29pt })
  align(center, {
    center-lines(upper(school), ..if jdp { (upper(partner),) } else { () })
    v(29.4pt)
    single(meta.title)
    v(29.4pt)
    if mph {
      single([A thesis submitted in partial satisfaction of the requirements for the Master’s degree])
    } else {
      center-lines([A #lower(kind) submitted in partial satisfaction of the requirements], [for the degree #degree])
    }
    v(if jdp { 29.4pt } else { 70.8pt })
    single([in])
    v(if jdp { 29.4pt } else { 57pt })
    single(if mph { "Public Health" } else { major })
    v(if jdp { 29.4pt } else { 43.2pt })
    single([by])
    v(if jdp { 29.4pt } else { 43.2pt })
    single(only-author)
  })
  if faculty.len() > 0 {
    v(if jdp { 36.3pt } else { 58.2pt })
    noindent([Committee in charge:])
    v(0pt)
    pad(left: 36pt, {
      if not jdp { lines(..faculty.map(member)) }
      else {
        let local = faculty.filter(x => x.campus != "partner")
        let remote = faculty.filter(x => x.campus == "partner")
        if local.len() > 0 { single(school); pad(left: 36pt, lines(..local.map(member))) }
        if remote.len() > 0 { v(12pt); single(partner); pad(left: 36pt, lines(..remote.map(member))) }
      }
    })
  }
  v(1fr)
  align(center, single(year))
  v(if jdp { 25pt } else { 41.2pt })
  next()
  if named and meta.at("copyright", default: false) {
    v(1fr)
    align(center, single(stack(dir: ttb, spacing: 15.6pt, [Copyright], [#only-author, #year], [All rights reserved.])))
    v(27.6pt)
  } else {
    // A counted second page is mandatory even when the optional notice is omitted.
    box(height: 1pt)
  }
  next()
  set page(numbering: "i", footer-descent: 21.4pt)
  // Invisible to the reader: Typst records a real outline location, not white ink.
  [#metadata(none) <ucsd-approval>]
  v(1fr)
  pad(x: 49.2pt, single([The #lower(kind) of #only-author is approved, and it is acceptable in quality and form for publication on microfilm and electronically.]))
  if joint == "sdsu" and named {
    v(54pt)
    let signature-lines = others.map(x => "") + cochairs.map(x => "Co-Chair") + chairs.filter(x => x.role == "Chair").map(x => "Chair")
    for label in signature-lines {
      align(center, block(width: 384pt, single({
        line(length: 100%, stroke: 0.5pt)
        if label != "" { align(right, label) }
      })))
      v(if label == "" { 24.6pt } else { 13.8pt })
    }
    v(36pt)
  } else { v(252pt) }
  center-lines(school, ..if partner == "" { () } else { (partner,) }, [], year)
  v(1fr)
  optional("DEDICATION", "dedication")
  optional("EPIGRAPH", "epigraph")
  part("TABLE OF CONTENTS", entry-lines({
    context {
      let loc = locate(<ucsd-approval>)
      pad(bottom: 13.8pt, block(width: 100%, link(loc, [#upper(kind) APPROVAL PAGE #box(width: 1fr, repeat[.]) #numbering("i", counter(page).at(loc).first())])))
    }
    outline(title: none, depth: 3, indent: 18pt)
  }))
  if "abbreviations" in slots { part("LIST OF ABBREVIATIONS", single(s("abbreviations"))) }
  if "symbols" in slots { part("LIST OF SYMBOLS", single(s("symbols"))) }
  if "supplemental-files" in slots { part("LIST OF SUPPLEMENTAL FILES", single(s("supplemental-files"))) }
  list-page("LIST OF FIGURES", image)
  list-page("LIST OF SCHEMES", "scheme")
  list-page("LIST OF TABLES", table)
  list-page("LIST OF GRAPHS", "graph")
  optional("PREFACE", "preface")
  optional("ACKNOWLEDGEMENTS", "acknowledgements")
  if doctoral or (named and "biography" in slots) {
    part("VITA", if named { single({
      s("biography")
      if "publications" in slots { v(12pt); align(center, [PUBLICATIONS]); s("publications") }
      if "fields-of-study" in slots { v(12pt); align(center, [FIELDS OF STUDY]); s("fields-of-study") }
    }) } else { [] })
  }
  next()
  v(1.5in)
  {
    // The official abstract is a separate title block; retain its established geometry.
    show heading: set block(above: 0pt, below: 6.43pt)
    no-indent-heading("ABSTRACT OF THE " + upper(kind))
  }
  v(24pt)
  align(center, single(meta.title))
  v(24pt)
  align(center, single([by]))
  v(24pt)
  align(center, single(only-author))
  v(24pt)
  center-lines(if major == "" or mph { degree } else { [#degree in #major] },
    [#school#if year != "" { [, #year] }], ..if partner == "" { () } else { ([#partner#if year != "" { [, #year] }],) })
  if chairs.len() > 0 { v(12pt); center-lines(..chairs.map(member)) }
  v(12pt)
  {
    show figure.where(kind: image): set figure(alt:"Figure omitted from the abstract. Move it to the main text.")
    show figure.where(kind: table): set figure(alt:"Table omitted from the abstract. Move it to the main text.")
    show figure.where(kind: image): _ => block(width:100%, above:4pt, below:4pt, [Figure omitted from the abstract in this format. Move it to the main text.]); show figure.where(kind: table): _ => block(width:100%, above:4pt, below:4pt, [Table omitted from the abstract in this format. Move it to the main text.])
    show table: _ => [#metadata(none)<oni-ucsd-abstract-raw-table>]
    show image: _ => block(width:100%, above:4pt, below:4pt, [Figure omitted from the abstract in this format. Move it to the main text.])
    s("abstract")
    context if query(<oni-ucsd-abstract-raw-table>).len() > 0 {
      block(width:100%,above:4pt,below:4pt, [Uncaptioned table omitted from the abstract in this format. Move it to the main text.])
    }
  }
  next()
  set page(numbering: "1", footer-descent: 21.4pt)
  counter(page).update(1)
  {
    set heading(numbering: none)
    show heading.where(level: 1): it => {
      next()
      noindent(align(center, it))
    }
    slots.body
  }
  if "appendix" in slots { part("APPENDIX", s("appendix")) }
  if "endnotes" in slots { part("NOTES", single(s("endnotes"))) }
  if slots.bibliography not in (none,[],[ ]) {
    part("REFERENCES", noindent(render-bib(slots.bibliography, leading: 1.8pt, entry-spacing: 15.6pt)))
  }
}
