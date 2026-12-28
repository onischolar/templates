#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let value(key, d: "") = meta.at(key, default: d)
  let blind = meta.is_blind
  let authors = if blind { () } else { meta.authors.map(a => a.name) }
  let kind = value("degree_kind", d: "Honours")
  let name = value("degree_name")
  let degree = value("submission_degree")
  let date = value("submission_date")
  let use(key) = slots.at(key, default: none)
  let start(title) = {
    pagebreak(weak: true)
    heading(numbering: none)[#title]
  }
  set document(title: meta.title, author: authors)
  set page(paper: "a4", margin: (left: 40mm, right: 35mm, top: 30mm, bottom: 30mm),
    numbering: "1", number-align: center + bottom,
    footer: context if counter(page).get().first() > 1 { align(center, counter(page).display("1")) })
  set text(font: latin-serif + zh-serif, lang: "en", region: "AU", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: "1.1", supplement: [Chapter])
  show heading: set block(above: 18pt, below: 12pt)
  show outline.entry: set par(leading: 12pt, spacing: 12pt)
  show quote.where(block: true): set par(leading: 0pt, spacing: 0pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 2pt, spacing: 2pt)
  block[#text(size: 18pt, weight: "bold", meta.title)]
  v(24pt)
  [#if name != "" { name } else { kind } \
  The Australian National University]
  if authors.len() > 0 or date != "" {
    parbreak()
    if authors.len() > 0 { authors.join(", ") }
    if authors.len() > 0 and date != "" { linebreak() }
    if date != "" { date }
  }
  parbreak()
  [This thesis is submitted in partial fulfilment of the requirements for the degree of #if degree != "" { degree } else if name != "" { name } else { kind } in the College of Arts and Social Sciences.]
  if not blind {
    pagebreak(weak: true)
    [I hereby declare that, except where it is otherwise acknowledged in the text, this thesis represents my own original work.]
    parbreak()
    [All versions of the submitted thesis (regardless of submission type) are identical.]
    if use("reuse-statement") != none { parbreak(); use("reuse-statement") }
  }
  let ethics = value("ethics_status", d: "unspecified")
  let signed = if blind { "" } else { value("ethics_signed_pdf") }
  if ethics == "requires-approval" and signed != "" {
    pagebreak(weak: true)
    set page(foreground: context place(bottom + center, dy: -15mm, counter(page).display("1")))
    oni-embed-pdf-pages(signed, pages: range(1, calc.max(1, int(value("ethics_signed_pdf_pages", d: 1))) + 1))
  } else if ethics == "not-required" or (not blind and (use("human-research-ethics") != none or value("ethics_protocol") != "")) {
    start("Human Research Ethics")
    if ethics == "not-required" [This thesis did not require human research ethics approval.]
    else {
      if value("ethics_protocol") != "" { [Protocol number: #value("ethics_protocol")] }
      if use("human-research-ethics") != none { parbreak(); use("human-research-ethics") }
    }
  }
  context if query(heading.where(outlined:true)).len()>0 {pagebreak(weak:true);outline(title:[Table of Contents])}
  context {
    let figures = query(figure.where(kind: image)).any(f => f.outlined)
    let tables = query(figure.where(kind: table)).any(f => f.outlined)
    if figures { outline(title: [List of Figures], target: figure.where(kind: image)) }
    if tables { outline(title: [List of Tables], target: figure.where(kind: table)) }
    if use("list-of-plates") != none { heading(outlined: false, numbering: none)[List of Plates]; use("list-of-plates") }
  }
  if not blind and use("acknowledgements") != none { start("Acknowledgements"); use("acknowledgements") }
  let abstract = slots.at("abstract", default: slots.at("abstract-en", default: none))
  if abstract != none { start("Abstract"); abstract }
  pagebreak(weak: true)
  {
    set par(spacing:18pt)
    slots.body
  }
  if slots.at("bibliography",default:none) not in (none,[],[ ]) {
    start("References")
    render-bib(slots.bibliography, leading: 12pt, entry-spacing: 12pt)
  }
  if use("appendix") != none { start("Appendices"); set par(spacing:18pt); use("appendix") }
}
