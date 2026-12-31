#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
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
  let contact-units = authors.enumerate().filter(((i,a)) => a.at("corresponding", default: false)).map(((i,a)) => units.at(i)).flatten().dedup()
  let article = m("article_type", default: "Original Article")
  let original = article == "Original Article"
  set document(title: m("title"), author: authors.map(a => a.at("name", default: "")))
  set page(paper: m("paper_size", default: "a4"), margin: 25mm, header: none, numbering: none, footer: context align(center, text(size: 12pt, counter(page).display("1"))))
  set text(font: ("Times New Roman",) + latin-serif, size: 11pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1em, all: true), leading: 18pt, spacing: 18pt, justify: true)
  set par.line(numbering: "1", numbering-scope: "document", number-clearance: 14pt)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 18pt, below: 18pt, sticky: true)
  set figure(gap: 7pt)
  show figure.where(kind: image): set figure(supplement: [Fig.], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [Table])
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 11pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 6pt, justify: false)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%)
  show figure.caption: set par.line(numbering: none)
  show figure: set block(above: 18pt, below: 18pt)
  show table: set par.line(numbering: none)
  show table: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par.line(numbering: none)
  set footnote.entry(clearance: 6pt, gap: 3pt)
  {
    set par(first-line-indent: 0pt, leading: 18pt, spacing: 18pt, justify: false)
    if has(m("title")) or authors.len() > 0 { block(width: 100%, article) }
    if has(m("title")) { v(12pt); block(width: 100%, strong(m("title"))) }
    if authors.len() > 0 {
      v(12pt)
      block(width: 100%, authors.enumerate().map(((i,a)) => {
        let marks = units.at(i).map(u => str(orgs.position(x => x == u) + 1))
        [#a.at("name", default: "")#if marks.len() > 0 { super(marks.join(", ") + ")") }]
      }).join([, ], last: [ and ]))
      if orgs.len() > 0 {
        v(12pt)
        for (i,u) in orgs.enumerate() { block(width: 100%, [#super(str(i+1) + ")") #u]) }
      }
    }
    if has(m("running_head")) {
      v(12pt)
      block(width: 100%, [Running Head])
      block(width: 100%, m("running_head"))
    }
    if has(m("license")) {
      v(12pt)
      block(width: 100%, [Creative Commons license: #m("license")])
    }
    if contacts.len() > 0 {
      v(12pt)
      for a in contacts {
        let info = (
          a.at("name", default: ""),
          if has(m("correspondence_address")) { m("correspondence_address") } else if contact-units.len() > 0 { contact-units.join("; ") } else { none },
          if has(m("fax")) { [Fax: #m("fax")] } else { none },
          if has(m("phone")) { [Tel: #m("phone")] } else { none },
          if has(a.at("email", default: "")) { [Email: #a.email] } else { none },
        ).filter(has)
        block(width: 100%, [*Corresponding author:* #info.join([; ])])
      }
    }
  }
  if has(s("abstract")) or m("keywords_list", default: ()).len() > 0 {
    pagebreak(weak: true)
    if has(s("abstract")) {
      heading(numbering: none, [Abstract])
      s("abstract")
    }
    let kw = m("keywords_list", default: ()).sorted()
    if kw.len() > 0 { block(width: 100%, [*Key words:* #kw.join(", ")]) }
  }
  if has(s("body")) {
    pagebreak(weak: true)
    {
      if original {
        show heading.where(level: 1): it => {
          pagebreak(weak: true)
          it
        }
        s("body")
      } else {
        s("body")
      }
    }
  }
  if has(s("conflict-of-interest")) {
    if original { pagebreak(weak: true) }
    heading(numbering: none, [Conflict of interest])
    s("conflict-of-interest")
  }
  if (not blind and has(s("acknowledgements"))) or has(s("ai-use")) {
    if original { pagebreak(weak: true) }
    heading(numbering: none, [Acknowledgments])
    if not blind and has(s("acknowledgements")) { s("acknowledgements") }
    if has(s("ai-use")) { parbreak(); s("ai-use") }
  }
  if has(s("funding")) {
    heading(numbering: none, [Funding])
    s("funding")
  }
  if has(s("appendix")) {
    heading(numbering: none, [Appendix])
    counter(heading).update(0)
    {
      set heading(numbering: "A.1", supplement: [Appendix])
      s("appendix")
    }
  }
  if has(s("bibliography")) {
    pagebreak(weak: true)
    heading(numbering: none, [References])
    render-bib(s("bibliography"), size: 11pt, leading: 18pt, entry-spacing: 18pt, hanging-indent: 22pt)
  }
  if has(s("tables")) { pagebreak(weak: true); set par.line(numbering: none); s("tables") }
  if has(s("figures")) { pagebreak(weak: true); set par.line(numbering: none); s("figures") }
  if has(s("supplementary")) {
    pagebreak(weak: true)
    heading(numbering: none, [Supplementary Material])
    s("supplementary")
  }
}
