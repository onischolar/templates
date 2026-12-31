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
  set page(paper:"a4", margin:(left:57.6pt,right:53pt,top:84pt,bottom:56pt), numbering:none, header:context if here().page()>1 { set text(size:9pt); grid(columns:(1fr,1fr),g("conference_short", d:"WCEE"),align(right, if meta.is_blind {[] } else {g("short_authors")})) }, footer:context if here().page()>1 {align(center,text(size:9pt,counter(page).display("1")))})
  set text(font: ("Arial",) + latin-sans, size: 10pt, top-edge: 1em, bottom-edge: 0pt, lang: "en")
  set par(first-line-indent: 0pt, leading: 2.1pt, spacing: 6pt, justify: true)
  set heading(numbering: "1.1.")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 11pt, below: 3pt, sticky: true)
  show heading.where(level: 2): set text(size: 10pt)
  show heading.where(level: 3): set text(size: 10pt, style: "italic", weight:"regular")
  show heading.where(level: 3).or(heading.where(level: 4)).or(heading.where(level: 5)).or(heading.where(level: 6)): set heading(numbering:none)
  show heading.where(level: 4).or(heading.where(level: 5)).or(heading.where(level: 6)): set text(size: 10pt, style: "italic", weight: "regular")

  set figure(gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show figure.caption: c => block(width: 100%, sticky: c.position == top, align(center, c))
  set table(align: left + top, inset: (x: 3pt, y: 3pt))
  show table.cell: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 8pt, below: 8pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  block(width:100%,align(center, {
    set text(size:10pt,weight:"bold")
    text(g("conference_short", d: "WCEE"))
    linebreak()
    text(upper(g("conference_title", d: "World Conference on Earthquake Engineering")))
    for k in ("conference_location", "conference_date", "conference_website") {
      if has(g(k)) {
        linebreak()
        text(weight: if k == "conference_website" { "regular" } else { "bold" },if k == "conference_website" { g(k) } else { upper(g(k)) })
      }
    }
  }))
  v(20pt)
  if has(meta.title) {
    block(width: 100%, below: 12pt, align(center, par(justify: false, first-line-indent: 0pt, text(size: 13pt, weight: "bold", hyphenate: false, upper(meta.title)))))
  }
  if authors.len() > 0 {
    block(width: 100%, below: 8pt, align(center, text(size: 11pt, authors.map(a => [#a.name#if has(sup(a)) {super(sup(a))}]).join(", "))))
    for (i,u) in units.enumerate() {
      block(width: 100%, below: 3pt, align(center, text(size: 10pt, [#super(str(i+1)) #u])))
    }
    
  }
  if not meta.is_blind and has(g("correspondence")) { block(width:100%,align(center,g("correspondence"))) }
  if has(s("abstract")) {
    block(width:100%,above:24pt,below:8pt,{[*Abstract:* #emph(s("abstract"))]})
  }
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
    render-bib(s("bibliography"), size: 10pt, leading: 2pt, entry-spacing: 2pt, hanging-indent: 1em)
  }
}
