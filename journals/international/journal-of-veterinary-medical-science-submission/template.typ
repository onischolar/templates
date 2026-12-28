#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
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
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  let article = m("article_type", default: "Full paper")
  set document(title: m("title"), author: authors.map(a => a.at("name", default: "")))
  set page(paper: "a4", margin: 25mm, header: none, numbering: none, footer: context align(center, text(size: 11pt, [#counter(page).display("1") / #counter(page).final().first()])))
  set text(font: ("Times New Roman",) + latin-serif, size: 11pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1em, all: true), leading: 16pt, spacing: 16pt, justify: true)
  set par.line(numbering: "1", numbering-scope: "document", number-clearance: 15pt)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 16pt, below: 16pt, sticky: true)
  show heading.where(level: 1): it => upper(it)
  set figure(gap: 7pt)
  show figure.where(kind: image): set figure(supplement: [Fig.], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [Table])
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 11pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 6pt, justify: false)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%)
  show figure.caption: set par.line(numbering: none)
  show figure: set block(above: 16pt, below: 16pt)
  show table: set par.line(numbering: none)
  show table: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par.line(numbering: none)
  set footnote.entry(clearance: 6pt, gap: 3pt)
  {
    set par(first-line-indent: 0pt, leading: 16pt, spacing: 16pt, justify: false)
    if has(m("research_field")) { block(width: 100%, m("research_field")) }
    if has(m("title")) or authors.len() > 0 { block(width: 100%, article) }
    if has(m("title")) { block(width: 100%, m("title")) }
    if authors.len() > 0 {
      block(width: 100%, [Authors' name])
      block(width: 100%, authors.enumerate().map(((i,a)) => {
        let marks = units.at(i).map(u => str(orgs.position(x => x == u) + 1) + ")")
        [#a.at("name", default: "")#if marks.len() > 0 { super(marks.join(",")) }#if a.at("corresponding", default:false) { super("*") }]
      }).join([, ]))
      for (i,u) in orgs.enumerate() {
        block(width: 100%, [#super(str(i+1) + ")") #u])
      }
      if contacts.len() > 0 {
        for a in contacts {
          block(width: 100%, [*Corresponding author:* #a.at("name", default:"")#if has(a.at("email", default:"")) { [; E-mail: #a.email] }])
        }
      }
      if has(m("correspondence_address")) { block(width: 100%, m("correspondence_address")) }
    }
    else if not blind and has(m("correspondence_address")) {
      block(width: 100%, [*Corresponding author:* #m("correspondence_address")])
    }
    if has(m("running_head")) { block(width: 100%, [Running head: #upper(m("running_head"))]) }
  }
  if has(s("abstract")) or m("keywords_list", default: ()).len() > 0 {
    pagebreak(weak: true)
    if has(s("abstract")) {
      heading(numbering: none, [ABSTRACT])
      s("abstract")
    }
    let kw = m("keywords_list", default: ()).sorted()
    if kw.len() > 0 { block(width: 100%, [*KEY WORDS:* #kw.join(", ")]) }
  }
  if has(s("body")) {
    pagebreak(weak: true)
    s("body")
  }
  if has(s("conflict-of-interest")) { heading(numbering: none, [CONFLICT OF INTEREST]); s("conflict-of-interest") }
  if not blind and has(s("acknowledgements")) { heading(numbering: none, [ACKNOWLEDGMENTS]); s("acknowledgements") }
  if has(s("appendix")) {
    heading(numbering: none, [APPENDIX])
    counter(heading).update(0)
    {
      set heading(numbering: "A.1", supplement: [Appendix])
      s("appendix")
    }
  }
  if has(s("bibliography")) {
    pagebreak(weak: true)
    heading(numbering: none, [REFERENCES])
    render-bib(s("bibliography"), size: 11pt, leading: 16pt, entry-spacing: 16pt, hanging-indent: 21pt)
  }
  context {
    let fs = query(figure.where(kind: image)).filter(f => f.caption != none and f.numbering != none)
    if has(s("figure-legends")) or fs.len() > 0 {
      pagebreak(weak: true)
      heading(numbering: none, [FIGURE LEGENDS])
      if has(s("figure-legends")) { s("figure-legends") }
      else {
        for f in fs {
          let c = f.caption
          let n = numbering(f.numbering, ..c.counter.at(f.location()))
          block(width: 100%, link(f.location(), [#c.supplement #n. #c.body]))
        }
      }
    }
  }
  if has(s("tables")) { pagebreak(weak: true); set par.line(numbering: none); s("tables") }
  if has(s("figures")) { pagebreak(weak: true); set par.line(numbering: none); s("figures") }
  if has(s("graphical-abstract")) {
    pagebreak(weak: true)
    heading(numbering: none, [GRAPHICAL ABSTRACT])
    show figure.where(kind: image): set figure(numbering: none)
    s("graphical-abstract")
  }
  if has(s("supplementary")) { pagebreak(weak: true); heading(numbering: none, [SUPPLEMENTARY MATERIAL]); s("supplementary") }
}
