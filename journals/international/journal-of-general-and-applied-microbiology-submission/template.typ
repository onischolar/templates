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
  let article = m("article_type", default: "Full Paper")
  let short = article == "Short Communication"
  let units = authors.map(a => {
    let us = a.at("affiliation_list", default: ()).map(u => u.at("name", default: "")).filter(has)
    if us.len() > 0 { us } else if has(a.at("affiliation", default: "")) { (a.affiliation,) } else { () }
  })
  let orgs = units.flatten().dedup()
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  let contact-units = authors.enumerate().filter(((i,a)) => a.at("corresponding", default: false)).map(((i,a)) => units.at(i)).flatten().dedup()
  set document(title: m("title"), author: authors.map(a => a.at("name", default: "")))
  set page(paper: "a4", margin: (left: 19mm, right: 18mm, top: 28mm, bottom: 36mm), numbering: none, header: none, footer: context align(center, text(size: 11pt, counter(page).display("1"))))
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1em, all: true), leading: 18pt, spacing: 18pt, justify: true)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 18pt, below: 18pt, sticky: true)
  set math.equation(numbering: "(1)")
  set figure(gap: 8pt)
  show figure.where(kind: image): set figure(supplement: [Fig.], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [Table])
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 12pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 18pt, justify: false)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%)
  show figure: set block(above: 18pt, below: 18pt)
  show table: set text(size: 11pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  show footnote.entry: set text(size: 11pt)
  set footnote.entry(clearance: 6pt, gap: 3pt)
  let kws = m("keywords_list", default: ()).sorted()
  let print-keywords() = if kws.len() > 0 {
    block(width: 100%, inset: (left: 1em), [*Keywords:* #kws.join("; ")])
  }
  {
    set par(first-line-indent: 0pt, leading: 18pt, spacing: 18pt, justify: false)
    if has(m("title")) or authors.len() > 0 {
      block(width: 100%, strong(article))
      if has(m("title")) { block(width: 100%, align(center, strong(m("title")))) }
    }
    if authors.len() > 0 {
      block(width: 100%, align(center, authors.enumerate().map(((i,a)) => {
        let marks = units.at(i).map(u => str(orgs.position(x => x == u) + 1))
        [#a.at("name", default: "")#if marks.len() > 0 { super(marks.join(",")) }#if a.at("corresponding", default:false) { super("*") }]
      }).join([, ], last: [ and ])))
      for (i,u) in orgs.enumerate() { block(width: 100%, align(center, [#super(str(i+1)) #u])) }
      let contact-lines = (
        if has(m("correspondence_address")) { m("correspondence_address") } else if contact-units.len() > 0 { contact-units.join("; ") } else { none },
        ..contacts.filter(a => has(a.at("email", default: ""))).map(a => [E-mail (#a.at("name", default: "")): #a.email]),
      ).filter(has)
      if contact-lines.len() > 0 {
        footnote(numbering: _ => "", [*Corresponding author:* #contact-lines.join([; ])])
        counter(footnote).update(0)
      }
    }
    else if not blind and has(m("correspondence_address")) {
      footnote(numbering: _ => "", [*Corresponding author:* #m("correspondence_address")])
      counter(footnote).update(0)
    }
    if short { print-keywords() }
  }
  if has(m("running_head")) or has(s("abstract")) or (not short and kws.len() > 0) {
    pagebreak(weak: true)
    if has(m("running_head")) { block(width: 100%, strong([Running head: #m("running_head")])) }
    if has(s("abstract")) {
      heading(numbering: none, [Summary])
      s("abstract")
    }
    if not short { print-keywords() }
  }
  if has(s("body")) {
    pagebreak(weak: true)
    if has(m("abbreviations")) {
      block(width: 100%, text(size: 11pt, [† Abbreviations: #m("abbreviations")]))
    }
    s("body")
  }
  if (not blind and has(s("acknowledgements"))) or has(s("ai-use")) {
    heading(numbering: none, [Acknowledgments])
    if not blind and has(s("acknowledgements")) { s("acknowledgements") }
    if has(s("ai-use")) { parbreak(); s("ai-use") }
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
    render-bib(s("bibliography"), size: 12pt, leading: 18pt, entry-spacing: 18pt, hanging-indent: 28pt)
  }
  if has(s("tables")) { pagebreak(weak: true); heading(numbering: none, [Tables]); s("tables") }
  context {
    let fs = query(figure.where(kind: image)).filter(f => f.caption != none and f.numbering != none)
    if has(s("figure-legends")) or fs.len() > 0 {
      pagebreak(weak: true)
      heading(numbering: none, [Figure legends])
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
  if has(s("figures")) { pagebreak(weak: true); heading(numbering: none, [Figures]); s("figures") }
  if has(s("supplementary")) { pagebreak(weak: true); heading(numbering: none, [Supplementary material]); s("supplementary") }
}
