#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let has(v) = v not in (none, "", [], [ ], ())
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let mode = g("document_part", d: "main")
  let sect(k, label) = if has(s(k)) {
    heading(numbering: none, label)
    s(k)
  }
  let fields = (
    ("author-contributions", [Author contributions]),
    ("data-availability", [Data availability]),
    ("ai-use", [Use of AI technologies]),
    ("competing-interests", [Competing interests]),
    ("funding", [Funding]),
    ("acknowledgements", [Acknowledgments]),
  )
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "a4", margin: 2.5cm, numbering: "1", number-align: top + right)
  set text(font: ("Times New Roman",) + latin-serif, lang: "en", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1cm, all: true), justify: true, leading: 15.6pt, spacing: 15.6pt)
  set par.line(numbering: "1", numbering-scope: "document", number-margin: left, number-clearance: 5pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(width: 100%, above: 15.6pt, below: 15.6pt, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): h => align(center, h)
  show heading.where(level: 2): set text(style: "italic")
  set figure(gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 12pt)
  show figure.caption: set block(width: 100%, sticky: true)
  set table(align: left + top, inset: 4pt)
  show table: set par.line(numbering: none)
  show table.cell: set text(size: 12pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt)
  show footnote.entry: set par.line(numbering: none)
  show math.equation.where(block: true): set align(left)
  let abstract-block(label, value, words, keylabel, language) = {
    set text(lang: language)
    set par(first-line-indent: 0pt)
    if has(value) { block(width: 100%)[#strong(label) #value] }
    if has(words) { block(width: 100%)[#strong(keylabel) #words] }
  }
  let author-details() = {
    for a in authors {
      block(width: 100%, align(center)[
        #strong(a.name)
        #if a.affiliation_list.len() > 0 { linebreak(); a.affiliation_list.map(u => u.name).filter(has).join("; ") }
        #if has(a.at("orcid", default: "")) { linebreak(); [ORCID: #a.orcid] }
        #if has(a.at("email", default: "")) { linebreak(); a.email }
      ])
    }
  }
  let disclosures() = {
    if named {
      for (key,label) in fields { sect(key,label) }
    } else {
      sect("anonymous-data-availability",[Data availability])
      sect("anonymous-competing-interests",[Competing interests])
      sect("ai-use",[Use of AI technologies])
    }
  }
  let refs() = if has(s("bibliography")) {
    heading(numbering: none)[References]
    render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt)
  }
  // Capture artwork once, retaining image alternatives, caption, translated caption and note.
  let collect-art(body) = {
    show figure: f => context {
      let p = oni-parts(f)
      if f.kind not in (image, table) { f }
      else {
        let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
        pdf.artifact([#metadata((kind: f.kind, body: if p == none { f.body } else { p.body }, title: if p == none { if f.caption == none { none } else { f.caption.body } } else { p.title }, translated: if p == none { none } else { p.translated }, note: if p == none { none } else { p.note }, n: n, numbering: f.numbering, supplement: f.supplement))<pab-deferred-art>])
      }
    }
    show table: t => pdf.artifact([#metadata((kind: table, body: t, title: none, translated: none, note: none, n: none, numbering: none, supplement: [Table]))<pab-deferred-art>])
    body
  }
  let print-art() = context {
    let items = query(<pab-deferred-art>).map(m => m.value)
    for kind in (table, image) {
      for item in items.filter(x => x.kind == kind) {
        let caption = if item.n != none {
          block(width: 100%, above: 8pt, below: 5pt, sticky: item.kind == table)[
            #set par(first-line-indent: 0pt)
            #strong[#item.supplement #numbering(item.numbering, item.n).] #if item.title != none { item.title }
          ]
        }
        if item.kind == table { caption; item.body }
        else { align(center, item.body); caption }
        if item.translated != none { block(width: 100%, item.translated) }
        if item.note != none { block(width: 100%, item.note) }
      }
    }
  }
  if mode == "letter" {
    set par.line(numbering: none)
    heading(numbering: none)[Cover letter]
    block(width: 100%, text(weight: "bold", meta.title))
    if named { author-details() }
    disclosures()
    return
  }
  block(width: 100%, align(center, text(size: 12pt, weight: "bold", meta.title)))
  if named { author-details() }
  abstract-block([Abstract –], s("abstract"), meta.keywords_list.sorted(key: lower).join(", "), [Index terms:], "en")
  if has(g("title_pt")) {
    block(width: 100%, align(center, text(lang: "pt", size: 12pt, weight: "bold", g("title_pt"))))
  }
  abstract-block([Resumo –], s("abstract-pt"), g("keywords_pt"), [Termos para indexação:], "pt")
  collect-art({
    s("body")
    if has(s("appendix")) {
      counter(heading).update(0)
      {
        set heading(numbering: "A.1", supplement: [Appendix])
        s("appendix")
      }
    }
    if has(s("tables")) { s("tables") }
    if has(s("figures")) { s("figures") }
  })
  if mode == "complete" { disclosures() }
  else if (named and fields.any(((key, label)) => has(s(key)))) or has(s("ai-use")) or has(s("anonymous-data-availability")) or has(s("anonymous-competing-interests")) {
    block(width: 100%, text(style: "italic")[The submission disclosures are provided in the separate Cover letter export.])
  }
  refs()
  print-art()
}
