#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("ethics-considerations", "ethics-considerations-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let any(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default: "complete")
  let blind = meta.is_blind
  let authors = if blind { () } else { meta.authors }
  let names = authors.map(a => a.name)
  let affiliations(a) = a.at("affiliation_list", default: ()).map(u => {
    if u.at("name_en", default: "") != "" { u.name_en } else { u.at("name", default: "") }
  }).filter(u => u != "").dedup()
  let units = authors.map(affiliations).map(a => a.join("; ")).dedup()
  let footer = context align(center, text(size: 9pt, counter(page).display("1")))
  set document(title: meta.title, author: names)
  // IMC 2027 explicitly specifies 3.33 × 9.25 inch columns and a 0.33 inch gutter.
  set page(paper: "us-letter", margin: (x: (8.5in - 2 * 3.33in - .33in) / 2, top: .75in, bottom: 1in),
    columns: 2, header: none, footer: footer, footer-descent: 22pt, numbering: none)
  set columns(gutter: .33in)
  set text(font: ("Linux Libertine O",) + latin-serif, size: 10pt, lang: "en", hyphenate: true, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 10pt, justify: true, leading: 2pt, spacing: 2pt)
  set heading(numbering: "1.1")
  show heading: set text(font: ("Linux Biolinum O",) + latin-sans, size: 11pt, weight: "bold")
  show heading: set block(above: 8pt, below: 3pt, sticky: true)
  show heading.where(level: 3): set text(size: 10pt, style: "italic", weight: "regular")
  show heading.where(level: 4): set text(size: 10pt, style: "italic", weight: "regular")
  show heading.where(level: 5): set text(size: 10pt, weight: "regular")
  show heading.where(level: 6): set text(size: 10pt, weight: "regular")
  let run-heading(it) = context {
    let num = if it.numbering == none { [] } else { [#numbering(it.numbering, ..counter(heading).at(it.location())) ] }
    [#num#it.body. ]
  }
  show heading.where(level: 3): run-heading
  show heading.where(level: 4): run-heading
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: [: ])
  show figure.caption: set text(size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 2pt, spacing: 2pt)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure.where(kind: table): set figure.caption(position: top)
  set table(align: left + top, inset: (x: 3pt, y: 3pt))
  show table: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt)
  let part(k, label, num: none) = {
    if any(k) {
      let content = slot(k)
      if not content.fields().at("children", default: (content,)).any(h => h.func() == heading and h.fields().at("depth", default: 0) == 1) {
        heading(level: 1, numbering: num, label)
      }
      content
      parbreak()
    }
  }
  let front = {
    set par(first-line-indent: 0pt, justify: false, leading: 2pt, spacing: 2pt)
    if meta.title != "" { align(center, text(meta.title, size: 17.2pt, font: ("Linux Biolinum O",) + latin-sans, weight: "bold")) }
    if get("subtitle") != "" { v(5pt); align(center, text(get("subtitle"), size: 12pt, font: ("Linux Biolinum O",) + latin-sans)) }
    if blind and meta.title != "" {
      v(10pt)
      align(center, text(size: 12pt, if get("paper_id") != "" {
        context {
          let total = counter(page).final().first()
          [Paper \##get("paper_id"), #total #if total == 1 {"page"} else {"pages"}]
        }
      } else { [Anonymous Author(s)] }))
    }
    if not blind and authors.len() > 0 {
      v(10pt)
      let cards = units.map(u => align(center, {
        set text(size: 10pt)
        let people = authors.filter(a => affiliations(a).join("; ") == u)
        for a in people {
          text(a.name, size: 12pt)
          linebreak()
        }
        if u != "" { u; linebreak() }
        for a in people {
          let email = a.at("email", default: "")
          if email != "" and email != none { link("mailto:" + email, email); linebreak() }
        }
      }))
      for row in cards.chunks(3) { grid(columns: row.map(_ => 1fr), column-gutter: 11pt, ..row); v(6pt) }
    }
  }
  if meta.title != "" or authors.len() > 0 or get("subtitle") != "" {
    place(top + left, scope: "parent", float: true, clearance: 6pt, block(width: 100%, front))
  }
  part("abstract", [Abstract])
  if get("ccs_concepts") != "" { heading(numbering: none)[CCS Concepts]; get("ccs_concepts"); parbreak() }
  if meta.keywords_list.len() > 0 { heading(numbering: none)[Keywords]; meta.keywords_list.join(", "); parbreak() }
  if not blind and get("reference_format") != "" { heading(numbering: none)[ACM Reference Format]; get("reference_format"); parbreak() }
  if not blind and mode == "camera-ready" and get("publication_footer") != "" {
    place(bottom + left, scope: "column", float: true, clearance: 4pt, block(width: 100%, {
      set text(size: 9pt)
      set par(first-line-indent: 0pt, justify: false, leading: 2pt)
      line(length: 36pt, stroke: .4pt)
      get("publication_footer")
    }))
  }
  oni-run-in-headings(slots.body, levels: (3, 4))
  if not blind { part("acknowledgements", [Acknowledgments]) }
  // The official sample places the three appendix sections before terminal References.
  set heading(numbering: "A.1", supplement: [Appendix])
  counter(heading).update(0)
  part("ethics-considerations", [Ethics], num: "A.1")
  part(if blind { "open-science-blind" } else { "open-science" }, [Open Science], num: "A.1")
  part("generative-ai", [Generative AI], num: "A.1")
  if any("appendix") { oni-run-in-headings(slots.appendix, levels: (3, 4)) }
  if slot("bibliography") not in (none, [], [ ]) {
    heading(numbering: none)[References]
    render-bib(slots.bibliography, size: 9pt, leading: 3pt, entry-spacing: 3pt, hanging-indent: 14pt)
  }
}
