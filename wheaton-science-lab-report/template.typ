#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let value(k) = meta.at(k, default: "")
  let experiment = value("experiment_name")
  let field(caption, field) = {
    let v = value(field)
    if v != "" { block(above: 5pt)[#strong(caption): #v] }
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set text(font: latin-serif, size: 11pt, lang: meta.lang_code, top-edge: .8em, bottom-edge: 0pt)
  set par(leading: 5pt, spacing: 8pt, first-line-indent: 0pt, justify: false)
  set page(paper: "us-letter", margin: 1in, numbering: none)
  align(center, {
    v(39mm)
    block(sticky: true, below: 11pt, text(size: 21pt, weight: "bold", meta.title))
    if experiment != "" { block(below: 16pt, text(size: 13pt, experiment)) }
    if authors.len() > 0 { block(below: 11pt, authors.map(a => a.name).join([, ])) }
    if not meta.is_blind {
      field([Course], "course_number")
      field([Instructor], "instructor")
      field([Experiment performed], "performed_on")
      field([Submitted], "submitted_on")
    }
  })
  pagebreak(weak: true)
  set page(numbering: "1", number-align: bottom + right)
  set heading(numbering: none)
  show heading: set text(font: latin-sans, weight: "bold", size: 11pt)
  show heading: set block(above: 13pt, below: 6pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 2): set text(size: 12pt)
  show heading.where(level: 4): set text(style: "italic")
  show figure.caption: set text(size: 10pt)
  show table: set text(size: 10pt)
  if "abstract" in slots { heading[Abstract]; slots.abstract }
  slots.body
  if not meta.is_blind and "acknowledgements" in slots { heading[Acknowledgements]; slots.acknowledgements }
  if slots.bibliography not in (none, []) {
    heading[References]
    render-bib(slots.bibliography, size: 11pt, leading: 5pt, entry-spacing: 7pt, hanging-indent: 18pt)
  }
  if "appendix" in slots { heading[Appendix]; slots.appendix }
}
