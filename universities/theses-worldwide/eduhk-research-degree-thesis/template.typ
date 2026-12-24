#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let degree = g("degree", default: "phd")
  let degree-name = if degree == "mphil" { [Master of Philosophy] } else if degree == "edd" { [Doctor of Education] } else { [Doctor of Philosophy] }
  let named = not meta.is_blind
  let names = meta.authors.map(a => a.name).filter(a => a != "" and a != none)
  let author = if named and names.len() > 0 { names.first() } else { "" }
  let size = 12pt
  let edd = degree == "edd"
  let baseline = if edd { 32.64pt } else { 27.6pt }
  let lead = baseline - size
  let c(t) = block(width: 100%, align(center, t))
  let next() = pagebreak(weak: true)
  set document(title: meta.title, author: if author == "" { () } else { (author,) })
  set page(paper: "a4", margin: 25.4mm, numbering: none)
  set text(font: latin-serif, size: size, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: lead, first-line-indent: (amount: 12.7mm, all: true))
  {
    set par(first-line-indent: 0pt, justify: false, spacing: lead)
    v(112pt)
    c(strong(meta.title))
    if named and author != "" {
      v(40pt)
      c([by])
      v(40pt)
      c(author)
    }
    v(26pt)
    c([A Thesis Submitted to])
    c([The Education University of Hong Kong])
    c([in Partial Fulfilment of the Requirement for])
    c([the Degree of #degree-name])
    if g("submission-date") != "" { v(30pt); c(g("submission-date")) }
  }
  next()
  set page(numbering: "i", header-ascent: 5mm, footer-descent: 2mm, header: if edd { none } else { context align(right, numbering("i", here().page() - 1)) }, footer: if edd { context align(center, text(size: 9pt, numbering("i", here().page()))) } else { none })
  counter(page).update(if edd { 2 } else { 1 })
  set heading(numbering: "1.1", supplement: [Section])
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set text(size: size, weight: "bold")
  show heading: set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 1): set align(center)
  let h0(t) = heading(level: 1, numbering: none, outlined: true, t)
  let front(t, body) = { h0(t); body; next() }
  if named and (author != "" or has("originality")) {
    front([Statement of Originality], if has("originality") { s("originality") } else {
      set par(first-line-indent: 0pt)
      [I, #author, declare that I am the sole author of this thesis. The material presented is my original work, except where acknowledged. I have complied with the University's policies and regulations on academic honesty, copyright and plagiarism. No material in this thesis has been submitted for a degree at this or another university.]
    })
  }
  if named and has("ai-declaration") { front([Declaring Use of AI Tools], s("ai-declaration")) }
  if has("abstract") {
    front([Abstract], {
      s("abstract")
      if meta.keywords != "" { parbreak(); [#emph([Keywords:]) #meta.keywords] }
    })
  }
  if has("abstract-zh") { front([Chinese Abstract], oni-passage("zh-TW", s("abstract-zh"))) }
  if named and has("acknowledgements") { front([Acknowledgements], s("acknowledgements")) }
  context if query(heading.where(outlined: true)).len() > 0 {
    front([Table of Contents], outline(title: none, depth: 4, indent: 18pt))
  }
  if has("abbreviations") { front([List of Abbreviations], s("abbreviations")) }
  let ap = state("eduhk-ap", "")
  let num(n) = {
    let a = ap.get()
    if a != "" { a + "." + str(n) } else if degree == "phd" { str(n) } else { [#counter(heading).get().first().#n] }
  }
  show figure.where(kind: image): set figure(numbering: num, supplement: [Figure])
  show figure.where(kind: table): set figure(numbering: num, supplement: [Table])
  show figure.where(kind: image): set figure.caption(position: if degree == "phd" { top } else { bottom })
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: cap => context block(width: 100%, sticky: true, align(left, {
    set par(first-line-indent: 0pt, justify: false, spacing: lead)
    strong([#cap.supplement #cap.counter.display(cap.numbering)])
    if degree == "phd" { linebreak(); emph(cap.body) } else { [ #cap.body] }
  }))
  context if query(figure.where(kind: image, outlined: true)).len() > 0 {
    front([List of Figures], outline(title: none, target: figure.where(kind: image, outlined: true)))
  }
  context if query(figure.where(kind: table, outlined: true)).len() > 0 {
    front([List of Tables], outline(title: none, target: figure.where(kind: table, outlined: true)))
  }
  let body-folio() = context {
    let loc = query(metadata.where(value: "eduhk-body-start"))
    if loc.len() > 0 { str(here().page() - loc.first().location().page() + 1) }
  }
  set page(margin: if edd { (x: 90pt, y: 72pt) } else { 25.4mm }, numbering: "1", header-ascent: 5mm, footer-descent: 4mm, header: if edd { none } else { align(right, body-folio()) }, footer: if edd { align(center, text(size: 9pt, body-folio())) } else { none })
  counter(page).update(1)
  metadata("eduhk-body-start")
  counter(heading).update(0)
  show figure: set block(above: lead, below: lead)
  set table(align: left + top)
  show table.cell: set align(left + top)
  show table.cell: set par(first-line-indent: 0pt, justify: false)
  set math.equation(numbering: n => [(#num(n))], supplement: [Equation])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt)
  {
    set heading(numbering: (..ns) => {
      if ns.pos().len() == 1 { [Chapter #ns.pos().first():] }
      else { numbering("1.1", ..ns.pos()) }
    })
    show heading.where(level: 1): hd => {
      next()
      if degree != "phd" {
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
      }
      hd
    }
    s("body")
  }
  if has("bibliography") {
    next()
    h0([References])
    render-bib(s("bibliography"), size: 12pt, leading: if degree == "mphil" { 8.7pt } else { lead }, hanging-indent: 12.7mm)
  }
  if has("appendix") {
    next()
    counter(heading).update(0)
    {
      set heading(numbering: (..ns) => if ns.pos().len() == 1 { [Appendix #numbering("A", ns.pos().first()):] } else { numbering("A.1", ..ns.pos()) }, supplement: [Appendix])
      show heading.where(level: 1): hd => context {
        next()
        ap.update(numbering("A", counter(heading).get().first()))
        counter(figure.where(kind: table)).update(0)
        counter(figure.where(kind: image)).update(0)
        counter(math.equation).update(0)
        hd
      }
      s("appendix")
    }
  }
}
