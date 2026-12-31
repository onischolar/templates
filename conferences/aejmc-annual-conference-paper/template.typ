#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let kind = get("paper_type", default: "full")
  let title = if kind == "progress" and has(meta.title) and not meta.title.starts-with("Research in Progress:") {
    "Research in Progress: " + meta.title
  } else { meta.title }
  let short = get("short_title")
  let source = if has(short) { short } else { title }
  let run = source.split(" ").fold((text: "", done: false), (acc, w) => {
    let next = if acc.text == "" { w } else { acc.text + " " + w }
    if acc.done or next.len() > 50 { (text: acc.text, done: true) }
    else { (text: next, done: false) }
  })
  let running = run.text
  let lead = 15.6pt
  set document(title: title, author: authors.map(a => a.name))
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "en")
  set page(paper: "us-letter", margin: 1in, numbering: none, header: context {
    grid(columns: (1fr, auto), align: (left, right), upper(running), counter(page).display("1"))
  })
  set par(first-line-indent: (amount: .5in, all: true), leading: lead, spacing: lead, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level:1).or(heading.where(level:2).or(heading.where(level:3).or(heading.where(level:6).or(heading.where(level:7).or(heading.where(level:8).or(heading.where(level:9))))))): set par(first-line-indent: 0pt, leading: lead, spacing: lead)
  show heading: set block(width: 100%, above: lead, below: lead, sticky: true)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): h => strong([#h.body. ])
  show heading.where(level: 5): h => strong(emph([#h.body. ]))
  show heading.where(level: 6): h => strong(emph([#h.body. ]))
  set figure(gap: 5pt)
  show figure.where(kind: table).or(figure.where(kind: image)): set figure.caption(position: top)
  show figure.caption: c => block(width: 100%, sticky: true, below: 4pt, {
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
    if c.numbering != none { strong([#c.supplement #c.counter.display(c.numbering)]); parbreak() }
    emph(c.body)
  })
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: lead, spacing: lead)
  show figure: set block(above: lead, below: lead)
  show footnote.entry: set text(size: 12pt, top-edge: 12pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: lead, spacing: lead)
  set math.equation(numbering: "(1)")
  if kind in ("student", "moeller") {
    align(right, if kind == "student" { [Student Paper Competition] } else { [Moeller Student Paper Competition] })
  }
  if has(title) { align(center, strong(title)) }
  if named {
    align(center, authors.map(a => a.name).join(", "))
    for a in authors {
      let units = a.affiliation_list.map(u => u.at("name", default: "")).filter(has).dedup()
      if units.len() > 0 { align(center, [#a.name — #units.join("; ")]) }
    }
  }
  if has(slot("abstract")) {
    pagebreak(weak: true)
    align(center, strong[Abstract])
    {
      set par(first-line-indent: 0pt, leading: lead, spacing: lead)
      slot("abstract")
    }
    if meta.keywords_list.len() > 0 { [#emph[Keywords:] #meta.keywords_list.join("; ")] }
  } else if meta.keywords_list.len() > 0 { [#emph[Keywords:] #meta.keywords_list.join("; ")] }
  if has(slot("body")) {
    pagebreak(weak: true)
    oni-run-in-headings(slot("body"))
  }
  if has(slot("ai-declaration")) {
    heading(numbering: none)[Disclosure of AI use]
    slot("ai-declaration")
  }
  if named and has(slot("acknowledgements")) {
    heading(numbering: none)[Acknowledgments]
    slot("acknowledgements")
  }
  if has(slot("bibliography")) {
    pagebreak(weak: true)
    heading(numbering: none)[References]
    render-bib(slot("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
  }
  if has(slot("appendix")) {
    counter(heading).update(0)
    set heading(supplement: [Appendix], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "Appendix " + numbering("A", ns.first()) } else { numbering("A.1", ..ns) }
    })
    let doc = slot("appendix")
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(body, letter) = {
      for k in (image, table) { counter(figure.where(kind: k)).update(0) }
      counter(math.equation).update(0)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: n => letter + str(n))
      set math.equation(numbering: n => "(" + letter + str(n) + ")")
      oni-run-in-headings(body)
    }
    if cuts.len() == 0 {
      pagebreak(weak: true)
      heading(numbering: none)[Appendix A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        pagebreak(weak: true)
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
}
