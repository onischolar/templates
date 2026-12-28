#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: [])
  let has(x) = x not in (none, "", [], [ ], ())
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let sup(a) = affiliations(a).map(u => str(units.position(x => x == u) + 1)).join(",")
  let sect(k, name) = {
    if has(s(k)) {
      heading(level: 1, numbering: none, name)
      s(k)
    }
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper:"us-letter", margin:(top:.75in,left:.75in,right:.75in,bottom:1.2in), numbering:none)
  set text(font: ("Tahoma",) + latin-sans, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: "en")
  set par(first-line-indent: (amount: .5in, all: true), leading: 2.5pt, spacing: 3pt, justify: true)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 8pt, below: 3pt, sticky: true)
  show heading.where(level: 2): set text(size: 12pt)
  show heading.where(level: 3): set text(font: latin-sans,size: 12pt, style: "italic")
  show heading.where(level: 4).or(heading.where(level: 5)).or(heading.where(level: 6)): set text(font: latin-sans,size: 12pt, style: "italic", weight: "regular")
  show heading.where(level:1): h => block(width:100%,sticky:true,align(center,h))
  show heading.where(level:1): set block(above:14pt,below:14pt)
  show heading.where(level:2): set text(font: latin-sans,style:"italic",weight:"bold")
  show heading.where(level:2): set block(above:14pt,below:3pt)

  set figure(gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)

  show figure.caption: set text(size: 12pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show figure.caption: c => block(width: 100%, sticky: c.position == top, inset: (bottom: if c.position == top { 3pt } else { 0pt }), align(center, c))
  set table(align: left + top, inset: (x: 3pt, y: 3pt))
  show table.cell: set text(size: 12pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 8pt, below: 8pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  if has(meta.title) { block(width:100%,below:14pt,align(center,text(size:14pt,weight:"bold",upper(meta.title)))) }
  if authors.len()>0 {
    block(width:100%,below:28pt,align(center, {
      set text(font: latin-sans,style:"italic",size:12pt)
      for a in authors {
        block(width:100%,a.name)
        for u in affiliations(a) {block(width:100%,u)}
      }
    }))
  }
  if not meta.is_blind and has(s("biography")) {heading(numbering:none)[Biography];align(center,text(font: latin-sans,style:"italic",s("biography")))}
  sect("abstract",[Abstract])
  s("body")
  if not meta.is_blind {
    sect("acknowledgements", [Acknowledgments])
    sect("funding", [Funding])
  }
  sect("ai-disclosure", [AI Disclosure])
  if has(s("appendix")) {
    let ap = s("appendix")
    let pieces = ap.at("children", default: (ap,))
    let starts = range(pieces.len()).filter(i => pieces.at(i).func() == heading and pieces.at(i).at("depth", default: 1) == 1)
    for i in range(calc.max(1, starts.len())) {
      let letter = numbering("A", i + 1)
      let first = if i == 0 { 0 } else { starts.at(i) }
      let last = starts.at(i + 1, default: pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement: [Appendix], numbering: (..n) => if n.pos().len() == 1 { letter } else { letter + "." + n.pos().slice(1).map(str).join(".") })
        show heading.where(level: 1): h => block(width: 100%, sticky: true, strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        show figure.where(kind: table): set figure(numbering: n => numbering("A.1", i + 1, n))
        show figure.where(kind: image): set figure(numbering: n => numbering("A.1", i + 1, n))
        set math.equation(numbering: n => [(#numbering("A.1", i + 1, n))])
        if starts.len() == 0 { heading(level: 1, [Appendix]) }
        pieces.slice(first, last).join()
      }
    }
  }
  if has(s("bibliography")) {
    heading(numbering: none)[References]
    render-bib(s("bibliography"), size: 12pt, leading: 2.5pt, entry-spacing: 2.5pt, hanging-indent: 1em)
  }
}
