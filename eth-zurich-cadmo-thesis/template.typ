#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let next() = pagebreak(weak: true)
  let running = state("cadmo.running", [])
  let chapter-no = state("cadmo.chapter", "")
  let number(n) = context {
    let c = chapter-no.get()
    if c == "" { str(n) } else { [#c.#n] }
  }
  let margin = (left: 40mm, right: 40mm, top: 45mm, bottom: 43mm)
  let head = context {
    if query(heading.where(level: 1)).any(h => h.location().page() == here().page()) == false {
      let title = running.get()
      if title != [] {
        align(right, text(size: 11pt, title))
        line(length: 100%, stroke: .5pt)
      }
    }
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: margin, numbering: none, number-align: right + bottom,
    header-ascent: 16pt, footer-descent: 27pt)
  set text(font: latin-serif + zh-serif, size: 11pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 2.6pt, spacing: 9.4pt, first-line-indent: 0pt)
  show heading: set text(font: latin-sans + zh-sans)
  show heading.where(level: 2): set text(size: 14pt, weight: "bold")
  show heading.where(level: 3): set text(size: 12pt, weight: "bold")
  show heading.where(level: 4): set text(size: 11pt, weight: "bold")
  show heading.where(level: 2): set block(above: 13pt, below: 7pt)
  show heading.where(level: 3): set block(above: 11pt, below: 5pt)
  show heading.where(level: 4): set block(above: 9pt, below: 4pt)
  show figure.caption: set text(font: latin-sans + zh-sans, size: 9pt)
  show figure.caption: set figure.caption(separator: [: ])
  show figure.where(kind: image): set figure(numbering: number)
  show figure.where(kind: table): set figure(numbering: number)
  show math.equation.where(block: true): set math.equation(numbering: n => [(#number(n))])
  show figure.where(kind: table): set figure.caption(position: top)
  show footnote.entry: set text(size: 9pt)
  show heading.where(level: 2): h => {
    if h.numbering != none {
      let n = counter(heading).at(h.location())
      running.update([#numbering(h.numbering, ..n). #h.body])
    }
    h
  }
  show heading.where(level: 1): h => {
    if h.numbering != none {
      let n = counter(heading).at(h.location()).first()
      running.update([])
      chapter-no.update(numbering(h.numbering, n))
      counter(math.equation).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      align(center, text(size: 14pt, [#h.supplement #numbering(h.numbering, n)]))
    } else { running.update(h.body) }
    block(width: 100%, sticky: true)[
      #line(length: 100%, stroke: .6pt)
      #v(12pt)
      #align(center, text(size: 21pt, weight: "bold", h.body))
      #v(12pt)
      #line(length: 100%, stroke: .6pt)
    ]
    v(20pt)
  }

  {
    set text(font: latin-sans + zh-sans)
    move(dx: -24pt, image("ETHlogo.pdf", width: 2in))
    v(.65fr)
    align(center, text(size: 25pt, weight: "bold", meta.title))
    v(1in)
    align(center, text(size: 14pt, if g("degree_type") == "bachelor" { "Bachelor Thesis" } else { "Master Thesis" }))
    if names.len() > 0 { align(center, text(size: 14pt, names.join(", "))) }
    if g("submission_date") != "" { align(center, text(size: 14pt, g("submission_date"))) }
    v(1fr)
    align(right, {
      if named and g("advisors") != "" { block[Advisors: #g("advisors")] }
      let dept = g("department")
      block[#(if dept == "" { "Department of Computer Science" } else { dept }), ETH Zürich]
    })
  }
  next()
  set page(numbering: "i")
  counter(page).update(1)
  if named and "acknowledgements" in slots {
    heading(numbering: none, outlined: false)[Acknowledgments]
    s("acknowledgements")
    next()
  }
  if "abstract" in slots {
    {
      set page(numbering: none, header: none, footer: none)
      set text(size: 10pt)
      align(center, text(weight: "bold", [Abstract]))
      block(above: 10pt, inset: (x: 14pt), s("abstract"))
      next()
    }
  }
  heading(numbering: none, outlined: false)[Contents]
  outline(title: none, depth: 3, indent: 15pt)
  next()
  set page(numbering: "1", header: head)
  counter(page).update(1)
  running.update([])
  {
    set heading(supplement: [Chapter], numbering: (..ns) => numbering("1.1", ..ns.pos()))
    show heading.where(level: 1): h => { next(); h }
    show heading.where(level: 4): set heading(numbering: none)
    slots.body
  }
  if slots.bibliography != none {
    next()
    heading(numbering: none)[Bibliography]
    render-bib(slots.bibliography)
  }
  if "appendix" in slots {
    next()
    counter(heading).update(0)
    set heading(supplement: [Appendix], numbering: "A.1")
    show heading.where(level: 1): h => { next(); h }
    s("appendix")
  }
  if named {
    next()
    set page(margin: 0pt, numbering: none, header: none, footer: none)
    image("declaration-originality.pdf", width: 210mm, height: 297mm)
  }
}
