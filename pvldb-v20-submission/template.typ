#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind = meta.is_blind
  let authors = if blind { () } else { meta.authors }
  let field(k, fallback: "") = { let v = meta.at(k, default: ""); if v == "" or v == none { fallback } else { v } }
  let cat = field("paper_category")
  let tags = ("Experiment, Analysis & Benchmark", "Scalable Data Science", "Vision")
  let suffix = if cat in tags and not meta.title.ends-with("[" + cat + "]") { " [" + cat + "]" } else { "" }
  let title = meta.title + suffix
  let short = field("short_title", fallback: title)
  let issue = field("issue", fallback: "1")
  let pp = field("proceedings_pages", fallback: "XXX-XXX")
  let doi = if blind { "XX.XX/XXX.XX" } else { field("proceedings_doi", fallback: "XX.XX/XXX.XX").replace(regex("^https?://(dx\\.)?doi\\.org/"), "") }
  let doi-text = if doi == "XX.XX/XXX.XX" { [doi:#doi] } else { link("https://doi.org/" + doi)[doi:#doi] }
  let artifact = if blind { "" } else { field("artifact_url") }
  let names = authors.map(a => a.name)
  let folio = context if counter(page).get().first() > 1 {
    align(center, text(size: 6pt, counter(page).display("1")))
  }
  let setup = (paper: "us-letter", margin: (x: 54pt, top: 82pt, bottom: 85pt),
    header: none, footer: folio, footer-descent: 7.5pt, numbering: none)
  set document(title: title, author: names)
  set page(..setup, columns: 2)
  set columns(gutter: 24pt)
  set text(font: latin-serif, size: 9pt, lang: "en", hyphenate: true, top-edge: .8em, bottom-edge: -.2em)
  set par(justify: true, leading: 2pt, spacing: 2pt, first-line-indent: 10pt)
  set heading(numbering: "1.1", supplement: [Section])
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 8.25pt, below: 2.75pt, sticky: true)
  show heading.where(depth: 1): set text(size: 11pt, weight: "bold")
  show heading.where(depth: 2): set text(size: 11pt, weight: "bold")
  let caps(body) = { show regex("[a-z]+"): it => upper(it.text); body }
  show heading.where(depth: 1): it => context block(sticky: true, above: 8.25pt, below: 2.75pt, {
    set par(first-line-indent: 0pt, justify: false)
    if it.numbering != none { counter(heading).display(it.numbering); h(5pt) }
    caps(it.body)
  })
  let run(c) = {
    let carry = false
    for n in c.at("children", default: (c,)) {
      if n.func() == heading and n.depth in (3, 4) { parbreak(); n; carry = true }
      else if not carry or n.func() not in (parbreak, linebreak) { n; carry = false }
    }
  }
  show heading.where(depth: 3): h => context {
    let num = if h.numbering == none { [] } else { [#numbering(h.numbering, ..counter(heading).at(h.location())) ] }
    [#text(font: latin-sans, style: "italic")[#num#h.body.] ]
  }
  show heading.where(depth: 4): it => [#h(10pt)#emph[#it.body.] ]
  set enum(numbering: "(1)")
  set math.equation(numbering: "(1)")
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [: ])
  show figure.caption: set text(size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, justify: false)
  show table: set par(first-line-indent: 0pt)
  set table(stroke: none, inset: (x: 3pt, y: 3pt))
  show table: t => { show table.cell.where(y: 0): set table.cell(stroke: (top: .6pt, bottom: .4pt)); if t.children.last().func() == table.hline { t } else { let f = t.fields(); let cs = f.remove("children"); table(..f, ..cs, table.hline(stroke: .6pt)) } }
  show footnote.entry: set text(size: 7pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1pt)
  show link: it => { show regex("\\S{45,}"): x => x.text.clusters().chunks(10).map(c => c.join()).join(sym.zws); it }
  let units-of(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}).filter(x=>x!="").dedup().join("; ")
  let units = authors.map(units-of).dedup()
  let front = {
    align(center, block(below: 10pt, text(font: latin-sans, size: 17.2pt, weight: "bold", title)))
    let cards = units.map(unit => align(center, block({
      set text(size: 10pt)
      set par(first-line-indent: 0pt, justify: false, spacing: 2pt, leading: 2pt)
      let people = authors.filter(a => units-of(a) == unit)
      for a in people { text(size: 12pt, a.name); linebreak() }
      if unit != "" and unit != none { unit }
      let mails = people.map(a => a.at("email", default: "")).filter(x => x != "" and x != none)
      if mails.len() > 0 { linebreak(); mails.map(m => link("mailto:" + m, m)).join(", ") }
    })))
    if cards.len() > 0 {
      for row in cards.chunks(3) { grid(columns: row.map(_ => 1fr), column-gutter: 9pt, ..row); v(10pt) }
    }
  }
  context if measure(front, width: 504pt).height > 550pt {
    set page(..setup, columns: 1)
    front
  } else {
    place(top + left, scope: "parent", float: true, clearance: 7pt, block(width: 100%, front))
  }
  place(bottom + left, scope: "column", float: true, clearance: 5pt, block(width: 100%, {
    set text(size: 7pt)
    set par(leading: 1pt, spacing: 1pt, justify: false, first-line-indent: 0pt)
    line(length: 48pt, stroke: .4pt)
    let cc = "https://creativecommons.org/licenses/by-nc-nd/4.0/"
    [This work is licensed under the Creative Commons BY-NC-ND 4.0 International License. Visit #link(cc, cc) to view a copy of this license. For any use beyond those covered by this license, obtain permission by emailing #link("mailto:info@vldb.org", "info@vldb.org"). Copyright is held by the owner/author(s). Publication rights licensed to the VLDB Endowment.]
    linebreak()
    [Proceedings of the VLDB Endowment, Vol. 20, No. #issue ISSN 2150-8097.]
    linebreak()
    doi-text
  }))
  if slots.at("abstract", default: []) != [] {
    heading(numbering: none, [Abstract])
    { set par(first-line-indent: 0pt); slots.abstract }
  }
  if slots.at("abstract-en", default: []) != [] {
    { set par(first-line-indent: 0pt); slots.at("abstract-en") }
  }
  block(above: 8pt, below: 8pt, {
    set text(size: 8pt)
    set par(justify: false, leading: 2pt, spacing: 2pt, first-line-indent: 0pt)
    strong[PVLDB Reference Format:]
    linebreak()
    [#if names.len() > 0 { names.join(", ", last: ", and ") + ". " }#short. PVLDB, 20(#issue): #pp, 2027.]
    linebreak()
    doi-text
  })
  if artifact != "" {
    block(above: 8.5pt, below: 8pt, {
      set text(size: 8pt)
      set par(justify: false, leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
      strong[PVLDB Artifact Availability:]
      linebreak()
      [The source code, data, and/or other artifacts have been made available at #link(artifact, artifact).]
    })
  }
  run(slots.body)
  if not blind and slots.at("acknowledgements", default: []) != [] {
    heading(numbering: none, [Acknowledgments]); slots.acknowledgements
  }
  if slots.at("appendix", default: []) != [] {
    set heading(numbering: "A.1")
    counter(heading).update(0)
    run(slots.appendix)
  }
  if slots.at("bibliography", default: none) not in (none,[]) {
    heading(numbering: none, [References])
    render-bib(slots.bibliography, size: 7pt, leading: 1pt, entry-spacing: 0pt)
  }
}
