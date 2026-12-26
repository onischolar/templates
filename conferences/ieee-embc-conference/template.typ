#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], [ ])
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations(a) = a.at("affiliation_list", default: ()).map(u => if u.at("name_en", default: "") != "" { u.name_en } else { u.name }).filter(u => u != "").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let marks(a) = affiliations(a).map(u => str(units.position(x => x == u) + 1)).join(",")
  let sec(k, title, lev: 1) = {
    if has(s(k)) {
      heading(level: lev, numbering: none, outlined: false, title)
      s(k)
    }
  }
  let bib(size: 10pt, lead: 3pt) = {
    if has(s("bibliography")) {
      heading(level: 1, numbering: none, outlined: false)[References]
      render-bib(s("bibliography"), size: size, leading: lead, entry-spacing: lead, hanging-indent: 12pt)
    }
  }

  set document(title: if has(meta.title) { meta.title } else { "EMBC poster manuscript" }, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: (left: 54pt, right: 51.3pt, top: 54pt, bottom: 54pt), columns: 2, numbering: none, header: none, footer: none)
  set columns(gutter: 12.3pt)

  set text(font: ("Times New Roman",) + latin-serif, lang: "en", size: 10pt, top-edge: 0.8em, bottom-edge: -0.2em, hyphenate: true)
  set par(justify: true, leading: 2pt, spacing: 2pt, first-line-indent: (amount: 10pt, all: true))
  let nums(..args) = {
    let n = args.pos()
    if n.len() == 1 { numbering("I.", n.last()) }
    else if n.len() == 2 { numbering("A.", n.last()) }
    else if n.len() == 3 { numbering("1)", n.last()) }
    else { numbering("a)", n.last()) }
  }
  set heading(numbering: nums)
  show heading: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show heading: set block(above: 7pt, below: 4pt, sticky: true)
  show heading: set text(size: 10pt, weight: "regular")
  show heading.where(level: 1): smallcaps
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic")
  set math.equation(numbering: "(1)")
  set figure(gap: 4pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure(supplement: [TABLE], numbering: "I")
  show figure.where(kind: table): set figure.caption(position: bottom)
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 8pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show figure.caption: set align(left)
  show table: set text(size: 8pt)
  set table(inset: (x: 3pt, y: 4pt))
  show table: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)

  show figure.where(kind: table): set figure.caption(position: top, separator: [  ])
  show figure.caption.where(kind: table): set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  if has(meta.title) or authors.len() > 0 {
    place(top + center, scope: "parent", float: true, block(width: 100%, below: 12pt, {
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
      v(17pt)
      if has(meta.title) { block(width: 100%, below: 10pt, align(center, text(size: 16pt, weight: "bold", meta.title))) }
      if authors.len() > 0 { block(width: 100%, below: 6pt, align(center, text(size: 11pt, authors.map(a => a.name).join(", ", last: " and ")))) }
    }))
  }
  if not meta.is_blind and (units.len() > 0 or has(g("correspondence")) or authors.any(a => has(a.at("email", default: ""))) or has(s("funding"))) {
    footnote(numbering: n => "", {
      if has(s("funding")) { s("funding"); parbreak() }
      for (i,u) in units.enumerate() {
        [#authors.filter(a=>u in affiliations(a)).map(a=>a.name).join(", "), #u.]
        parbreak()
      }
      if has(g("correspondence")) { [Corresponding author: #g("correspondence")]; parbreak() }
      else {
        for a in authors.filter(a=>has(a.at("email",default:""))) { [#a.name: #a.email]; parbreak() }
      }
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")) { block(above: 0pt, below: 7pt, text(size: 9pt, weight: "bold", [#emph[Abstract]—#s("abstract")])) }
  if has(s("clinical-relevance")) { block(above: 7pt, below: 7pt, text(size: 9pt, weight: "bold", [#emph[Clinical Relevance]—#s("clinical-relevance")])) }
  s("body")
  sec("ethics", [Ethics])
  if not meta.is_blind { sec("acknowledgements", [Acknowledgment]) }
  bib(size: 8pt, lead: 1.5pt)
  if has(s("appendix")) { s("appendix") }
}
