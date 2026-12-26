#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k, d: "") = {let x=meta.at(k,default:d);if x==none {d}else{x}}
  let s(k) = slots.at(k, default: [])
  let has(k) = s(k) not in (none, [])
  let blind = m("is_blind", d: false)
  let people = if blind { () } else { m("authors", d: ()) }
  let title = m("title")
  let surname = if blind { "" } else { m("pi_surname") }
  let acronym = m("acronym")
  let units(a) = a.at("affiliation_list", default: ()).map(u => {
    let en = u.at("name_en", default: "")
    if en not in ("", none) { en } else { u.at("name", default: "") }
  }).filter(u => u not in ("", none)).dedup()
  set document(title: title, author: people.map(a => a.name))
  set text(font: latin-serif, lang: "en", size: 12pt, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
  set page(paper: "a4", margin: (x: 2cm, y: 1.5cm), numbering: none, header-ascent: 1pt, footer-descent: 12pt,
    header: {
      set text(size: 11pt)
      set par(first-line-indent: 0pt, leading: 1.8pt)
      grid(columns: (1fr, 1fr, 1fr), column-gutter: 8pt, align(left, surname), align(center, [Part B]), align(right, acronym))
    },
    footer: context align(center, counter(page).display("1")),
  )
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(sticky: true, above: 1.8pt, below: 1.8pt)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: image): f => context {
    let gap = text.size + par.leading
    if f.placement == none { set block(above: gap, below: gap);f }
    else { set place(clearance: calc.max(gap.to-absolute(), place.clearance.to-absolute())); f }
  }
  show figure.caption: c => block(width: 100%, above: 1.8pt, below: 1.8pt, sticky: c.kind == table, align(left, c))
  let narrative(x) = {
    set par(spacing: 5.8pt)
    show heading: set block(above: 5.8pt, below: 1.8pt)
    show table.cell: set par(spacing: 1.8pt)
    show figure.caption: set par(spacing: 1.8pt)
    x
  }
  let sub(h,k) = if has(k) { heading(level:2,h); narrative(s(k)) }
  let main(h) = heading(level:1,underline(text(size:14pt,h)))
  v(37.4pt)
  context {
    let headings = align(center, {
      set text(size: 14pt)
      set par(leading: 2.2pt)
      block(width: 100%, above: 0pt, below: 0pt, title)
      v(19pt)
      block(width: 100%, above: 0pt, below: 0pt, strong([ERC Proof of Concept Lump Sum Grant 2027#linebreak()#[(ERC-2027-PoC)]]))
      v(18pt)
      strong([Part B])
    })
    let h = measure(headings,width: 17cm).height
    headings
    if has("abstract") {
      v(calc.max(16pt, 240pt - h))
      pad(left: 36.9pt, block(width: 392.6pt, stroke: 0.75pt + black, inset: 7.7pt, breakable: true, {
        heading(level:1)[Abstract]
        narrative(s("abstract"))
      }))
    }
  }
  let idea = has("idea") or has("innovation") or has("high-risk")
  let method = has("approach") or has("pathway") or has("body") or has("resources") or has("timeline") or people.len()>0 or (not blind and has("team"))
  let management = has("strategic-lead") or has("management") or has("risk-table")
  if idea or method or management or has("bibliography") { pagebreak(weak: true); v(20pt) }
  if idea {
    main([Section 1a: The idea – Breakthrough Innovation potential])
    sub([1a.i. Brief description of the idea to be taken to proof of concept:], "idea")
    sub([1a.ii. Demonstration of Breakthrough Innovation Potential:], "innovation")
    sub([1a.iii. Demonstration of the high-risk/high-gain idea:], "high-risk")
  }
  if method {
    main([Section 1b: Approach and Methodology])
    sub([1b.i. Approach and methodology], "approach")
    sub([1b.ii. Activities on the pathway to innovation], "pathway")
    if has("body") or has("timeline") or has("resources") or people.len()>0 or (not blind and has("team")) { heading(level:2)[1b.iii. Plan of the proof of concept - Description of the Action:] }
    if has("body") { narrative(s("body")) }
    sub([Description of the Action and timescale:], "timeline")
    sub([Description of the resources], "resources")
    if not blind and (has("team") or people.len()>0) {
      heading(level:2)[Description of the team (including the PI):]
      for (i,a) in people.enumerate() {
        let u = units(a)
        [#a.name#if i == 0 { [ (PI)] }#if u.len()>0 { [ (#u.join("; "))] }]
        parbreak()
      }
      if has("team") { narrative(s("team")) }
    }
  }
  if management {
    main([Section 1c: Principal Investigator - strategic lead and project management])
    sub([The Strategic Lead:], "strategic-lead")
    sub([The Project Management:], "management")
    if has("risk-table") {
      block(sticky: true, above: 1.8pt, below: 1.8pt, [Use this risk mitigation table to summarise the information in this section:])
      set table(stroke: .5pt + black, inset: 4pt, align: (x,y) => if y == 0 { center + top } else { left + top })
      s("risk-table")
    }
  }
  if has("bibliography") and (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    heading(level:2)[References]
    render-bib(s("bibliography"), size: 12pt, leading: 1.8pt, entry-spacing: 1.8pt, hanging-indent: 1.25cm)
  }
}
