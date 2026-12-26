#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let title = meta.at("title", default: "")
  let s(k) = slots.at(k, default: [])
  set document(title: title, author: (), keywords: ())
  set page(paper: "a4", margin: 2cm, numbering: none)
  set text(font: latin-sans, size: 12pt, lang: "en", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, first-line-indent: 0pt, leading: 2.65pt, spacing: 2.65pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(sticky: true, above: 17.3pt, below: 2.65pt)
  set table(align: left + top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: image): it => context {
    let gap = text.size + par.leading
    if it.placement == none { block(above: gap, below: gap, it) }
    else {
      set place(clearance: calc.max(gap.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  show figure.caption: c => if c.kind in (image, table) {
    block(width: 100%, sticky: c.kind == table, align(left, c))
  } else { c }
  show link: it => it.body
  let prose(c) = {
    set par(spacing: 7.65pt)
    show table.cell: set par(spacing: 2.65pt)
    show figure.caption: set par(spacing: 2.65pt)
    show footnote.entry: set par(spacing: 2.65pt)
    c
  }
  heading[A: Project title]
  title
  heading[B: In a nutshell]
  prose(s("abstract"))
  heading[C: Research idea and context]
  prose(s("background"))
  heading[D: Proposed method of solution or concept]
  prose(s("body"))
  heading[E: Major gains and obstacles]
  prose(s("gains-obstacles"))
  heading[F: Appropriateness]
  prose(s("appropriateness"))
  heading[G: Probable objections]
  prose(s("objections"))
  heading[H: References]
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    render-bib(s("bibliography"), size: 12pt, leading: 2.65pt, entry-spacing: 2.65pt)
  }
  if slots.at("explanatory-figures", default: none) not in (none, []) {
    heading[Figure(s)]
    s("explanatory-figures")
  }
}
