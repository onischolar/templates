#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: (page, last) => if page > 0 {
    block(width: 100%, inset: (bottom: 5pt), align(center, [Table #counter(figure.where(kind: table)).display(), cont.]))
  })
  let get(k, default: "") = {
    let x = meta.at(k, default: default)
    if x in (none, "") { default } else { x }
  }
  let src(k) = slots.at(k, default: [])
  let has(x) = x not in (none, "", [], [ ])
  let present(k) = has(src(k))
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name) }
  let author = names.join(", ")
  let work = get("work_type", default: "dissertation")
  let doctoral = work in ("dissertation", "treatise")
  let kind = if work == "dissertation" { "Dissertation" } else if work == "treatise" { "Treatise" } else if work == "report" { "Report" } else { "Thesis" }
  let degree = get("degree", default: if doctoral { "Doctor of Philosophy" } else { "Master of Science" })
  let abbr = get("degree_abbr")
  let month = get("month", default: "May")
  let year = get("year")
  let rows(k) = if meta.is_blind { () } else { get(k).split("\n").map(str.trim).filter(has) }
  let chairs = rows("supervisors")
  let committee = rows("committee")
  let chair-lines = chairs.enumerate().map(((i, n)) => [#n, #if i == 0 { "Supervisor" } else { "Co-supervisor" }])
  let all-members = chair-lines + committee.map(n => [#n])
  let has-bib = present("bibliography") or slots.at("bib_entries", default: ()).len() > 0
  let substantial = present("body") or present("introduction") or present("abstract") or present("appendix") or has-bib
  let db = if get("line_spacing", default: "double") == "onehalf" { 6pt } else { 12pt }
  let line-height = 12pt + db
  let sg = 1.6pt
  let next() = pagebreak(weak: true)
  let centered(c, gap: 0pt, lead: 12pt) = block(width: 100%, above: 0pt, below: gap, sticky: true, {
    set par(leading: lead, spacing: lead, first-line-indent: 0pt, justify: false)
    align(center, c)
  })
  let tight(c) = {
    set par(leading: sg, spacing: sg, first-line-indent: 0pt, justify: false)
    c
  }
  set document(title: meta.title, author: names, keywords: meta.at("keywords", default: ()))
  set text(font: latin-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: "en", region: "US", fill: black)
  set par(leading: db, spacing: db, first-line-indent: (amount: 36pt, all: true), justify: true)
  set page(paper: "us-letter", margin: 1.25in, numbering: "1", number-align: bottom + center, footer-descent: 0pt, header: none)
  show link: set text(fill: black)

  // The September 2026 rules number the first document leaf 1.
  if not meta.is_blind and meta.at("copyright", default: true) and has(author) {
    page(paper: "us-letter", margin: 1.25in, numbering: "1", number-align: bottom + center, footer-descent: 0pt, {
      v(0.85fr)
      centered([Copyright\ by\ #author#if has(year) { [\ #year] }], lead: 12pt)
      v(1.15fr)
    })
  }
  if not meta.is_blind and (has(author) or all-members.len()>0) and substantial {
    page(paper: "us-letter", margin: 1.25in, numbering: "1", number-align: bottom + center, footer-descent: 0pt, {
      v(6pt)
      centered(if doctoral { [The #kind Committee for #author certifies that this is the approved version of the following #work:] } else { strong([The #kind Committee for #author certifies that this is the approved version of the following #work:]) }, gap: 48pt)
      centered(text(size: 14pt, weight: "bold", meta.title), gap: 48pt, lead: 10pt)
      if all-members.len()>0 {
        grid(columns: (if doctoral { 46% } else { 40% }, 1fr), [], block({
          set par(first-line-indent: 0pt, justify: false, leading: db, spacing: db)
          if doctoral { strong([Committee:]) } else { strong([SUPERVISING COMMITTEE:]) }
          v(2 * db)
          for n in all-members {
            block(width: 100%, below: calc.min(30pt, 120pt / all-members.len()), n)
          }
        }))
      }
    })
  }
  page(paper: "us-letter", margin: 1.25in, numbering: "1", number-align: bottom + center, footer-descent: 0pt, {
    v(7pt)
    centered(text(size: 14pt, weight: "bold", meta.title), gap: if doctoral { 66pt } else { 58pt }, lead: 10pt)
    centered([by], gap: 12pt)
    if has(author) { centered(strong(author), gap: if doctoral { 84pt } else { 72pt }) }
    centered([#strong(kind)\ Presented to the Faculty of\ The University of Texas at Austin\ in Partial Fulfillment\ of the Requirements\ for the Degree of], gap: 36pt)
    centered(strong(degree), gap: 60pt)
    centered([The University of Texas at Austin#if has(year) { [\ #month #year] }])
  })

  let section(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  show heading: it => block(width: 100%, above: db, below: db, sticky: true, {
    set text(size: if it.numbering != none and it.level == 1 { 14pt } else { 12pt }, weight: "bold")
    set par(first-line-indent: 0pt, leading: db, spacing: db)
    align(if it.level == 1 { center } else { left }, it)
  })
  let prelim(k,t) = if present(k) { section(t, listed: false); src(k); next() }
  let toc(x) = {
    set text(size:12pt,weight:"regular")
    set par(leading: sg, spacing: db, first-line-indent:0pt)
    show outline.entry: e => block(above: db, below: db, e)
    x
  }
  let list-page(t, selector) = context {
    if query(selector).len()>0 {
      section(t)
      toc(outline(title: none, target: selector))
      next()
    }
  }

  if substantial {
    if not meta.is_blind {
      prelim("dedication", [Dedication])
      prelim("acknowledgements", [Acknowledgments])
    }
    if present("abstract") {
      section([Abstract], listed: false)
      v(line-height)
      centered(text(size: 14pt, weight: "bold", meta.title), gap: 2 * db, lead: 10pt)
      centered([by], gap: db)
      if has(author) { centered([#author#if has(abbr) { [, #abbr] }], gap: db) }
      centered([The University of Texas at Austin#if has(year) { [, #year] }], gap: db)
      if chairs.len()>0 { centered([SUPERVISOR: #chairs.join(", ")], gap: db) }
      src("abstract")
      next()
    }
    context if query(heading.where(outlined:true)).len()>0 {
      section([Table of Contents], listed:false)
      toc(outline(title:none, target:heading.where(outlined:true), depth:4, indent:18pt))
      next()
    }
    list-page([List of Tables], figure.where(kind:table, outlined:true))
    list-page([List of Figures], figure.where(kind:image, outlined:true))
    if present("illustrations") { section([List of Illustrations]); tight(src("illustrations")); next() }
    if present("nomenclature") { section([Glossary]); tight(src("nomenclature")); next() }
    show quote.where(block:true): set par(leading:sg, spacing:sg, first-line-indent:0pt)
    show footnote.entry: it => {
      set text(size:10pt)
      tight(it)
    }
    set table(align:left+top)
    show table.cell: set par(leading:sg,spacing:sg,first-line-indent:0pt)
    set figure(gap:7pt)
    // Guidelines permit all captions to be either above or below; above ensures the primary caption appears on the initial long-table page.
    show figure.where(kind:table): set figure.caption(position:top)
    show figure.where(kind:image): set figure.caption(position:top)
    show figure.caption: it => block(width:100%,sticky:true,tight(it))
    let seq(c) = if c.has("children") { c.children } else { (c,) }
    let major(x) = x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
    let chapters(x) = {
      for it in seq(x) {
        if major(it) { next() }
        it
      }
    }
    if present("introduction"){
      set heading(numbering:none)
      if not seq(src("introduction")).any(major){section([Introduction])}
      src("introduction")
      next()
    }
    if present("body") {
      counter(heading).update(0)
      set heading(numbering:(..n)=>{
        let ns=n.pos()
        if ns.len()==1 { [Chapter #ns.first():] } else { numbering("1.1",..ns) }
      }, supplement:[Chapter])
      chapters(src("body"))
    }
    if present("appendix") {
      next()
      counter(heading).update(0)
      set heading(numbering:(..n)=>{
        let ns=n.pos()
        if ns.len()==1 { [Appendix #numbering("A",ns.first()):] } else { numbering("A.1",..ns) }
      }, supplement:[Appendix])
      chapters(src("appendix"))
    }
    if has-bib {
      next()
      section([Bibliography])
      render-bib(src("bibliography"),size:12pt,leading:sg,entry-spacing:db,hanging-indent:36pt)
    }
    if not meta.is_blind and present("biography") {
      next()
      section([Vita])
      src("biography")
    }
  }
}
