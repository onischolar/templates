#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let authors = if meta.is_blind { () } else { meta.authors }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: (top:72pt, bottom:54pt, left:54pt, right:51pt), columns: 2, numbering: none)
  set columns(gutter: 12pt)
  set text(font: ("Times New Roman",) + latin-serif, size: 10pt, top-edge: .8em, bottom-edge: -.2em)
  set par(justify: true, first-line-indent: (amount: 10pt, all: true), leading: 1.5pt, spacing: 1.5pt)
  let nums(..a) = {
    let n = a.pos()
    if n.len() == 1 { numbering("I.", n.last()) }
    else if n.len() == 2 { numbering("A.", n.last()) }
    else if n.len() == 3 { numbering("1)", n.last()) }
    else if n.len() == 4 { numbering("a)", n.last()) }
    else { numbering("1.1", ..n.slice(2)) }
  }
  set heading(numbering: nums)
  let title(h) = context {
    if h.numbering == none { h.body }
    else { [#numbering(h.numbering, ..counter(heading).at(h.location())) #h.body] }
  }
  show heading.where(level: 1): h => block(width: 100%, above: 8pt, below: 4pt, sticky: true, {
    set par(first-line-indent: 0pt)
    align(center, text(size: 10pt, weight: "regular", smallcaps(title(h))))
  })
  show heading.where(level: 2): h => block(width: 100%, above: 6pt, below: 6pt, sticky: true, {
    set par(first-line-indent: 0pt)
    text(size: 10pt, weight: "regular", style: "italic", title(h))
  })
  show heading.where(level: 3): set text(size: 10pt, weight: "regular", style: "italic")
  show heading.where(level: 4): set text(size: 10pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 10pt, weight: "regular", style: "italic")
  show heading.where(level: 6): set text(size: 10pt, weight: "regular", style: "italic")
  show heading: set par(first-line-indent: 0pt)
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 6pt, below: 6pt)
  set figure(gap: 5pt)
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure(supplement: [Table], numbering: "I")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 8pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1pt, spacing: 1pt, justify: true)
  set figure.caption(separator: [. ])
  show figure.caption: c => context {
    let label = if c.numbering != none { [#c.supplement #c.counter.display(c.numbering).] } else { [] }
    block(width: 100%, sticky: c.kind == table, align(if c.kind == table { center } else { left }, [#if c.kind == table { upper(label) } else { label } #c.body]))
  }
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1pt, spacing: 1pt)
  let affiliations(a) = a.affiliation_list.map(u => u.name)
  place(top, scope: "parent", float: true, block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false, leading: 2pt, spacing: 2pt)
    v(18pt)
    align(center, text(size: 16pt, meta.title))
    if authors.len() > 0 {
      v(9pt)
      align(center, text(size: 11pt, authors.map(a => a.name).join(", ")))
    }
    v(9pt)
  }))
  let funding = if meta.is_blind { "" } else { meta.at("funding", default: "") }
  let notes = authors.map(a => {
    let unit = (affiliations(a) + (a.at("location", default: ""), a.at("country", default: ""))).filter(x => x not in ("", none)).join(", ")
    let email = a.at("email", default: "")
    let phone = a.at("phone", default: "")
    if unit != "" or email != "" or phone != "" {
      [#a.name#if unit != "" { [ is with #unit] }#if email != "" { [, email: #email] }#if phone != "" { [, phone: #phone] }.]
    }
  }).filter(x => x != none)
  if funding != "" or notes.len() > 0 {
    place(bottom + left, float: true, block(width: 100%, {
      set text(size: 8pt)
      set par(first-line-indent: 0pt, leading: 1pt, spacing: 1pt)
      if funding != "" { funding; parbreak() }
      notes.join(parbreak())
    }))
  }
  if "abstract" in slots {
    set text(size: 9pt, weight: "bold")
    set par(leading: 1pt, spacing: 1pt)
    [#emph[Abstract]—#slots.abstract]
  }
  if meta.keywords_list.len() > 0 {
    parbreak()
    text(size: 9pt, weight: "bold", [#emph[Keywords] — #meta.keywords_list.join(", ")])
  }
  slots.body
  if "appendix" in slots {
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Appendix])
    show heading.where(level: 1): h => block(width: 100%, sticky: true, above: 8pt, below: 4pt, align(center, text(size: 10pt, [Appendix #title(h)])))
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
    if slots.bibliography != none { render-bib(slots.bibliography, size: 8pt, leading: 1pt, entry-spacing: 1pt, hanging-indent: 12pt) }
    else { slots.bib_manual }
  }
}
