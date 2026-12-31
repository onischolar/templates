#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, [], [ ], "", ())
  let nums(..args) = {
    let n = args.pos()
    numbering(("1", "a.", "i.", "1.").at(calc.min(n.len(), 4) - 1), n.last())
  }
  set document(title: meta.title, author: (), keywords: meta.keywords_list)
  set page(paper: if meta.at("a4", default: false) { "a4" } else { "us-letter" }, margin: 1in, footer: context align(center, text(size: 11pt, [Page #counter(page).display("1") of #counter(page).final().first()])), footer-descent: 25%)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 10.77pt, spacing: 16.77pt, first-line-indent: (amount: 14.2pt, all: true), justify: true)
  set heading(numbering: nums)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false, leading: 3pt, spacing: 3pt)
  show heading: set block(width: 100%, above: 16.77pt, below: 6pt, sticky: true)
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 2): set text(size: 12pt)
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  set figure(gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [: ])
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show figure.caption.where(kind: table): set text(size: 11pt)
  show figure: set block(above: 8pt, below: 8pt)
  set table(inset: (x: 4pt, y: 4pt))
  show table: set text(size: 11pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  if has(meta.title) {
    block(width: 100%, below: 10pt, align(center, text(size: 14pt, weight: "bold", meta.title)))
  }
  
  if has(s("abstract")) {
    block(width: 100%, above: 4pt, below: 6pt, [*Abstract:* #s("abstract")])
  }
  if meta.keywords_list.len() > 0 {
    block(width: 100%, below: 6pt, text(size: 12pt, [*Keywords:* #meta.keywords_list.sorted(key: lower).join(", ")]))
  }
  if has(s("body")) { s("body") }
  if has(s("conclusion")) {
    heading([Conclusions and Future Work])
    s("conclusion")
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    {
      set heading(numbering: "A.1", supplement: [Appendix])
      show heading.where(level: 1): h => context block(width: 100%, sticky: true, [Appendix #numbering("A", counter(heading).at(h.location()).first()) — #h.body])
      s("appendix")
    }
  }
  for (key, label) in (("figures", [Figures]), ("tables", [Tables]), ("anonymous-acknowledgements", [Acknowledgment]), ("ai-use", [AI Use Disclosure])) {
    if has(s(key)) {
      heading(numbering: none, label)
      s(key)
    }
  }
  if has(s("bibliography")) {
    heading(numbering: none)[References]
    render-bib(s("bibliography"), size: 12pt, leading: 4pt, entry-spacing: 4pt)
  }
}
