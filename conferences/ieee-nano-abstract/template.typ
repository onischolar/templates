#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let authors = if meta.is_blind { () } else { meta.authors }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (top: 122.2pt, bottom: 54.15pt, left: 54.15pt, right: 37.15pt), numbering: none)
  set text(font: ("Times New Roman",) + latin-serif, size: 11pt, top-edge: .8em, bottom-edge: -.2em)
  set par(justify: true, first-line-indent: (amount: 22.7pt, all: true), leading: 1.7pt, spacing: 1.7pt)
  set heading(numbering: "1.1")
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(sticky: true, above: 8pt, below: 4pt)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 3).or(heading.where(level: 4)).or(heading.where(level: 5)).or(heading.where(level: 6)): set text(weight: "regular", style: "italic")
  set math.equation(numbering: "(1)")
  set figure(gap: 6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, justify: false)
  show footnote.entry: set text(size: 10pt)
  let units(a) = (a.affiliation_list.map(u => u.name) + (a.at("location", default: ""), a.at("country", default: ""))).filter(x => x not in ("", none)).join(", ")
  let all = authors.map(units).filter(x => x != "").dedup()
  let named-presenter(a) = a.at("corresponding", default: false)
  let presenter = authors.filter(named-presenter)
  block(width: 100%, {
    set par(justify: false, first-line-indent: 0pt, leading: 1.7pt, spacing: 1.7pt)
    align(center, text(size: 14pt, weight: "bold", meta.title))
    if authors.len() > 0 {
      v(6pt)
      align(center, authors.map(a => [#a.name#if units(a) != "" { super(str(all.position(x=>x==units(a)) + 1)) }#if named-presenter(a) { super("*") }]).join(", "))
      if all.len() > 0 {
        v(4pt)
        for (i, u) in all.enumerate() { align(center, text(size: 10pt, style: "italic", [#super(str(i + 1)) #u])) }
      }
    }
    v(4pt)
  })
  if "abstract" in slots { slots.abstract; parbreak() }
  if meta.keywords_list.len() > 0 { [Keywords: #meta.keywords_list.join(", ")]; parbreak() }
  slots.body
  if "appendix" in slots {
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Appendix])
    slots.appendix
  }
  let ai=slots.at("ai-use", default: none)
  if ("acknowledgements" in slots and not meta.is_blind) or ai != none {
    heading(numbering: none)[Acknowledgement]
    if not meta.is_blind and "acknowledgements" in slots { slots.acknowledgements }
    if ai != none { parbreak(); ai }
  }
  if slots.bibliography != none or slots.at("bib_manual", default: none) != none {
    heading(numbering: none)[References]
    if slots.bibliography != none { render-bib(slots.bibliography, size: 10pt, leading: 1.5pt, entry-spacing: 1.5pt) }
    else { slots.bib_manual }
  }
  if not meta.is_blind and "biography" in slots {
    heading(numbering: none)[Short Bio]
    slots.biography
  }
  let emails = presenter.map(a => a.at("email", default: "")).filter(x => x != "")
  if emails.len() > 0 {
    place(bottom + left, float: true, block(width: 100%, {
      set text(size: 10pt)
      set par(first-line-indent: 0pt)
      [#super("*") #emails.join("; ")]
    }))
  }
}
