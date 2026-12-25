#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind = meta.is_blind
  let aa = if blind { () } else { meta.authors }
  let s(k) = slots.at(k, default: none)
  let ok(v) = v not in (none, "", [])
  set document(title: meta.title, author: aa.map(a => a.name))
  set page(width: 8.5in, height: 14in, margin: 1in)
  set text(font: latin-serif, lang: "en", size: 11pt, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 1.65pt, spacing: 11pt, first-line-indent: (amount: .5cm, all: false))
  let row(v, a: left, n: 11pt, before: 0pt, after: 0pt, keep: false, j: false) = block(width: 100%, above: before, below: after, sticky: keep, {
    set par(justify: j, first-line-indent: 0pt, spacing: 2pt, leading: 1.55pt)
    align(a, text(size: n, v))
  })
  row(strong(meta.title), a: center, n: 16pt, after: 12pt, keep: true)
  if not blind and aa.len() > 0 {
    let display-unit(u) = if ok(u.at("name_en", default: "")) { u.name_en } else { u.name }
    let numbered = aa.map(a => a.affiliation_list.map(display-unit).filter(ok).dedup())
    let units = numbered.flatten().dedup()
    let initial-name(a) = {
      let parts = a.name.split(" ").filter(v => v != "")
      if parts.len() < 2 { a.name } else {
        parts.slice(0,-1).map(v => v.at(0)+".").join(" ") + " " + parts.last()
      }
    }
    let emails = aa.filter(a => ok(a.at("email",default:""))).map(a => [#a.email (#initial-name(a))])
    let names = aa.enumerate().map(((i,a)) => [#a.name#(if units.len()>1 and numbered.at(i).len()>0 { super(numbered.at(i).map(u => str(units.position(x => x == u) + 1)).join(",")) })#(if a.at("corresponding",default:false) { super("*") })]).join(", ")
    row([#names#if emails.len()>0 { footnote(numbering: _ => [],text(font:("Calibri",)+latin-sans,size:9pt,emails.join("; "))) }], a: center, n: 12pt, after: 4pt)
    for (i, u) in units.enumerate() {
      row(if units.len()>1 { [#super(str(i+1))#emph(u)] } else { emph(u) }, a: center, n: 9pt, after: 2pt)
    }
    v(6pt)
  }
  if ok(s("abstract")) or meta.keywords_list.len()>0 {
    // Two-column opening panel; retain the manuscript's single-column main text.
    let left-panel = {
      if ok(s("abstract")) {
        row(strong[A B S T R A C T], n: 9pt, after: 13pt, keep: true)
        set text(size: 10pt)
        set par(justify: true, leading: 1.55pt, first-line-indent: 0pt)
        s("abstract")
      }
    }
    let right-panel = {
      if meta.keywords_list.len()>0 {
        row(strong[ARTICLE INFO], n: 9pt, after: 8pt, keep: true)
        row(emph[Keywords:], n: 9pt, after: 3pt, keep: true)
        set text(size: 9pt)
        set par(justify: false, first-line-indent: 0pt, spacing: 1pt)
        for k in meta.keywords_list { list(marker: [▪], k) }
      }
    }
    block(width: 100%, above: 7pt, below: 17pt,
      grid(columns: (1fr, 1fr), gutter: 14.2pt, align: left + top, left-panel, right-panel)
    )
  }
  set heading(numbering: "1.1.")
  show heading: h => context {
    let numbered = h.numbering != none
    let t = if numbered { [#counter(heading).display(h.numbering) #h.body] } else { h.body }
    row(if h.level==1 { strong(t) } else { emph(t) }, before: 12pt, after: 10pt, keep: true)
  }
  set figure(numbering: "1")
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: image): set block(above: 12pt, below: 12pt)
  show figure.caption: c => context row([#c.supplement #c.counter.display(c.numbering). #c.body], a: center, before: 3pt, after: 4pt, keep: c.kind==table)
  set table(inset: (x:4pt,y:3pt), stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table: set text(size:9pt)
  show table.cell: set align(left+top)
  show table.cell: set par(justify: false, first-line-indent: 0pt)
  show figure.where(kind:table):f=>context {
    if f.placement==none and measure(f.body,width:300pt).height>210pt{
      block(width:100%,breakable:true,{
        if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
        {show block:set block(breakable:true);f.body}
      })
    }else{f}
  }
  if ok(s("body")) { s("body") }
  if not blind and ok(s("acknowledgements")) {
    heading(level: 1, numbering: none)[Acknowledgements]
    s("acknowledgements")
  }
  if ok(s("bibliography")) {
    heading(level: 1, numbering: none)[References]
    render-bib(s("bibliography"), size: 11pt, leading: 1.65pt, hanging-indent: .5in, entry-spacing: 3pt)
  }
  if ok(s("appendix")) { s("appendix") }
}
