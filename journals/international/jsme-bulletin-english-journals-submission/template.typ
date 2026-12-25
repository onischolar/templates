#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let s(k) = slots.at(k, default: none)
  let m(k, default: "") = {
    let x = meta.at(k, default: default)
    if x == none { default } else { x }
  }
  let blind = m("is_blind", default: false)
  let authors = if blind { () } else { m("authors", default: ()) }
  let units = authors.map(a => {
    let us = a.at("affiliation_list", default: ()).map(u => u.at("name", default: "")).filter(has)
    if us.len() > 0 { us } else if has(a.at("affiliation", default: "")) { (a.affiliation,) } else { () }
  })
  let orgs = units.flatten().dedup()
  let mark(i) = range(i + 1).map(_ => "*").join("")
  let journal = m("journal", default: "Mechanical Engineering Journal")
  let running = m("running_title")
  set document(title: m("title"), author: authors.map(a => a.at("name", default: "")))
  set page(paper: "a4", margin: (top: 25mm, bottom: 25mm, left: 20mm, right: 20mm), numbering: none,
    header: context {
      if counter(page).get().first() > 1 and has(running) {
        set text(font: ("Arial Narrow",) + latin-sans, size: 8pt)
        align(left, running)
      }
    },
    footer: context align(right, text(font: ("Arial Narrow",) + latin-sans, size: 9pt, counter(page).display("1"))))
  set text(font: ("Times New Roman",) + latin-serif, size: 10pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 17pt, all: true), leading: 3.5pt, spacing: 3.5pt, justify: true)
  set heading(numbering: (..n) => {
    let ns = n.pos()
    if ns.len() == 1 { numbering("1.", ..ns) } else { numbering("1.1", ..ns) }
  })
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 3.5pt, below: 3.5pt, sticky: true)
  show heading.where(level: 1): set block(above: 13.5pt, below: 16pt)
  set math.equation(supplement: [Eq.], numbering: "(1)")
  set figure(gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Fig.], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [Table])
  set figure.caption(separator: [  ])
  show figure.caption: set text(size: 10pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 3.5pt, justify: true)
  show figure: set block(above: 6pt, below: 6pt)
  show table: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt)
  show footnote.entry: set text(size: 9pt)
  set footnote.entry(clearance: 5pt, gap: 3pt)
  {
    set par(first-line-indent: 0pt, justify: false, leading: 3.5pt, spacing: 3.5pt)
    if has(m("title")) or authors.len() > 0 {
      block(width: 100%, text(font: ("Arial Narrow",) + latin-sans, size: 8pt, [Bulletin of the JSME · #journal]))
    }
    if has(m("title")) {
      v(6pt)
      block(width: 100%, align(center, text(size: 18pt, weight: "bold", { set par(leading: 4pt); m("title") })))
    }
    if authors.len() > 0 {
      v(20pt)
      block(width: 100%, align(center, text(size: 11pt, authors.enumerate().map(((i,a)) => {
        let marks = units.at(i).map(u => mark(orgs.position(x => x == u)))
        [#a.at("name", default: "")#if marks.len() > 0 { marks.join(",") }]
      }).join([, ], last: [ and ]))))
      if orgs.len() > 0 {
        v(6pt)
        {
          set text(font: ("Arial",) + latin-sans, size: 8pt)
          set par(leading: 4pt, spacing: 4pt)
          for (i,u) in orgs.enumerate() {
            block(width: 100%, align(center, [#mark(i) #u]))
            for (j,a) in authors.enumerate() {
              if a.at("corresponding", default: false) and has(a.at("email", default: "")) and units.at(j).len() > 0 and units.at(j).first() == u {
                block(width: 100%, align(center, [E-mail: #a.email]))
              }
            }
          }
        }
      }
      for (i,a) in authors.enumerate() {
        if a.at("corresponding", default: false) and has(a.at("email", default: "")) and units.at(i).len() == 0 {
          block(width: 100%, align(center, text(font: ("Arial",) + latin-sans, size: 8pt, [E-mail: #a.email])))
        }
      }
    }
    if has(running) { block(width: 100%, align(center, text(font: ("Arial",) + latin-sans, size: 8pt, [Running title: #running]))) }
  }
  if has(s("abstract")) {
    v(12pt)
    block(width: 100%, inset: (left: 17pt, right: 17pt), {
      set par(first-line-indent: 0pt, justify: true, leading: 3.5pt, spacing: 3.5pt)
      block(sticky: true, strong([Abstract]))
      s("abstract")
    })
  }
  let kw = m("keywords_list", default: ())
  if kw.len() > 0 {
    v(6pt)
    block(width: 100%, inset: (left: 17pt, right: 17pt), strong(emph([Keywords: #kw.join(", ")])))
  }
  if has(s("body")) { v(6pt); s("body") }
  if not blind and has(s("acknowledgements")) {
    heading(numbering: none, [Acknowledgments])
    s("acknowledgements")
  }
  if has(s("conflict-of-interest")) {
    heading(numbering: none, [Conflicts of interest])
    s("conflict-of-interest")
  }
  if has(s("appendix")) {
    heading(numbering: none, [Appendixes])
    counter(heading).update(0)
    {
      set heading(numbering: "A.1")
      s("appendix")
    }
  }
  if has(s("bibliography")) {
    heading(numbering: none, [References])
    render-bib(s("bibliography"), size: 9.5pt, leading: 4pt, entry-spacing: 4pt, hanging-indent: 22.7pt)
  }
  if has(s("supplementary")) { pagebreak(weak: true); heading(numbering: none, [Supplementary material]); s("supplementary") }
}
