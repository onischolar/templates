#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-usage": slots.at("ai-usage-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let m(k, default: "") = {
    let value = meta.at(k, default: default)
    if value == none { default } else { value }
  }
  let s(k) = slots.at(k, default: none)
  let blind = m("is_blind", default: false)
  let authors = if blind { () } else { m("authors", default: ()) }
  let title = m("title")
  let running = m("short_title")
  let short-author = if authors.len() == 0 { "" } else {
    let name = authors.first().at("name", default: "")
    let words = name.split(" ").filter(has)
    let surname = if words.len() > 0 { words.last() } else { "" }
    if authors.len() > 1 { surname + " et al." } else { surname }
  }
  set document(title: title, author: authors.map(a => a.at("name", default: "")))
  set page(paper: "us-letter", margin: (x: 1.25in, y: 1.25in),
    header: context {
      set text(size: 8pt)
      if not has(title) and not has(s("body")) { none } else if counter(page).get().first() == 1 {
        grid(columns: (1fr, auto), [Proceedings of Machine Learning Research], [40th Annual Conference on Learning Theory])
      } else {
        if calc.odd(counter(page).get().first()) and has(running) {
          align(center, smallcaps(running))
        } else if not blind and has(short-author) {
          align(center, smallcaps(short-author))
        }
      }
    },
    footer: context {
      if has(title) or has(s("body")) {
        align(center, counter(page).display("1"))
      }
    })
  set text(font: ("Times New Roman",) + latin-serif, size: 11pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 17pt, all: false), leading: 2.6pt, spacing: 2.6pt, justify: true)
  set heading(numbering: "1.1.")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent: 0pt, justify: false)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(above: 13pt, below: 6pt, sticky: true)
  show heading: set text(weight: "bold", size: 11pt)
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 1): set block(above: 17pt, below: 7pt)
  show heading.where(level: 3): set text(weight: "regular")
  show heading.where(level: 4).or(heading.where(level: 5)).or(heading.where(level: 6)).or(heading.where(level: 7)).or(heading.where(level: 8)).or(heading.where(level: 9)): set heading(numbering: none)
  show heading.where(level: 4): it => strong[#it.body. ]
  show heading.where(level: 5).or(heading.where(level: 6)).or(heading.where(level: 7)).or(heading.where(level: 8)).or(heading.where(level: 9)): it => emph(strong[#it.body. ])
  set footnote.entry(clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(size: 9pt)
  set figure(gap: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, hanging-indent: 40pt, leading: 2.6pt)
  show figure.caption: set align(left)
  show figure: set block(above: 9pt, below: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2.6pt, spacing: 2.6pt)
  if has(title) {
    align(center, text(size: 14.4pt, weight: "bold", title))
    v(13pt)
  }
  if blind and has(title) {
    align(left, strong[author names withheld])
    v(12pt)
    text(size: 10pt, [*Editor:* Under Review for COLT 2027])
    v(15pt)
  } else if authors.len() > 0 {
    for a in authors {
      let name = a.at("name", default: "")
      let email = a.at("email", default: "")
      let groups = a.at("affiliation_list", default: ()).map(u => u.at("name", default: "")).filter(has)
      if groups.len() == 0 and has(a.at("affiliation", default: "")) { groups = (a.affiliation,) }
      set par(first-line-indent: 0pt, justify: false, leading: 2.6pt, spacing: 2pt)
      grid(columns: (1fr, 1fr), align: (left+top, right+top), strong(name), text(size: 10pt, smallcaps(email)))
      if groups.len()>0 { groups.join(linebreak()) }
      v(5.8pt)
    }
    v(13pt)
  }
  if has(s("abstract")) or m("keywords_list", default: ()).len() > 0 {
    block(width: 100%, inset: (x: 20pt), {
      set text(size: 10pt)
      set par(first-line-indent: 0pt, justify: true, leading: 2pt, spacing: 3pt)
      if has(s("abstract")) {
        align(center, text(size: 12pt, weight: "bold", "Abstract"))
        v(3pt)
        s("abstract")
      }
      if m("keywords_list", default: ()).len() > 0 {
        block(above: 4pt, [*Keywords:* #m("keywords_list", default: ()).join(", ")])
      }
    })
  }
  if has(s("body")) { oni-run-in-headings(s("body"),levels:(4,5,6,7,8,9)) }
  if has(s("ethics")) { heading(numbering: none, [Ethics Statement]); s("ethics") }
  if has(s("ai-usage")) { heading(numbering: none, [AI Usage]); s("ai-usage") }
  if not blind and has(s("acknowledgements")) { heading(numbering: none, [Acknowledgments]); s("acknowledgements") }
  if has(s("bibliography")) {
    heading(numbering: none, [References])
    render-bib(s("bibliography"),size:11pt,leading:2.6pt,entry-spacing:5pt,hanging-indent:15pt)
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: (..ns) => if ns.pos().len()==1 {[Appendix #numbering("A",ns.pos().first())]} else {numbering("A.1",..ns.pos())}, supplement: [Appendix])
    oni-run-in-headings(s("appendix"),levels:(4,5,6,7,8,9))
  }
}
