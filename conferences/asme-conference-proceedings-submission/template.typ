#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let authors = if meta.is_blind { () } else { meta.authors }
  let aff(a) = a.affiliation_list.map(u => if u.at("name_en", default: "") != "" { u.name_en } else { u.name }).filter(x => x != "").dedup()
  let location(a) = a.at("location", default: a.at("country", default: ""))
  let contact = authors.filter(a => a.at("corresponding", default: false) and a.at("email", default: "") != "")
  let groups = ()
  for a in authors {
    let units = aff(a)
    let loc = location(a)
    if groups.len() > 0 and groups.last().units == units and groups.last().loc == loc {
      let old = groups.pop()
      groups.push((units: units, loc: loc, members: old.members + (a,)))
    } else {
      groups.push((units: units, loc: loc, members: (a,)))
    }
  }
  let conf = meta.at("conference_name", default: "")
  let code = meta.at("conference_code", default: "")
  let date-place = meta.at("conference_date_place", default: "")
  let paper-no = meta.at("paper_number", default: "")
  let copyright-year = meta.at("copyright_year", default: "")
  let previous = if meta.is_blind { "" } else { meta.at("previous_affiliation", default: "") }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", columns: 2, margin: (top: .5in, bottom: 1in, left: .5in, right: .5in), footer: context align(center, {
    set text(font: ("Times New Roman",) + latin-serif, size: 10pt)
    move(dy: 5.15pt, grid(columns: (1fr, auto, 1fr), [], counter(page).display("1"),
      align(right, if copyright-year != "" { [Copyright © #copyright-year ASME] })))
  }))
  set columns(gutter: .38in)
  set text(font: ("Times New Roman",) + latin-serif, size: 10pt, lang: "en", region: "US", top-edge: .8em, bottom-edge: -.2em)
  set par(first-line-indent: (amount: 18pt, all: true), leading: 1.5pt, spacing: 1.5pt, justify: true)
  set heading(numbering: "1.1")
  show heading: set text(font: ("Arial",) + latin-sans, size: 10pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 11.5pt, below: 1.5pt, sticky: true)
  show heading.where(level: 1): h => context {
    block(width: 100%, sticky: true, if h.numbering == none { upper(h.body) } else {
      let num = numbering(h.numbering, ..counter(heading).at(h.location()))
      [#num. #upper(h.body)]
    })
  }
  show heading.where(level: 2): set block(above: 8pt, below: 1.5pt, sticky: true)
  show heading.where(level: 3): set block(above: 8pt, below: 1.5pt, sticky: true)
  show heading.where(level: 4): set block(above: 8pt, below: 1.5pt, sticky: true)
  show heading.where(level: 5): set block(above: 8pt, below: 1.5pt, sticky: true)
  show heading.where(level: 6): set block(above: 8pt, below: 1.5pt, sticky: true)
  set table(align: (x, y) => if x == 0 { left + top } else { center + top }, inset: (x: 3pt, y: 4pt))
  show table.cell: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set figure(gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure: set block(above: 10pt, below: 10pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt, justify: false)
  show figure.caption: c => context {
    let label = if c.numbering == none { [] } else { text(font: ("Arial",) + latin-sans, size: 10pt, weight: "bold")[#if c.kind == image { [FIGURE] } else { upper(c.supplement) } #c.counter.display(c.numbering):] }
    block(width: 100%, sticky: c.kind == table, align(left, [#label #text(size: 9pt, upper(c.body))]))
  }
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  place(top, scope: "parent", float: true, {
    set text(font: ("Arial",) + latin-sans, size: 10pt, top-edge: 1em, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt, justify: false)
    block(width: 100%, {
      context {
        let header = align(right, {
          if conf != "" { strong(conf.split("\n").join(linebreak())); linebreak() }
          if code != "" { strong(code); linebreak() }
          if date-place != "" { strong(date-place) }
        })
        v(4.7pt)
        header
        if paper-no != "" {
          v(calc.max(0pt, 78.6pt - measure(header).height))
          align(right, text(size: 18pt, weight: "bold", paper-no))
        } else if conf != "" or date-place != "" or code != "" { v(12pt) }
      }
      v(if paper-no != "" {39.5pt} else {18pt})
      align(center, text(size: 11pt, weight: "bold", if meta.at("title_case", default: "upper") == "upper" { upper(meta.title) } else { meta.title }))
      if groups.len() > 0 {
        v(18pt)
        let author-block(g) = align(center, {
          strong(g.members.map(a => [#a.name#if contact.any(c => c.name == a.name) { super("*") }]).join([, ]))
          if g.units.len() > 0 {
            linebreak()
            g.units.join(linebreak())
          }
          if g.loc not in ("",none) {linebreak();g.loc}
          for a in g.members {
            let details=("address","present_address","note","orcid").map(k=>a.at(k,default:"")).filter(v=>v not in ("",none))
            if details.len()>0{linebreak();text(size:9pt,[#a.name: #details.join("; ")])}
          }
        })
        grid(columns: range(calc.min(groups.len(), 3)).map(_ => 1fr), column-gutter: 12pt, row-gutter: 12pt, ..groups.map(author-block))
      }
      v(17pt)
    })
  })
  if contact.len() > 0 or previous != "" {
    place(bottom, scope: "parent", float: true, block(width: 100%, {
      set text(size: 9pt)
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
      line(length: 1.5in, stroke: .5pt)
      v(3pt)
      if contact.len() > 0 { [#super("*") Contact author: #contact.map(a => [#a.name, #a.email]).join([; ])] }
      if previous != "" { parbreak(); [Previously affiliated: #previous] }
    }))
  }
  if "abstract" in slots {
    heading(numbering: none, outlined: false)[Abstract]
    emph(slots.abstract)
    parbreak()
  }
  if meta.keywords_list.len() > 0 {
    [Keywords: #meta.keywords_list.join(", ")]
    parbreak()
  }
  if "symbols" in slots {
    heading(numbering: none, outlined: false)[Nomenclature]
    slots.symbols
  }
  slots.body
  let ai = slots.at("ai-use", default: none)
  if ("acknowledgements" in slots and not meta.is_blind) or ai not in (none, [], [ ]) {
    heading(numbering: none)[Acknowledgements]
    if not meta.is_blind { slots.at("acknowledgements", default: []) }
    if ai not in (none, [], [ ]) { parbreak(); ai }
  }
  if "appendix" in slots {
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Appendix])
    show heading.where(level: 1): h => context {
      block(width: 100%, sticky: true, [APPENDIX #numbering(h.numbering, ..counter(heading).at(h.location())). #upper(h.body)])
    }
    slots.appendix
  }
  if slots.bibliography != none {
    heading(numbering: none)[References]
    render-bib(slots.bibliography, size: 10pt, leading: 1.5pt, entry-spacing: 1.5pt)
  } else if slots.at("bib_manual", default: none) not in (none, [], [ ]) {
    heading(numbering: none)[References]
    slots.bib_manual
  }
}
