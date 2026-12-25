#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k, d: "") = {
    let x = meta.at(k, default: d)
    if x == none { d } else { x }
  }
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let named = not m("is_blind", d: false)
  let names = if named { m("authors", d: ()).map(a => a.at("name", default: "")).filter(has) } else { () }
  let degree = m("degree", d: "Doctor of Philosophy")
  if degree == "Other" { degree = m("other_degree") }
  let lead = if m("line_spacing", d: "1.5") == "2" { 12pt } else { 6pt }
  let mode = m("export_mode", d: "thesis")
  set document(title: m("title"), author: names)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "GB", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: 25mm, numbering: none)
  set par(leading: lead, spacing: lead, justify: false, first-line-indent: 0pt)
  let fresh() = pagebreak(weak: true)
  if mode == "abstract" {
    align(center, {
      if has(m("title")) { block(width: 100%, text(size: 16pt, weight: "bold", m("title"))) }
      if names.len() > 0 { names.join(", "); parbreak() }
      if has(degree) { degree; parbreak() }
      [University of Aberdeen]
    })
    v(lead)
    heading(numbering: none, outlined: false, [Abstract])
    if has(s("abstract")) { s("abstract") }
  } else {
    align(center, {
      set par(leading: 6pt, spacing: 8pt)
      v(1fr)
      if has(m("title")) { block(width: 100%, text(size: 18pt, weight: "bold", m("title"))) }
      v(1fr)
      if has(degree) { [A thesis presented for the degree of #degree at the University of Aberdeen] }
      v(1fr)
      if names.len() > 0 { text(size: 14pt, weight: "bold", names.join(", ")); parbreak() }
      if named and has(m("qualifications")) { m("qualifications") }
      v(1fr)
      if has(m("submission_year")) { [Year of submission: #m("submission_year")]; parbreak() }
      if has(m("award_year")) { [Year of award: #m("award_year")] }
      v(1fr)
    })
    fresh()
    let licence-set = ("CC BY 4.0", "CC BY-SA 4.0", "CC BY-NC 4.0", "CC BY-NC-SA 4.0", "CC BY-ND 4.0", "CC BY-NC-ND 4.0")
    let licence = m("licence", d: "unset")
    set page(numbering: "1", number-align: center + bottom, footer: context {
      align(center, {
        set text(size: 10pt)
        counter(page).display("1")
        if licence in licence-set {
          linebreak()
          let id = lower(licence.replace("CC ", "").replace(" 4.0", ""))
          link("https://creativecommons.org/licenses/" + id + "/4.0/")[Licence: #licence]
        }
      })
    })
    let front-title(x, listed: true) = {
      set heading(numbering: none, outlined: listed)
      show heading: it => block(width: 100%, sticky: true, above: 0pt, below: lead, text(size: 14pt, weight: "bold", it.body))
      heading(x)
    }
    let front(x, body) = if has(body) {
      fresh()
      front-title(x)
      body
    }
    if named and (m("declaration_confirm") == "confirm" or has(s("declaration")) or has(m("signature"))) {
      fresh()
      front-title([Declaration])
      if m("declaration_confirm") == "confirm" {
        [I declare that this thesis has been composed by me and has not been accepted in any previous application for a degree. The work was carried out by me, except as explicitly acknowledged. All quotations have been distinguished and the sources of information acknowledged.]
      }
      if has(s("declaration")) { parbreak(); s("declaration") }
      if has(m("signature")) { parbreak(); [Signed: #m("signature")] }
      if has(m("signature_date")) { parbreak(); [Date: #m("signature_date")] }
    }
    front([Abstract], s("abstract"))
    if named { front([Acknowledgements], s("acknowledgements")) }
    context if query(heading.where(outlined: true)).len() > 0 {
      fresh()
      front-title([Table of Contents], listed: false)
      outline(title: none, target: heading.where(outlined: true), indent: 1.5em)
    }
    context for (kind, title) in ((table, [List of Tables]), (image, [List of Figures])) {
      if query(figure.where(kind: kind, outlined: true)).any(f => f.caption != none) {
        fresh()
        front-title(title)
        outline(title: none, target: figure.where(kind: kind, outlined: true), indent: 0pt)
      }
    }
    front([List of Abbreviations], s("abbreviations"))
    if has(s("body")) or has(s("appendix")) or has(s("bibliography")) {
      fresh()
      counter(heading).update(0)
      set par(spacing: lead + 12pt*0.5)
    set heading(numbering: "1.1")
      show heading: set block(sticky: true, above: lead + 12pt, below: lead)
      show heading.where(level: 1): it => {
        fresh()
        block(width: 100%, sticky: true, above: 0pt, below: lead, text(size: 16pt, weight: "bold", it))
      }
      show heading.where(level: 2): set text(size: 14pt, weight: "bold")
      show heading.where(level: 2): set block(above: lead - 2pt + 12pt)
      show heading.where(level: 3): set text(size: 12pt, weight: "bold")
      show heading.where(level: 4): set text(size: 12pt, weight: "bold", style: "italic")
      set figure(gap: 6pt)
      show figure: set par(spacing: 6pt)
      show figure.caption: set text(size: 11pt)
      show figure.caption: set par(leading: 3pt, justify: false)
      show figure.where(kind: table): set figure.caption(position: top)
      show figure.where(kind: image): set figure.caption(position: bottom)
      show table.cell: set text(size: 11pt)
      show table.cell: set par(leading: 3pt, spacing: 3pt, justify: false)
      show footnote.entry: set text(size: 11pt)
      show footnote.entry: set par(leading: 0pt, spacing: 0pt)
      if has(s("body")) { s("body") }
      if has(s("bibliography")) {
        heading(numbering: none, [References])
        render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
      }
      if has(s("appendix")) {
        counter(heading).update(0)
        set heading(numbering: (..ns) => if ns.pos().len() == 1 { "Appendix " + numbering("A", ns.pos().first()) } else { numbering("A.1", ..ns.pos()) })
        show heading.where(level: 1): set heading(supplement: [Appendix])
        s("appendix")
      }
    }
  }
}
