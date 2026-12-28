#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("conflicts","anonymous_conflicts"), ("data_availability","anonymous_data_availability"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  show: oni-academic-defaults
  let g(key) = meta.at(key, default: "")
  let s(key) = slots.at(key, default: none)
  let ok(value) = value not in (none, [], "")
  let named = not meta.is_blind
  let people = if named { meta.authors } else { () }
  let units = people.map(a => a.affiliation_list).flatten().map(u => u.name).filter(x => x != "").dedup()
  let blue = rgb("#003399")
  let profile = (
    ("author_contributions", [Author Contributions], true),
    ("funding", [Funding], true),
    ("conflicts", [Conflict of Interest Statement], false),
    ("ethics", [Ethics Approval and Informed Consent], true),
    ("data_availability", [Data Availability Statement], false),
    ("ai_use", [Artificial Intelligence Use Declaration], true),
  )
  let dial(main, size: 12pt, bold: false, fill: black, above: 0pt, below: 0pt, sticky: false) = block(width: 100%, above: above, below: below, sticky: sticky, {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    align(left, text(size: size, weight: if bold {"bold"} else {"regular"}, fill: fill, main))
  })
  let marker(a) = a.affiliation_list.map(u => u.name).filter(u => u in units).dedup().map(u => str(units.position(n => n == u)+1))
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: 30mm,
    background: context if here().page() == 1 {
      set align(left + top)
      block(width: 210mm, height: 297mm, inset: (top: 51.5pt), {
        block(width: 100%, height: 62.3pt, fill: rgb("#DBEEF4"), inset: (left: 30mm, top: 8pt, right: 30mm), {
          set text(font: ("Helvetica",) + latin-sans)
          set par(first-line-indent: 0pt, justify: false, leading: 1.8pt, spacing: 1.8pt)
          text(size: 17pt, weight: "bold", fill: rgb("#B0105C"))[Journal of Integrated]
          linebreak()
          text(size: 17pt, weight: "bold", fill: rgb("#B0105C"))[Elementary Education]
          parbreak()
          text(size: 8pt)[eISSN 2776-1657 | pISSN 2828-223X]
        })
      })
    },
    header: context if here().page() > 1 {
      align(if calc.rem(here().page(),2)==0 { left } else { right }, text(size: 10pt, counter(page).display("1")))
    },
    footer: context if here().page() > 1 {
      set par(first-line-indent: 0pt, justify: false)
      line(length: 100%, stroke: 0.5pt)
      v(2pt)
      align(if calc.rem(here().page(), 2)==0 { left } else { right }, text(size: 8pt, if calc.rem(here().page(), 2)==0 { [Journal of Integrated Elementary Education] } else { [#if ok(g("short_title")) {g("short_title")} #if named and people.len()>0 { [| #people.first().name] }] }))
    })
  set text(font: ("Helvetica",) + latin-sans, lang: "en", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 10mm, all: true), leading: 3.85pt, spacing: 6.85pt, justify: true)
  set heading(numbering: (..ns) => {
    let all = ns.pos()
    if all.len() == 1 { numbering("1.", ..all) } else { numbering("1.1", ..all) }
  })
  show heading: it => block(width: 100%, sticky: true, above: 6pt, below: 6pt, {
    set par(first-line-indent: 0pt, hanging-indent: 0pt, leading: 4pt, justify: false)
    set text(size: 12pt, weight: "bold", fill: if it.level == 1 {blue} else {black})
    if it.numbering == none { it.body }
    else { grid(columns: (if it.level > 2 { 17mm } else { 10mm }, 1fr), align: left+top, context counter(heading).display(it.numbering), it.body) }
  })
  show figure.where(kind: image): set figure(supplement: [Fig.], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [Table], numbering: "1")
  set figure.caption(separator: [. ])
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 3pt)
  show figure.caption: set text(size: 11pt)
  show figure.caption.where(position: top): set align(left)
  show figure.caption.where(position: top): set block(sticky: true)
  show figure.caption.where(position: bottom): set align(center)

  show figure.where(kind: table): set figure.caption(position: top)
  set table(fill: (x,y) => if y==0 {rgb("#D9E2F3")} else {none})
  show table.cell: set align(left+top)
  show table: set text(size: 11pt)
  show math.equation.where(block: true): set math.equation(numbering: "(1)")
  v(42pt)
  dial(meta.title, size: 14pt, bold: true, fill: blue, below: 6pt, sticky: true)
  if people.len() > 0 {
    dial(people.map(a => {
      let ids = marker(a)
      [#a.name#if ids.len()>0 {super(ids.join(","))}#if a.name == g("corresponding_author") [\*]]
    }).join([, ]), size: 11pt, below: 6pt, sticky: true)
    for (i,u) in units.enumerate() { dial([#super(str(i+1)) #u], size: 9pt, below: 2pt, sticky: true) }
    if ok(g("correspondence_email")) { dial([\*Corresponding author: #g("correspondence_email")], size: 9pt, below: 4pt, sticky: true) }
    if people.any(a => ok(a.at("orcid", default: ""))) {
      dial(people.filter(a=>ok(a.at("orcid", default:""))).map(a=>[#a.name: #a.orcid]).join([; ]), size:9pt, below:4pt, sticky:true)
    }
  }
  if named and people.len()==0 and ok(g("correspondence_email")) {
    dial([Correspondence email: #g("correspondence_email")], size: 9pt, below: 4pt, sticky: true)
  }
  if ok(s("abstract")) or meta.keywords_list.len()>0 {
    let abs = block(width:100%, inset: 3.5mm, radius: 3mm, fill: rgb("#EBF7FF"), stroke: 1pt+rgb("#4BACC6"), {
      set text(size: 11pt)
      set par(first-line-indent: 0pt, leading: 1.65pt, spacing: 4.65pt, justify: true)
      if ok(s("abstract")) { dial([Abstract], size: 11pt, bold: true, fill: blue, below: 4pt, sticky: true); s("abstract") }
    })
    let keys = {
      dial([KEYWORDS], size: 9pt, bold: true, below: 4pt, sticky: true)
      dial(meta.keywords_list.join("; "), size: 9pt)
    }
    block(width: 100%, above: 4pt, below: 8pt, {
      if not ok(s("abstract")) { keys }
      else if meta.keywords_list.len()==0 { abs }
      else { grid(columns: (1fr, 30mm), column-gutter: 3mm, align: left+top, abs, keys) }
    })
  }
  if ok(s("body")) {s("body")}
  let relevant = profile.filter(x => ok(g(x.at(0))) and (named or not x.at(2)))
  if relevant.len() > 0 {
    dial([Declarations], bold: true, fill: blue, above: 7pt, below: 5pt, sticky: true)
    for (key,title,_) in relevant {
      dial(title, bold: true, above: 5pt, below: 3pt, sticky: true)
      g(key)
    }
  }
  if named and ok(s("acknowledgements")) {
    dial([Acknowledgments], bold: true, fill: blue, above: 7pt, below: 4pt, sticky: true)
    s("acknowledgements")
  }
  if ok(s("appendix")) {
    dial([Appendices], bold: true, fill: blue, above: 7pt, below: 4pt, sticky: true)
    s("appendix")
  }
  if ok(s("bibliography")) {
    dial([References], bold: true, fill: blue, above: 7pt, below: 4pt, sticky: true)
    render-bib(s("bibliography"), size: 12pt, leading: 3.85pt, entry-spacing: 6.85pt, hanging-indent: .5in)
  }
}
