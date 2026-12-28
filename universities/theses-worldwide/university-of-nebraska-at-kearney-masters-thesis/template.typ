#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let work = ("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","abbreviations","endnotes").any(k => has(at(k)))
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  let position = get("pagination", d: "upper")
  set page(paper: "us-letter", margin: 1in)
  set text(font: ("Aptos",) + latin-sans, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 12pt, spacing: 12pt, first-line-indent: 0pt, justify: false)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(width: 100%, above: 24pt, below: 12pt, sticky: true)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set align(left)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(size: 12pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 12pt, weight: "regular")
  set figure(numbering: "1", gap: 6pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set table(align: left + top)
  show table: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 4pt)
  align(center, block(width: 100%, {
    upper(meta.title)
    v(1fr)
    [A Thesis]
    parbreak()
    [Presented to the]
    parbreak()
    [Graduate Faculty#if has(get("department")) { [ of the #get("department") Department] }]
    parbreak()
    [and the]
    parbreak()
    [Faculty of the Graduate College]
    parbreak()
    [University of Nebraska]
    v(1fr)
    [In Partial Fulfillment]
    parbreak()
    [of the Requirements for the Degree]
    if has(get("degree")) { parbreak(); get("degree") }
    parbreak()
    [University of Nebraska at Kearney]
    v(1fr)
    if has(name) { [By]; parbreak(); name }
    if has(get("date")) { parbreak(); get("date") }
  }))
  if work {
    pagebreak(weak: true)
    align(center, [THESIS ACCEPTANCE])
    v(20pt)
    [Acceptance for the faculty of the Graduate College, University of Nebraska, in partial fulfillment of the requirements#if has(get("degree")) { [ for the degree #get("degree")] }, University of Nebraska at Kearney.]
    v(20pt)
    align(center, [Supervisory Committee])
    grid(columns: (1fr, 1fr), [Name], [Department])
    let members = get("committee").split(";").filter(s => s != "")
    for i in range(calc.max(3, members.len())) {
      v(30pt)
      if i < members.len() {
        let parts = members.at(i).split("|")
        grid(columns: (1fr, 1fr), parts.first(), parts.slice(1).join("|"))
      }
      line(length: 100%, stroke: .5pt)
    }
    v(26pt)
    align(right, block(width: 60%, {
      line(length: 100%, stroke: .5pt)
      if has(get("advisor")) { get("advisor"); parbreak() }
      [Supervisory Committee Chair]
      v(24pt)
      line(length: 100%, stroke: .5pt)
      [Date]
    }))
    let front(t, b, listed: true) = {
      pagebreak(weak: true)
      heading(level: 1, numbering: none, outlined: listed, t)
      b
    }
    pagebreak(weak: true)
    set page(numbering: "i", footer: context align(center, counter(page).display("i")), footer-descent: 50%)
    if has(at("abstract")) { front([Abstract], at("abstract")) }
    if has(get("copyright_year")) {
      pagebreak(weak: true)
      align(center + horizon, [Copyright © #get("copyright_year") #name])
    }
    if has(at("dedication")) { front([Dedication], at("dedication")) }
    if has(at("acknowledgements")) { front([Acknowledgments], at("acknowledgements")) }
    front([Table of Contents], {
      set par(leading: 6pt, spacing: 6pt)
      outline(title: none, depth: 3)
    }, listed: false)
    context {
      for (t,k) in (([List of Tables],table),([List of Figures],image)) {
        if query(figure.where(kind:k)).len() > 0 { front(t, outline(title:none,target:figure.where(kind:k))) }
      }
    }
    if has(at("abbreviations")) { front([List of Abbreviations],at("abbreviations")) }
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1", header:context {if position=="upper" {align(right,counter(page).display("1"))}},footer:context {if position != "upper" {align(if position=="lower-right"{right}else{center},counter(page).display("1"))}},header-ascent:50%,footer-descent:50%)
    set par(first-line-indent:(amount:.5in,all:true))
    set heading(numbering:none,outlined:true)
    show heading.where(level:1): h => {
      pagebreak(weak:true)
      align(center,block(width:100%,h))
    }
    at("body")
    if has(at("bibliography")) or has(at("bib_manual")) {
      heading(level:1,numbering:none,if has(get("reference_title")) {get("reference_title")}else{[References]})
      if has(at("bibliography")) {render-bib(at("bibliography"),hanging-indent:.5in,leading:12pt,entry-spacing:12pt)}else{at("bib_manual")}
    }
    if has(at("appendix")) {
      counter(heading).update(0)
      show heading.where(level:1):set heading(numbering:n=>[Appendix #numbering("A",n):],supplement:[Appendix])
      at("appendix")
    }
  }
}
