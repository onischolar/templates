#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let filled(v) = v not in ("", none, [], [ ])
  let mode = get("document_mode", default: "review-copy")
  let named = not meta.is_blind and mode in ("review-copy", "title-page")
  let is-main = mode in ("manuscript", "anonymous-main")
  let authors = if named {meta.authors} else {()}
  let affname(u) = if u.at("name_en", default: "") != "" {u.name_en} else {u.at("name", default: "")}
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let part(k, title) = {
    if has(k) {
      let content = slot(k)
      let children = content.fields().at("children", default: (content,))
      if not children.any(x => x.func() == heading and x.fields().at("depth", default: 0) == 1) {
        heading(numbering: none, title)
      }
      content
      parbreak()
    }
  }
  let field(k, label) = {
    let value = get(k)
    if filled(value) {
      [#strong(label) #value]
      parbreak()
    }
  }
  set document(title: if filled(meta.title) {meta.title} else {"Untitled manuscript"}, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 1em, leading: 8.7pt, spacing: 11.7pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 17.7pt, below: 8.7pt, sticky: true)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 2): set text(size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(size: 12pt, style: "italic")
  show heading.where(level: 4): set text(size: 12pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 12pt, weight: "regular")
  show heading.where(level: 6): set text(size: 12pt, weight: "regular", style: "italic")
  set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", default: true)
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  set figure(numbering: "1", gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 11.7pt, below: 11.7pt)
  set table(align: left+top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 10pt, below: 10pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set footnote.entry(clearance: 12pt, gap: 5pt)
  // Preserve source labels in the explicitly selected text-only export.
  show figure.where(kind:image): set figure(alt:"Figure reference; the figure is submitted in a separate file.") if is-main
  show figure.where(kind:image): it => context {
    if not is-main {it} else {
      let p=oni-parts(it)
      if p == none {
        if it.caption != none {it.caption}
      } else {
        block(width:100%,above:6pt,below:6pt,sticky:p.body.func()==grid,align(left,[
          #p.number — Figure supplied separately.
        ]))
        if p.body.func()==grid {
          show image: none
          show figure.where(kind:"oni-subfigure"): set figure(alt:"Panel is supplied separately.")
          p.body
        }
      }
    }
  }
  show figure.where(kind:table): set figure(alt:"Table reference; the table is supplied separately.") if is-main
  show figure.where(kind:table): it => context {
    if not is-main {it} else {
      let p=oni-parts(it)
      if p != none {block(width:100%,above:6pt,below:6pt,[#p.number — Table supplied separately.])}
      else if it.caption != none {it.caption}
    }
  }
  if mode == "supplement" {
    if filled(meta.title) {block(below: 12pt, text(size: 14pt, weight: "bold", meta.title))}
    part("supporting-information", "Supporting information")
    part("appendix", "Appendix")
  } else if mode == "figures-file" {
    part("figures", "Figures")
  } else if mode == "tables-file" {
    if has("tables") {
      show figure.where(kind:table): it => {pagebreak(weak:true); it}
      slot("tables")
    }
  } else if mode == "legends-file" {
    part("figure-legends", "Figure legends")
  } else {
    if filled(meta.title) {
      block(width: 100%, below: 12pt, sticky: authors.len() > 0, text(size: 14pt, weight: "bold", meta.title))
    }
    if authors.len() > 0 {
      set par(first-line-indent: 0pt, justify: false)
      block(width: 100%, below: 8pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { if i == authors.len()-1 { [ and ] } else { [, ] } }
          a.name
          let markers = units(a).map(u => str(all-units.position(x => x == u)+1))
          if markers.len() > 0 {super(markers.join(","))}
        }
      })
      for (i, u) in all-units.enumerate() {
        [#super(str(i+1)) #u]
        parbreak()
      }
    }
    if named {
      set par(first-line-indent: 0pt, justify: false)
      let contacts = authors.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 {
        contacts = authors.filter(a => filled(a.at("email", default: "")))
      }
      let address = get("correspondence_address")
      let telephone = get("correspondence_phone")
      let fax = get("correspondence_fax")
      if contacts.len() > 0 or filled(address) or filled(telephone) or filled(fax) or has("correspondence") {
        [Correspondence#footnote({
          if contacts.len() > 0 {
            let a = contacts.first()
            a.name
            let e = a.at("email", default: "")
            if filled(e) {[, #link("mailto:" + e, e)]}
            parbreak()
          }
          field("correspondence_address", "Address:")
          field("correspondence_phone", "Telephone:")
          field("correspondence_fax", "Fax:")
          if has("correspondence") {slot("correspondence")}
        })]
        parbreak()
      }
    }
    if named {part("acknowledgements", "Acknowledgments")}
    if named {part("funding", "Funding")}
    if named {part("competing-interests", "Conflict of interest")}
    if named {part("author-contributions", "Author contributions")}
    if mode == "title-page" {
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")]; parbreak()}
    } else {
      if has("abstract") {
        heading(numbering: none)[Abstract]
        if has("abstract") {slot("abstract"); parbreak()}
      }
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      part("one-sentence-summary", "One-sentence summary")
      part("introduction", "Introduction")
      part("methods", "Materials and Methods")
      part("results", "Results")
      if has("body") {slot("body");parbreak()}
      part("discussion", "Discussion")
      part("data-availability", "Data availability")
      if has("bibliography") {
        heading(numbering: none)[References]
        render-bib(slots.bibliography, size: 12pt, leading: 8.7pt, entry-spacing: 9.7pt)
      }
      if has("tables") {
        if not is-main {
          pagebreak(weak:true)
          show figure.where(kind:table): it => {pagebreak(weak:true); it}
          slot("tables")
        } else {slot("tables")}
      }
      if not is-main {part("figure-legends", "Figure legends")}
      part("figures", "Figures")
      part("appendix", "Appendix")
      if not is-main {part("supporting-information", "Supporting information")}
    }
  }
}
