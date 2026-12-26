#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let ink = rgb("#172E47")
  let muted = rgb("#426179")
  let units-of(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(u=>u!="").dedup()
  let units=authors.map(units-of).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a0", margin: 30mm, columns: 3)
  set columns(gutter: 18mm)
  set text(font: latin-sans, size: 28pt, lang: meta.lang_code, top-edge: .8em, bottom-edge: 0pt)
  set par(leading: 12pt, spacing: 17pt, justify: false, first-line-indent: 0pt)
  place(top, scope: "parent", float: true, clearance: 13mm, block(
    width: 100%, fill: ink, inset: (x: 15mm, y: 11mm), {
      set text(fill: white)
      set par(leading: 19pt, spacing: 19pt)
      block(text(size: 76pt, weight: "bold", meta.title))
      if authors.len() > 0 { block(text(size: 35pt, authors.map(a => a.name).join([ · ]))) }
      if units.len() > 0 { block(text(size: 29pt, units.join([ · ]))) }
    }))
  set heading(numbering: none)
  show heading: set text(font: latin-sans, weight: "bold", size: 32pt, fill: ink)
  show heading: set block(above: 23pt, below: 10pt)
  show heading.where(level: 1): set text(size: 43pt)
  show heading.where(level: 2): set text(size: 36pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size: 29pt, style: "italic", fill: muted)
  show figure.caption: set text(size: 23pt)
  show table: set text(size: 23pt)
  show footnote.entry: set text(size: 20pt)
  if "abstract" in slots { heading[Abstract]; slots.abstract }
  slots.body
  if "column-two" in slots { colbreak(); slots.at("column-two") }
  if "column-three" in slots { colbreak(); slots.at("column-three") }
  if not meta.is_blind and "acknowledgements" in slots { heading[Acknowledgements]; slots.acknowledgements }
  if slots.bibliography not in (none, []) {
    heading[References]
    render-bib(slots.bibliography, size: 23pt, leading: 10pt, entry-spacing: 11pt, hanging-indent: 30pt)
  }
  if "appendix" in slots { heading[Appendix]; slots.appendix }
}
