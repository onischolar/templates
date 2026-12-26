#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let authors = if meta.is_blind { () } else { meta.authors }
  let aff(a) = a.affiliation_list.map(u => if u.at("name_en", default: "") != "" {u.name_en} else {u.name}).filter(s => s != "").dedup()
  let units = authors.map(aff).flatten().dedup()
  let mails = authors.filter(a => a.at("email", default: "") != "")
  let orcids = authors.filter(a => a.at("orcid", default: "") != "")
  let urls = authors.filter(a => a.at("url", default: "") != "")
  let event-name = meta.at("event_name", default: "")
  let year = meta.at("copyright_year", default: "")
  let subtitle = meta.at("subtitle", default: "")
  let title-note = if meta.is_blind { "" } else { meta.at("title_note", default: "") }
  let equal = if meta.is_blind { "" } else { meta.at("equal_contribution", default: "") }
  let equal-names = equal.split(regex(",\\s*"))
  let decl = meta.at("generative_ai_declaration", default: "")
  let ctype = meta.at("copyright_type", default: "author")
  let serif = ("Libertinus Serif",) + latin-serif
  let sans = ("Libertinus Sans",) + latin-sans
  let mono = ("Libertinus Mono",) + mono-stack
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (top: 66.5pt, bottom: 75pt, left: 72pt, right: 72pt))
  set text(font: serif, size: 11pt, lang: "en", region: "US", top-edge: .8em, bottom-edge: .2em)
  set par(first-line-indent: (amount: 11pt, all: false), leading: 2.55pt, spacing: 2.55pt, justify: true)
  show raw: set text(font: mono, size: 9.3pt)
  set heading(numbering: "1.1.")
  show heading: set text(font: sans, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 15pt, below: 8pt, sticky: true)
  show heading.where(level: 1): set text(size: 14.4pt)
  show heading.where(level: 1): set block(above: 20pt, below: 12pt, sticky: true)
  show heading.where(level: 3): set text(size: 11pt)
  show heading.where(level: 4): set text(size: 11pt)
  show heading.where(level: 5): set text(size: 11pt)
  show heading.where(level: 6): set text(size: 11pt)
  set table(align: (x, y) => if x == 0 { left + top } else { center + top }, inset: (x: 4pt, y: 4pt))
  show table.cell: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2.5pt, spacing: 2.5pt)
  show figure: set block(above: 12pt, below: 12pt)
  set figure(gap: 6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2.5pt, spacing: 2.5pt, justify: false)
  show figure.caption: c => context {
    let label = if c.numbering == none { [] } else { text(font: sans, weight: "bold")[#c.supplement #c.counter.display(c.numbering)] }
    block(width: 100%, sticky: c.kind == table, align(left, if c.kind == table { [#label#linebreak()#c.body] } else { [#label: #c.body] }))
  }
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  block(width: 100%, sticky: true, {
    set text(font: sans, size: 17.2pt, weight: "bold")
    set par(first-line-indent: 0pt, leading: 2.3pt, spacing: 2.3pt, justify: false)
    [#meta.title#if title-note != "" { super("⋆") }]
  })
  if subtitle != "" {
    block(width: 100%, sticky: true, text(font: serif, size: 12pt, subtitle))
  }
  if authors.len() > 0 {
    v(10pt)
    let author(a) = {
      let marks = aff(a).map(u => str(units.position(v => v == u) + 1)).join(",")
      let extras = if a.at("corresponding", default: false) { "*" } else { "" }
      let mark = (marks, extras, if a.name in equal-names { "†" } else { "" }).filter(x => x != "").join(",")
      [#a.name#if mark != "" { super(mark) }]
    }
    block(width: 100%, text(size: 12pt, authors.map(author).join([, ], last: [ and ])))
    if units.len() > 0 {
      v(9pt)
      block(width: 100%, {
        set text(size: 9pt, style: "italic")
        set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
        units.enumerate().map(((i, u)) => [#super(str(i + 1)) #u]).join(linebreak())
      })
    }
  }
  if "abstract" in slots or meta.keywords_list.len() > 0 {
    v(17pt)
    block(inset: (left: 45pt), width: 100%, {
      set text(size: 9pt)
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
      if "abstract" in slots {
        block(sticky: true, text(font: sans, size: 11pt, weight: "bold", [Abstract]))
        slots.abstract
      }
      if meta.keywords_list.len() > 0 {
        v(9pt)
        block(sticky: true, text(font: sans, size: 11pt, weight: "bold", [Keywords]))
        meta.keywords_list.join(", ")
      }
    })
    v(14pt)
  } else {
    v(12pt, weak: true)
  }
  if event-name != "" or year != "" or title-note != "" or equal != "" or mails.len() > 0 or orcids.len() > 0 or urls.len() > 0 or authors.any(a => a.at("corresponding", default: false)) {
    place(bottom, float: true, block(width: 100%, {
      set text(size: 9pt)
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
      line(length: 1.6in, stroke: .4pt)
      v(3pt)
      if event-name != "" { emph(event-name); linebreak() }
      if title-note != "" { [#super("⋆") #title-note]; linebreak() }
      if authors.any(a => a.at("corresponding", default: false)) { [#super("*") Corresponding author.]; linebreak() }
      if equal != "" { [#super("†") #equal contributed equally.]; linebreak() }
      if mails.len() > 0 { [Email: #mails.map(a => [#a.email (#a.name)]).join([; ])]; linebreak() }
      if urls.len() > 0 { [URL: #urls.map(a => [#a.url (#a.name)]).join([; ])]; linebreak() }
      if orcids.len() > 0 { [ORCID: #orcids.map(a => [#a.orcid (#a.name)]).join([; ])]; linebreak() }
      if year != "" or ctype == "us-government" {
        text(size: 6.5pt, {
          if ctype == "crown" { [Crown Copyright © #year.] } else if ctype == "us-government" { [No copyright.] } else { [Copyright © #year for this paper by its authors.] }
          [ Use permitted under Creative Commons License Attribution 4.0 International (CC BY 4.0).]
        })
      }
    }))
  }
  slots.body
  if "acknowledgements" in slots and not meta.is_blind {
    heading(numbering: none)[Acknowledgments]
    slots.acknowledgements
  }
  if decl != "" {
    heading(numbering: none)[Declaration on Generative AI]
    decl
  }
  if slots.bibliography != none {
    heading(numbering: none)[References]
    render-bib(slots.bibliography, size: 11pt, leading: 2.55pt, entry-spacing: 2.55pt)
  }
  if "appendix" in slots {
    counter(heading).update(0)
    set heading(numbering: "A.1.", supplement: [Appendix])
    slots.appendix
  }
}
