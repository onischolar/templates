#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: [])
  let has(x) = x not in (none, "", [], [ ], ())
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let sup(a) = affiliations(a).map(u => str(units.position(x => x == u) + 1)).join(",")
  let sect(k, name) = {
    if has(s(k)) {
      heading(level: 1, numbering: none, name)
      s(k)
    }
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper:"us-letter", margin:1in, numbering:"1", number-align:center)
  set text(font: latin-serif, size: 11pt, top-edge: 1em, bottom-edge: 0pt, lang: "en")
  set par(first-line-indent: 0pt, leading: 3pt, spacing: 6pt, justify: true)
  set heading(numbering: none)
  show heading: set text(size: 13pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 11pt, below: 3pt, sticky: true)
  show heading.where(level: 2): set text(size: 12pt)
  show heading.where(level: 3): set text(size: 11pt, style: "italic")
  show heading.where(level: 4).or(heading.where(level: 5)).or(heading.where(level: 6)): set text(size: 11pt, style: "italic", weight: "regular")

  set figure(gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show figure.caption: c => block(width: 100%, sticky: c.position == top, align(left, c))
  set table(align: left + top, inset: (x: 3pt, y: 3pt))
  show table.cell: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 8pt, below: 8pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  if has(meta.title) {block(width:100%,below:12pt,text(size:15pt,weight:"regular",meta.title))}
  if authors.len()>0 {
    for a in authors {
      block(width:100%,below:4pt,{
        strong(a.name)
        if affiliations(a).len()>0 {linebreak();affiliations(a).join("; ")}
        if has(a.at("email",default:"")) {linebreak();a.email}
      })
    }
  }
  if has(g("symposium")) { [*Symposium:* #g("symposium")]; parbreak() }
  if g("presentation_type",d:"unspecified")!="unspecified" { [*Presentation preference:* #(if g("presentation_type") == "oral" { "Oral" } else if g("presentation_type") == "poster" { "Poster" } else { g("presentation_type") })]; parbreak() }
  if has(g("focus")) { [*Primary focus:* #g("focus")]; parbreak() }
  if not meta.is_blind and has(g("presenter")) { [*Presenter:* #g("presenter")]; parbreak() }
  if meta.keywords_list.len()>0 { [*Keywords:* #meta.keywords_list.join("; ")]; parbreak() }
  if has(s("abstract")) {
    sect("abstract",[Abstract])
    if has(s("body")) {parbreak();s("body")}
  } else if has(s("body")) {
    heading(numbering:none)[Abstract]
    s("body")
  }
  if has(s("notes")) { parbreak(); s("notes") }
  if has(s("bibliography")) {
    heading(numbering: none)[References]
    render-bib(s("bibliography"), size: 10pt, leading: 2pt, entry-spacing: 2pt, hanging-indent: 1em)
  }
}
