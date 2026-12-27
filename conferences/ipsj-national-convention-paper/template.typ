#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let v(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let authors = if meta.is_blind { () } else { meta.authors }
  let local = meta.lang_code != "en"
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let orgs = authors.map(units).flatten().dedup(key: u => u.name)
  let en-authors = authors.filter(a => has(a.at("name_en", default: "")))
  let en-orgs = en-authors.map(units).flatten().dedup(key: u => u.name).filter(u => has(u.at("name_en", default: "")))
  let enname(a) = a.at("name_en", default: "")
  let mark(n) = ("†", "‡", "§", "¶").at(n - 1, default: str(n))
  let markup(a, english: false) = {
    let u = if english { en-orgs } else { orgs }
    units(a).filter(z => u.any(t => t.name == z.name)).map(z => mark(orgs.position(t => t.name == z.name) + 1)).join(",")
  }
  let byline(english: false, superscripts: true) = {
    let group = if english { en-authors } else { authors }
    group.map(a => {
      let indexes = markup(a, english: english)
      let name = if english { enname(a) } else { a.name }
      [#name#if superscripts and has(indexes) { super(indexes) }]
    }).join(if english { [, ] } else { [、] })
  }
  let orgline(english: false, superscripts: true) = {
    let group = if english { en-orgs } else { orgs }
    group.enumerate().map(((i, u)) => {
      let name = if english { u.name_en } else { u.name }
      [#name#if superscripts { super(mark(orgs.position(t => t.name == u.name) + 1)) }]
    }).join([、])
  }
  let centered(z, part, bold: false, gap: 4pt, face: zh-serif) = {
    block(width: 100%, below: gap, align(center, text(size: z, font: face, weight: if bold { "bold" } else { "regular" }, part)))
  }
  let emails = authors.filter(a => has(a.at("email", default: ""))).map(a => a.email).dedup()
  let presenter = v("presenter_index", d: 1)
  let member(i) = v("member_types").split(",").at(i, default: "")
  let marked-names(english: false, marker: "circle", grouped: false, categories: false) = {
    let group = if english { en-authors } else { authors }
    group.map(a => {
      let i = authors.position(z => z.name == a.name)
      let name = if english { enname(a) } else { a.name }
      let role = member(i)
      let u = if english { units(a).filter(z => has(z.at("name_en", default: ""))).map(z => z.name_en).join("/") } else { units(a).map(z => z.name).join("/") }
      [#if i + 1 == presenter and marker == "circle" [○]#if categories and has(role) [(#role)]#name#if i + 1 == presenter and marker == "star" { super("*") }#if grouped and has(u) [(#u)]]
    }).join(if english { [, ] } else { [、] })
  }
  let columns-count = 2
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (top: 30mm, bottom: 25mm, left: 20mm, right: 20mm), columns: columns-count, numbering: none)
  set columns(gutter: 7mm)
  set text(font: zh-serif, lang: meta.lang_code, size: 10.5pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3.1pt, spacing: 3.1pt, first-line-indent: (amount: 1em, all: true), justify: true)
  set heading(numbering: "1.1")
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 2): set text(size: 10.5pt)
  show heading.where(level: 3): set text(size: 10.5pt)
  show heading.where(level: 4): set text(size: 10.5pt)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 7pt, below: 4pt, sticky: true)
  set math.equation(numbering: "(1)")
  set figure(gap: 5pt)
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 4pt, justify: false)
  show figure.caption.where(position: top): set block(sticky: true)
  show figure: set block(above: 7pt, below: 7pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 4pt)
  show table: set text(size: 9pt)
  set table(inset: (x: 3pt, y: 3pt))
  show figure.where(kind: table): set figure.caption(position: top)
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(leading: 3pt, first-line-indent: 0pt)
  let first-page = {
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    if has(meta.title) { centered(16pt, meta.title, bold: true, face: zh-strong, gap: 5pt) }
    if authors.len() > 0 { centered(10.5pt, byline(), bold: true, gap: 4pt, face: zh-serif) }
    if orgs.len() > 0 { centered(10.5pt, orgline(), bold: false, gap: 7pt, face: zh-serif) }
    block(height: 12pt)
  }
  if columns-count == 2 { place(top, scope: "parent", float: true, first-page) } else { first-page }
  if has(v("title_en")) or en-authors.len() > 0 {
    footnote(numbering: n => [])[
      #set text(size: 8pt, font: latin-serif, lang: "en")
      #if has(v("title_en")) { v("title_en"); linebreak() }
      #for a in en-authors {
        [#if has(markup(a, english: true)) { super(markup(a, english: true)) } #enname(a)#if units(a).any(u => has(u.at("name_en", default: ""))) [(#units(a).filter(u => has(u.at("name_en", default: ""))).map(u => u.name_en).join("; "))]]
        linebreak()
      }
    ]
  }
  if has(s("abstract")) { s("abstract"); parbreak() }
  if has(s("abstract-en")) { text(font: latin-serif, lang: "en", s("abstract-en")); parbreak() }
  s("body")
  if not meta.is_blind and has(s("acknowledgements")) {
    heading(numbering: none, outlined: false, if local { [謝辞] } else { [Acknowledgements] })
    s("acknowledgements")
  }
  if has(s("bibliography")) {
    heading(numbering: none, outlined: false, if local { [文献] } else { [References] })
    render-bib(s("bibliography"), size: 9.5pt, leading: 3pt, entry-spacing: 3pt, hanging-indent: 10pt)
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: "A.1")
    s("appendix")
  }
}
