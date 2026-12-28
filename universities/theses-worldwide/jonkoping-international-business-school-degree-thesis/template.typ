#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name).filter(has) }
  let typ = m("degree_kind", d: "Master Thesis")
  let title = meta.title
  let major = m("major")
  let words = if has(major) { [#typ in #major] } else { [#typ] }
  let has-work = ("abstract", "body", "bibliography", "bib_manual", "appendix", "acknowledgements").any(k => has(s(k)))
  let title-font = ("Garamond",) + latin-serif
  let label-font = ("Arial Black",) + latin-sans
  set document(title: title, author: names, keywords: meta.keywords_list)
  set page(paper: "a4", margin: 25mm, numbering: none, header: none, footer: none)
  set text(font: latin-serif, lang: "en", size: 12pt, top-edge: .85em, bottom-edge: -.15em)
  set par(justify: true, first-line-indent: 0pt, leading: 8.7pt, spacing: 12pt)
  let next() = pagebreak(weak: true)
  page(numbering: none, header: none, footer: none, {
    set par(justify: false, first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
    align(left, image("jibs-logo.png", width: 47.5mm, alt: "Jönköping University, Jönköping International Business School"))
    v(39mm)
    block(width: 100%, inset: (left: 8mm, right: 8mm), {
      set text(font: title-font, size: 40pt, weight: "bold")
      set par(leading: 4pt, spacing: 4pt, justify: false)
      title
    })
    if has(m("subtitle")) {
      block(width: 100%, inset: (left: 8mm), text(font: title-font, size: 20pt, m("subtitle")))
    }
    v(1fr)
    align(right, block(width: 78mm, {
      set text(size: 9pt)
      set par(leading: 3pt, spacing: 5pt, justify: false)
      let item(k, v) = if has(v) {
        text(font: label-font, size: 8pt, k)
        [ #v ]
        parbreak()
      }
      text(font: label-font, size: 9pt, upper(typ))
      parbreak()
      item("THESIS WITHIN:", major)
      item("NUMBER OF CREDITS:", m("credits"))
      item("PROGRAMME OF STUDY:", m("programme"))
      item("AUTHOR:", names.join([, ]))
      item("JÖNKÖPING", m("date"))
    }))
  })
  if has-work {
    set page(paper: "a4", margin: 25mm, numbering: "i", header: none, footer: context align(center, counter(page).display("i")), footer-descent: 12.7mm)
    counter(page).update(1)
    if has(s("abstract")) {
      {
        set par(justify: false, first-line-indent: 0pt, leading: 4pt, spacing: 5pt)
        text(size: 18pt, weight: "bold", words)
        v(7pt)
        [*Title:* #title]
        if names.len() > 0 { parbreak(); [*Authors:* #names.join([, ])] }
        if not meta.is_blind and has(m("advisor")) { parbreak(); [*Tutor:* #m("advisor")] }
        if has(m("date")) { parbreak(); [*Date:* #m("date")] }
        if meta.keywords_list.len() > 0 { parbreak(); [*Key terms:* #meta.keywords_list.join(", ")] }
      }
      v(12pt)
      text(size: 14pt, weight: "bold", [Abstract])
      parbreak()
      s("abstract")
    }
    let anchor = <jibs-body-start>
    if has(s("body")) or has(s("appendix")) {
      next()
      block(width: 100%, above: 0pt, below: 12pt, text(size: 14pt, weight: "bold", [Table of Contents]))
      {
        set par(leading: 3pt, spacing: 5pt, justify: false)
        show outline.entry: e => link(e.element.location(), e.indented(e.prefix(), [
          #e.body() #h(.25em)#box(width: 1fr,e.fill)#h(.25em)#context {
            let start = query(anchor).first(default: none)
            if start != none and e.element.location().page() >= start.location().page() { counter(page).at(e.element.location()).first() }
            else { numbering("i", counter(page).at(e.element.location()).first()) }
          }
        ]))
        outline(title: none, depth: 4)
      }
    }
    for (k, t) in ((image, [Figures]), (table, [Tables])) {
      context if query(figure.where(kind: k)).len() > 0 {
        v(12pt)
        text(size: 14pt, weight: "bold", t)
        parbreak()
        set par(leading: 3pt, spacing: 5pt, justify: false)
        outline(title: none, target: figure.where(kind: k))
      }
    }
    if has(s("body")) or has(s("bibliography")) or has(s("bib_manual")) or has(s("appendix")) or (not meta.is_blind and has(s("acknowledgements"))) {
      next()
      set page(paper: "a4", margin: (left: 35mm, top: 25mm, right: 25mm, bottom: 30mm), numbering: "1", header: none, footer: context align(center, counter(page).display("1")), footer-descent: 12.7mm)
      counter(page).update(1)
      [#metadata(none)<jibs-body-start>]
      set heading(numbering: "1.1")
      show heading: set text(size: 11pt, weight: "regular")
      show heading: set par(justify: false, leading: 3pt)
      show heading: set block(width: 100%, above: 12pt, below: 6pt, sticky: true)
      show heading.where(level: 1): set text(size: 14pt, weight: "bold")
      show heading.where(level: 2): set text(size: 12pt, weight: "bold")
      show heading.where(level: 3): set text(size: 11pt)
      show heading.where(level: 4): set text(size: 11pt, style: "italic")
      show quote.where(block: true): set text(size: 10pt)
      show quote.where(block: true): set par(leading: 3pt, spacing: 6pt)
      show footnote.entry: set text(size: 10pt)
      show footnote.entry: set par(leading: 3pt, spacing: 3pt)
      set figure(numbering: "1", gap: 6pt)
      show figure.caption: set text(size: 10pt, style: "italic")
      show figure.caption: set block(width: 100%, sticky: true)
      show figure.caption: set par(leading: 3pt, spacing: 3pt)
      show figure.where(kind: table): set figure.caption(position: top)
      show figure.where(kind: image): set figure.caption(position: bottom)
      show table.cell: set text(size: 10pt)
      show table.cell: set par(leading: 3pt, spacing: 3pt)
      s("body")
      if has(s("acknowledgements")) and not meta.is_blind {
        next()
        heading(numbering: none, [Acknowledgements])
        s("acknowledgements")
      }
      if has(s("bibliography")) or has(s("bib_manual")) {
        next()
        heading(numbering: none, [Reference list])
        {
          set par(leading: 4pt, spacing: 7pt)
          if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, hanging-indent: 1.25cm, leading: 4pt, entry-spacing: 7pt) }
          else { s("bib_manual") }
        }
      }
      if has(s("appendix")) {
        next()
        counter(heading).update(0)
        set heading(numbering: "A.1", supplement: [Appendix])
        let nodes(x) = if x.has("children") { x.children } else { (x,) }
        if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1) { heading(level: 1, [Appendix]) }
        s("appendix")
      }
    }
  }
}
