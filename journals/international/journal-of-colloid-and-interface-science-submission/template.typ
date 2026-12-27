#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let slot(k) = slots.at(k, default: none)
  let get(k, default: "") = meta.at(k, default: default)
  let filled(v) = v not in (none, [], [ ], "")
  let has(k) = filled(slot(k))
  let mode = get("document_mode", default: "review-copy")
  let named = not meta.is_blind and mode != "anonymous-main"
  let authors = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en", default: "") != "" {
    u.name_en
  } else {
    u.at("name", default: "")
  }
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  if contacts.len() == 0 {
    let eligible = authors.filter(a => filled(a.at("email", default: "")))
    if eligible.len() > 0 { contacts = (eligible.first(),) }
  }
  let part(k, title, titled: true) = {
    if has(k) {
      let content = slot(k)
      let nodes = content.fields().at("children", default: (content,))
      if titled and not nodes.any(h => h.func() == heading and (h.fields().at("level", default: auto) == 1 or (h.fields().at("level", default: auto) == auto and h.fields().at("depth", default: 1) == 1))) {
        if k in ("introduction","methods","results","discussion","conclusion") {heading(title)} else {heading(numbering: none, title)}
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
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt, hyphenate: false)
  set par(first-line-indent: 0pt, leading: 5.0pt, spacing: 8.0pt, justify: false)
  set heading(numbering: "1.1")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 15pt, below: 5pt, sticky: true)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 2): set text(size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(size: 12pt, style: "italic")
  show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 11pt, weight: "regular")
  show heading.where(level: 6): set text(size: 11pt, weight: "regular", style: "italic")
  set figure(numbering: "1", gap: 7pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set par(first-line-indent:0pt, leading: 5.0pt, spacing: 5.0pt)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 10pt, below: 10pt)
  set table(align: left + top, inset: (x: 4pt, y: 6pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 12pt, below: 12pt)
  let title-line() = {
    if filled(meta.title) {
      block(width: 100%, below: 12pt, sticky: authors.len() > 0,
        text(size: 14pt, weight: "bold", meta.title))
    }
  }
  let author-line() = {
    if authors.len() > 0 {
      set par(first-line-indent: 0pt, justify: false)
      block(width: 100%, below: 8pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { if i == authors.len()-1 { [ and ] } else { [, ] } }
          a.name
          let markers = units(a).map(u => numbering("a", all-units.position(x => x == u)+1))
          if markers.len() > 0 {super(markers.join(","))}
          if a in contacts {super("*")}
        }
      })
      for (i, u) in all-units.enumerate() {
        [#super(numbering("a", i+1)) #u]
        parbreak()
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let e = a.at("email", default: "")
        if filled(e) {[, #link("mailto:" + e, e)]}
        parbreak()
      }
    }
  }
  if mode == "supplement" {
    title-line()
    if named and authors.len() > 0 {authors.map(a => a.name).join(", "); parbreak()}
    heading(numbering: none)[Supporting Information]
    set figure(numbering: "S1")
    set math.equation(numbering: "(S1)")
    slot("supporting-information")
    
  } else if mode == "figures-file" {
    part("figures", "Figures")
  } else if mode == "tables-file" {
    part("tables", "Tables")
  } else if mode == "legends-file" {
    part("figure-legends", "Figure legends")
  } else if mode == "highlights" {
    part("highlights", "Highlights")
  } else if mode == "graphical-abstract" {
    part("graphical-abstract", "Graphical abstract")
  } else {
    title-line()
    author-line()
    if named {
      set par(first-line-indent: 0pt, justify: false)
      field("correspondence_address", "Correspondence address:")
      if has("correspondence") {slot("correspondence");parbreak()}
    }
    if mode != "title-page" {
      if ("abstract", "abstract-hypothesis", "abstract-experiments", "abstract-findings").any(has) {
        heading(numbering: none)[Abstract]
        if has("abstract") {slot("abstract"); parbreak()}
        for (key, label) in (
          ("abstract-hypothesis", "Hypothesis"),
          ("abstract-experiments", get("abstract_method", default: "Experiments")),
          ("abstract-findings", "Findings"),
        ) {
          if has(key) {
            block(width: 100%, sticky: true, below: 2pt, strong(label))
            slot(key)
            parbreak()
          }
        }
      }
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      part("introduction", "Introduction")
      part("methods", "Materials and Methods")
      if has("body") {slot("body");parbreak()}
      if has("results") or has("discussion") {
        let content = (slot("results"), slot("discussion")).filter(filled)
        let first = content.first()
        let nodes = first.fields().at("children", default: (first,))
        if not nodes.any(h => h.func() == heading and (h.fields().at("level", default: auto) == 1 or h.fields().at("depth", default: 1) == 1)) {
          heading[Results and Discussion]
        }
        for item in content {
          item
          parbreak()
        }
      }
      part("conclusion", "Conclusions")
      if named {part("acknowledgements", "Acknowledgments")}
      if named {part("funding", "Funding")}
      if named {part("author-contributions", "Author Contributions")}
      if named {part("competing-interests", "Conflict of Interest")}
      part("data-availability", "Data Availability Statement")
      part("ai-disclosure", "Disclosure of AI Use")
      if has("bibliography") {
        heading(numbering:none)[References]
        render-bib(slots.bibliography, size: 12pt, leading: 5.0pt, entry-spacing: 6.0pt)
      }
      part("tables", "Tables")
      part("figure-legends", "Figure Legends")
      part("figures", "Figures")
      if has("appendix") {
        set heading(numbering: "Appendix A.1", supplement: [Appendix])
        counter(heading).update(0)
        show heading.where(level:1): h => {
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-number(n) = [#numbering("A",counter(heading).get().first()).#n]
        set figure(numbering: appendix-number)
        set math.equation(numbering: n => [(#appendix-number(n))])
        let content = slot("appendix")
        let nodes = content.fields().at("children",default:(content,))
        if not nodes.any(h => h.func() == heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))) {
          heading[Appendix]
        }
        content
      }
      if mode == "review-copy" {part("highlights", "Highlights")}
      if mode == "review-copy" {part("graphical-abstract", "Graphical abstract")}
      if mode == "review-copy" {part("supporting-information", "Supporting Information")}
    }
  }
}
