#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let value(k) = meta.at(k, default: "")
  let leading = if value("line_spacing") == "2.0" { 14.4pt } else { 8.4pt }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + right)
  set text(font: latin-sans, size: 12pt, lang: meta.lang_code, top-edge: .8em, bottom-edge: 0pt)
  set par(leading: leading, spacing: leading + 3pt, first-line-indent: 0pt, justify: false)
  block(sticky: true, below: 14pt, text(size: 18pt, weight: "bold", meta.title))
  if authors.len() > 0 { block(sticky: true, below: 8pt, authors.map(a => a.name).join([, ])) }
  if not meta.is_blind {
    let details = ("course", "instructor", "submission_date").map(value).filter(x => x != "")
    if details.len() > 0 { block(sticky: true, below: 12pt, text(size: 11pt, details.join([ · ]))) }
  }
  set heading(numbering: none)
  show heading: set text(font: latin-sans, weight: "bold")
  show heading: set block(above: 15pt, below: 6pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 2): set text(size: 13pt)
  show heading.where(level: 3): set text(size: 12pt)
  show heading.where(level: 4): set text(size: 12pt, style: "italic")
  show figure.caption: set text(size: 10pt)
  show table: set text(size: 10pt)
  if "abstract" in slots { heading[Abstract]; slots.abstract }
  slots.body
  if not meta.is_blind and "acknowledgements" in slots { heading[Acknowledgements]; slots.acknowledgements }
  if slots.bibliography not in (none, []) {
    heading[References]
    render-bib(slots.bibliography, size: 12pt, leading: leading, entry-spacing: leading, hanging-indent: 18pt)
  }
  if "appendix" in slots { heading[Appendix]; slots.appendix }
}
