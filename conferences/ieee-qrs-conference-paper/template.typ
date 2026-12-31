#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let authors = if meta.is_blind { () } else { meta.authors }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: (x: 54pt, y: 72pt), columns: 2, numbering: none)
  set columns(gutter: 18pt)
  set text(font: ("Times New Roman",) + latin-serif, size: 10pt, top-edge: .8em, bottom-edge: -.2em)
  set par(first-line-indent: 0pt, justify: true, leading: 1.5pt, spacing: 1.5pt)
  set heading(numbering: "1.1.")
  let title(h) = context {
    if h.numbering == none { h.body }
    else { [#numbering(h.numbering, ..counter(heading).at(h.location())) #h.body] }
  }
  show heading.where(level: 1): h => block(width: 100%, sticky: true, above: 11.5pt, below: 5pt, {
    set par(first-line-indent: 0pt, justify: false)
    text(size: 10pt, weight: "bold", upper(title(h)))
  })
  show heading.where(level: 2): h => block(width: 100%, sticky: true, above: 6pt, below: 5pt, {
    set par(first-line-indent: 0pt, justify: false)
    text(size: 10pt, weight: "bold", title(h))
  })
  show heading.where(level: 3).or(heading.where(level: 4)).or(heading.where(level: 5)).or(heading.where(level: 6)): set text(size: 10pt, weight: "regular", style: "italic")
  show heading: set par(first-line-indent: 0pt)
  set math.equation(numbering: "(1)", number-align: end)
  set figure(gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure(supplement: [Table], numbering: "1")
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 1.5pt)
  show figure.caption: set align(center)
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
  let key(a) = (a.affiliation_list.map(u => u.name) + (a.at("location", default: ""), a.at("country", default: ""))).filter(x => x not in ("",none)).join(", ")
  let units = authors.map(key).filter(x => x != "").dedup()
  let mail = authors.map(a => a.at("email", default: "")).filter(x => x != "")
  let mark(a) = a.at("corresponding", default: false)
  place(top, scope: "parent", float: true, block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false, leading: 1.5pt, spacing: 1.5pt)
    align(center, text(size: 14pt, weight: "bold", meta.title))
    if authors.len() > 0 {
      v(11.5pt)
      align(center, authors.map(a => [#a.name#if key(a) != "" or mark(a) { super(if key(a) == "" { "*" } else { str(units.position(u => u == key(a)) + 1) + if mark(a) { ",*" } else { "" } }) }]).join([, ], last: [ and ]))
      for (i,u) in units.enumerate() { align(center, [#super(str(i + 1)) #u]) }
      if mail.len() > 0 { align(center, mail.join(", ")) }
      if authors.any(mark) { align(center, [\*corresponding author]) }
    }
    v(18pt)
  }))
  if "abstract" in slots {
    block({
      set text(size: 10pt, weight: "bold")
      [#emph[Abstract]—#slots.abstract]
    })
  }
  if meta.keywords_list.len() > 0 {
    block(above: 8pt, below: 4pt, text(size: 10pt, style: "italic", [Keywords—#meta.keywords_list.join("; ")]))
  }
  slots.body
  if "appendix" in slots {
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Appendix])
    show heading.where(level: 1): h => block(width: 100%, sticky: true, above: 11.5pt, below: 5pt, text(size: 10pt, weight: "bold", [Appendix #title(h)]))
    slots.appendix
  }
  let ai = slots.at("ai-use", default: none)
  if ("acknowledgements" in slots and not meta.is_blind) or ai != none {
    heading(numbering: none)[Acknowledgment]
    if not meta.is_blind and "acknowledgements" in slots { slots.acknowledgements }
    if ai != none { parbreak(); ai }
  }
  if slots.bibliography != none or slots.at("bib_manual", default: none) != none {
    heading(numbering: none)[References]
    if slots.bibliography != none { render-bib(slots.bibliography, size: 9pt, leading: 1.3pt, entry-spacing: 1.3pt, hanging-indent: 18pt) }
    else { slots.bib_manual }
  }
}
