#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
  show: oni-academic-defaults
  let blind = meta.is_blind
  let aa = if blind { () } else { meta.authors }
  let s(k) = slots.at(k, default: none)
  let g(k) = meta.at(k, default: "")
  let ok(v) = v not in (none, "", [])
  set document(title: meta.title, author: aa.map(a => a.name))
  set page(paper: "a4", margin: 3cm)
  set text(font: latin-serif, size: 12pt, lang: "en", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 15.6pt, spacing: 15.6pt, justify: true, first-line-indent: (amount: 36pt, all: true))
  let row(v, n: 12pt, a: left, before: 0pt, after: 0pt, keep: false, j: false, lead: 1.8pt) = block(width: 100%, above: before, below: after, sticky: keep, {
    set par(justify: j, first-line-indent: 0pt, spacing: lead, leading: lead)
    align(a, text(size: n, v))
  })
  let label(x)=row(strong(x), before: 12pt, after: 4pt, keep: true)
  row(strong(meta.title), n: 14pt, a: center, after: 4pt, keep: true)
  if ok(g("title_id")) { row(strong(g("title_id")),n: 14pt, a: center, after: 5pt, keep: true) }
  if aa.len() > 0 {
    let unit(u) = if ok(u.at("name_en", default: "")) { u.name_en } else { u.name }
    let affiliations = aa.map(a => a.affiliation_list.map(unit).filter(ok).dedup())
    let shared = affiliations.flatten().dedup()
    let marks(i) = affiliations.at(i).map(n => str(shared.position(x => x == n)+1)).join(",")
    row(strong(aa.enumerate().map(((i, a)) => [#a.name#(if ok(marks(i)) {super(marks(i))})]).join(", ")), a: center, before: 6pt, after: 5pt, keep: true)
    for (i, u) in shared.enumerate() { row([#super(str(i+1)) #emph(u)], n: 10pt, after: 3pt) }
    if ok(g("correspondence")) { row([*Corresponding Author:* #g("correspondence")], n: 10pt, before: 4pt, after: 5pt) }
  }
  if ok(s("abstract")) { label([Abstract]); row(s("abstract"), n: 10pt, j: true) }
  if meta.keywords_list.len() > 0 { row(emph([Keywords: #meta.keywords_list.join(", ")]), n:10pt, before: 4pt) }
  if ok(g("abstract_id")) { label([Abstrak]); row(text(lang:"id",g("abstract_id")), n: 10pt, j: true) }
  if ok(g("keywords_id")) { row(emph([Kata kunci: #g("keywords_id")]), n: 10pt, before: 4pt) }
  set heading(numbering: none)
  show heading: h => if h.level == 1 { label(h.body) } else { row(emph(h.body), before: 8pt, after: 4pt, keep: true) }
  set figure(numbering: "1")
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: image): set block(above: 13pt, below: 13pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: c => context row(strong([#c.supplement #c.counter.display(c.numbering). #c.body]), a: if c.kind==table { left } else { center }, after: 5pt, keep: c.kind==table)
  show table: set table(inset: (x:4pt,y:3pt), stroke:none)
  show table: t => text(size: 10pt,t)
  show table.cell: set align(left + top)
  show table.cell: set par(justify: false, first-line-indent: 0pt, leading: 1.8pt)
  show table.cell.where(y:0): set table.cell(stroke:(top:.5pt,bottom:.5pt))
  if ok(s("body")) { s("body") }
  if ok(s("bibliography")) {
    label([References])
    render-bib(s("bibliography"), size: 12pt, leading: 1.8pt, hanging-indent: 21pt, entry-spacing: 3pt)
  }
  if not blind {
    let d = (("ethics", [Ethical approval]),("conflict", [Conflict of interest]),("funding", [Funding]),("data_availability", [Data availability]))
    if d.any(x => ok(g(x.first()))) or ok(s("acknowledgements")) {
      label([Declaration Statements])
      for (k, x) in d {
        if ok(g(k)) { row([#strong(x): #g(k)], before: 4pt, j: true) }
        if k == "ethics" and ok(s("acknowledgements")) { row([*Acknowledgments:* #s("acknowledgements")], before: 4pt, j: true) }
      }
    }
    if ok(g("contributions")) { label([Author contributions]); row(g("contributions"), j: true) }
  }
  if ok(g("ai_disclosure")) { label([Statement on the use of artificial intelligence]); row(g("ai_disclosure"), j: true) }
  if ok(s("appendix")) { s("appendix") }
}
