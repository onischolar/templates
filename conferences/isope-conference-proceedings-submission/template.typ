#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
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
  set page(paper:"us-letter", margin:(left:34.2pt,right:34.2pt,top:36.72pt,bottom:77.5pt), columns:2, numbering:none)
  set text(font: ("Times New Roman",)+latin-serif, size: 9pt, top-edge: 1em, bottom-edge: 0pt, lang: "en")
  set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 3pt, justify: true)
  set heading(numbering: none)
  show heading: set text(size: 10pt, weight: "bold")
  show heading.where(level: 1).or(heading.where(level: 2)).or(heading.where(level: 4)).or(heading.where(level: 5)).or(heading.where(level: 6)): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1).or(heading.where(level: 2)).or(heading.where(level: 4)).or(heading.where(level: 5)).or(heading.where(level: 6)): set block(above: 8pt, below: 3pt, sticky: true)
  show heading.where(level: 2): set text(size: 9pt)
  show heading.where(level: 3): set text(size: 9pt, style: "italic")
  show heading.where(level: 4).or(heading.where(level: 5)).or(heading.where(level: 6)): set text(size: 9pt, style: "italic", weight: "regular")

  set figure(gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure.caption(position: top)

  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show figure.caption: c => block(width: 100%, sticky: c.position == top, inset: (bottom: if c.position == top { 3pt } else { 0pt }), align(left, c))
  set table(align: left + top, inset: (x: 3pt, y: 3pt))
  show table.cell: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 8pt, below: 8pt)
  show math.equation.where(block: true): set align(left)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set columns(gutter:25.2pt)
  show heading.where(level:1): h=>block(width:100%,sticky:true,upper(h.body))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3): it => [#text(size: 9pt, style:"italic", weight:"bold")[#it.body.]#h(.3em)]
  let front = {
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    grid(columns:(1fr,auto),align:(left,right),column-gutter:8pt,
      text(size:9pt,weight:"bold",style:"italic",{
        if has(g("conference_title")) {g("conference_title")} else {[Proceedings of the International Ocean and Polar Engineering Conference]}
        if has(g("conference_date")) {linebreak();g("conference_date")}
        if has(g("publication_line")) {linebreak();g("publication_line")}
      }),
      text(size:9pt,weight:"bold")[www.isope.org])
    v(80pt)
    if has(meta.title){block(width:100%,below:12pt,align(center,text(size:12pt,weight:"bold",meta.title)))}
    if authors.len()>0 {
      block(width:100%,below:8pt,align(center,text(size:10pt,style:"italic",authors.map(a=>[#a.name#if has(sup(a)){super(sup(a))}]).join(", ",last:", and "))))
      for (j,u) in units.enumerate(){block(width:100%,align(center,text(size:9pt,[#super(str(j+1)) #u])))}
    }
  }
  place(top,scope:"parent",float:true,clearance:10pt,front)
  if has(s("abstract")) {
    block(above: 8pt, below: 3pt, text(size: 10pt,weight:"regular")[ABSTRACT])
    s("abstract")
    parbreak()
  }
  if meta.keywords_list.len()>0 { parbreak(); [*KEY WORDS:* #meta.keywords_list.join("; ")];parbreak() }
  oni-run-in-headings(s("body"), levels: (3,))
  if not meta.is_blind {
    sect("acknowledgements", [Acknowledgments])
    sect("funding", [Funding])
  }
  sect("ai-disclosure", [AI Disclosure])
  if has(s("bibliography")) {
    heading(numbering: none)[References]
    render-bib(s("bibliography"), size: 9pt, leading: 2pt, entry-spacing: 2pt, hanging-indent: 1em)
  }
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

}
