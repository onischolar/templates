#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai_declaration": slots.at("ai_declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults.with(continued: (none, "(cont.)", "(cont.)"), repeat-caption: true)
  show: oni-figures
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let personal(k) = if meta.is_blind { "" } else { g(k) }
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let doct = g("degree", d: "master") == "doctor"
  let degree = if doct { [DOCTOR OF PHILOSOPHY] } else { [MASTER OF SCIENCE] }
  let fs = 12pt
  let single = 1.8pt
  let lead = 8.7pt
  let pitch = fs + lead
  let fresh() = pagebreak(weak: true)
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  set text(font: ("Times New Roman",) + latin-serif, size: fs, lang: "en", top-edge: fs, bottom-edge: 0pt, fill: black, hyphenate: false)
  set page(paper: "a4", margin: (left: 3.5cm, right: 2.5cm, y: 2.5cm), numbering: none)
  set par(first-line-indent: (amount: 1.27cm, all: true), leading: lead, spacing: lead, justify: true)
  {
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    align(center, {
      v(5 * (fs + single))
      text(size: 18pt, top-edge: 18pt, weight: "bold", upper(meta.title))
      v(1fr)
      set text(size: 14pt, top-edge: 14pt, weight: "bold")
      [A Thesis Submitted to \ The Graduate School of \ İzmir Institute of Technology \ In Partial Fulfilment of the Requirements for the Degree of]
      v(14pt)
      degree
      if has(g("programme")) { v(14pt); [in #g("programme")] }
      v(24pt)
      if has(name) { [by]; linebreak(); name }
      v(.7fr)
      if has(g("date")) { g("date"); linebreak() }
      [İZMİR]
    })
  }
  fresh()
  {
    set par(first-line-indent: 0pt, leading: single, spacing: 8pt, justify: false)
    [We approve the thesis of #name]
    v(12pt)
    strong[Examining Committee Members:]
    if not meta.is_blind {
      if has(s("approval")) { s("approval") }
      else {
        for k in ("examiner1", "examiner2", "examiner3", "examiner4", "examiner5") {
          if has(personal(k)) { block(above: 12pt, personal(k)) }
        }
      }
      v(16pt)
      align(right, personal("defense_date"))
      v(24pt)
      grid(columns: (1fr, 1fr), align: left+top, column-gutter: 12pt, row-gutter: 20pt,
        [#if has(personal("advisor")) { strong(personal("advisor")); linebreak() } Supervisor],
        if has(personal("coadvisor")) { [#strong(personal("coadvisor")) \ Co-Supervisor] } else { [] },
        [#if has(personal("head")) { strong(personal("head")); linebreak() } Head of the Department],
        [#if has(personal("dean")) { strong(personal("dean")); linebreak() } Dean of the Graduate School])
    }
  }
  fresh()
  counter(page).update(3)
  set page(numbering: "i", number-align: bottom+center, footer-descent: 30%)
  let prelim(c, listed: true) = {
    show heading: set text(size: 16pt, top-edge: 16pt, weight: "bold")
    show heading: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    show heading: set block(width: 100%, sticky: true, above: 0pt, below: 18pt)
    show heading: set align(center)
    heading(level: 1, numbering: none, outlined: listed, c)
  }
  let section(c, b, private-section: false) = if has(b) and (not private-section or not meta.is_blind) {
    prelim(c)
    b
    fresh()
  }
  let abs(c, turkish, title, keys) = if has(c) {
    set text(lang: if turkish { "tr" } else { "en" }, region: if turkish { "TR" } else { "US" })
    set par(first-line-indent: 0pt, leading: lead, spacing: lead)
    prelim(if turkish { [ÖZET] } else { [ABSTRACT] })
    if has(title) { block(width: 100%, sticky: true, align(center, text(size: 14pt, top-edge: 14pt, if turkish { upper(title.replace("i", "İ").replace("ı", "I")) } else { upper(title) }))); v(8pt) }
    c
    if has(keys) {
      parbreak()
      [#strong(if turkish { [Anahtar Kelimeler:] } else { [Keywords:] }) #emph(keys)]
    }
    fresh()
  }
  let tr = meta.lang_code == "tr"
  let english = if tr { s("abstract-en") } else { if has(s("abstract")) and has(s("abstract-en")) { [#s("abstract")#parbreak()#s("abstract-en")] } else if has(s("abstract")) { s("abstract") } else { s("abstract-en") } }
  let turkish = if tr { if has(s("abstract")) and has(s("abstract-tr")) { [#s("abstract")#parbreak()#s("abstract-tr")] } else if has(s("abstract")) { s("abstract") } else { s("abstract-tr") } } else { s("abstract-tr") }
  let primary-keys = meta.at("keywords_list", default: ()).join(", ")
  let translated-keys = if has(g("keywords_tr")) { g("keywords_tr") } else { meta.at("keywords_en_list", default: ()).join(", ") }
  abs(english, false, if tr { g("title_en") } else { meta.title }, if tr { translated-keys } else { primary-keys })
  abs(turkish, true, if tr { meta.title } else { g("title_tr") }, if tr { primary-keys } else { translated-keys })
  section([ACKNOWLEDGMENTS], s("acknowledgements"), private-section: true)
  if has(s("dedication")) and not meta.is_blind {
    v(1fr)
    align(right, emph(s("dedication")))
    v(1fr)
    fresh()
  }
  section([PREFACE], s("preface"))
  prelim([TABLE OF CONTENTS], listed: false)
  {
    set par(first-line-indent: 0pt, leading: single, spacing: 6pt, justify: false)
    show outline.entry: e => link(e.element.location(), block(width: 100%, inset: (left: (e.level - 1) * 8mm), above: if e.level == 1 { 6pt } else { 0pt }, below: 2pt, grid(columns: (1fr, auto), column-gutter: 8pt, align: (left+top, right+top), [#e.prefix() #e.body()], e.page())))
    outline(title: none, depth: 4)
  }
  fresh()
  let listing(c, target) = context if query(target).len() > 0 {
    prelim(c)
    set par(first-line-indent: 0pt, leading: single, spacing: 8pt)
    outline(title: none, target: target)
    fresh()
  }
  listing([LIST OF FIGURES], figure.where(kind: image))
  listing([LIST OF TABLES], figure.where(kind: table))
  section([LIST OF SYMBOLS AND ABBREVIATIONS], s("symbols"))
  section([LIST OF ABBREVIATIONS], s("abbreviations"))
  section([ENGLISH–TURKISH DICTIONARY], s("dictionary"))
  let has-main = has(s("body")) or has(s("bibliography")) or has(s("appendix"))
  if has-main { pagebreak(to: "odd", weak: true) }
  counter(page).update(1)
  set page(margin: (inside: 3.5cm, outside: 2.5cm, y: 2.5cm), numbering: "1", number-align: bottom+center)
  counter(heading).update(0)
  set heading(numbering: (..ns) => if ns.pos().len() == 1 { [CHAPTER #ns.pos().first()] } else { numbering("1.1.", ..ns.pos()) }, supplement: [Section])
  show heading.where(level: 1): set heading(supplement: none)
  show heading: set text(size: 14pt, top-edge: 14pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
  show heading: set block(width: 100%, sticky: true, above: 12pt, below: 12pt)
  show heading.where(level: 2): set text(size: 16pt, top-edge: 16pt)
  show heading.where(level: 1): set block(above: 0pt, below: 24pt)
  show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, {
    set text(size: 16pt, top-edge: 16pt, weight: "bold")
    if h.numbering != none { context counter(heading).display(h.numbering); v(24pt) }
    upper(h.body)
  }))
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: image): set figure(supplement: [Figure])
  set figure(numbering: n => [#counter(heading).get().first().#n], gap: 5pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
  show figure: set block(above: 24pt, below: 24pt)
  set table(align: left+top)
  show table.cell: set text(size: 11pt, top-edge: 11pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show footnote.entry: set text(size: 10pt, top-edge: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: single, spacing: single)
  set math.equation(numbering: n => [(#counter(heading).get().first().#n)])
  let reset() = {
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(math.equation).update(0)
  }
  let sections(b) = {
    let out = ()
    let h = none
    let pre = ()
    let rest = ()
    let blank(x) = x in ([], [ ]) or x.func() == parbreak
    for x in b.at("children", default: (b,)) {
      if x.func() == heading and x.fields().at("depth", default: x.fields().at("level", default: 1)) == 1 {
        let last = rest.enumerate().filter(q => not blank(q.last())).last(default: none)
        let markers = if last != none and last.last().func() == (context []).func() { rest.slice(last.first()) } else { () }
        if markers.len() > 0 { rest = rest.slice(0, last.first()) }
        if h != none or rest.any(x => not blank(x)) { out.push((h, pre, rest)) }
        h = x
        pre = markers
        rest = ()
      } else { rest.push(x) }
    }
    if h != none or rest.len() > 0 { out.push((h, pre, rest)) }
    out
  }
  if has(s("body")) {
    for (i, (h, pre, body)) in sections(s("body")).enumerate() {
      if h != none {
        if i > 0 { pagebreak(to: "odd", weak: true) }
        reset()
        pre.join()
        h
      }
      body.join()
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(to: "odd", weak: true)
    prelim([REFERENCES])
    set par(first-line-indent: 0pt, leading: single, spacing: fs + single)
    if has(s("bibliography")) { render-bib(s("bibliography"), size: fs, leading: single, entry-spacing: fs + single, hanging-indent: 1cm) } else { s("bib_manual") }
  }
  if has(s("ai_declaration")) {
    prelim([Declaration of Generative AI and AI-assisted technologies in the writing process])
    s("ai_declaration")
  }
  if has(s("appendix")) {
    pagebreak(to: "odd", weak: true)
    counter(heading).update(0)
    set heading(numbering: (..ns) => if ns.pos().len() == 1 { [APPENDIX #numbering("A", ns.pos().first())] } else { numbering("A.1.", ..ns.pos()) }, supplement: [Appendix])
    show heading.where(level: 1): h => block(width: 100%, sticky: true, align(center, context [#counter(heading).display(h.numbering) #upper(h.body)]))
    set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
    set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
    for (i, (h, pre, body)) in sections(s("appendix")).enumerate() {
      if i > 0 { pagebreak(to: "odd", weak: true) }
      reset()
      pre.join()
      if h == none { heading(level: 1, []) } else { h }
      body.join()
    }
  }
  if has(s("biography")) and not meta.is_blind {
    pagebreak(to: "odd", weak: true)
    set page(numbering: none, footer: [])
    prelim([CURRICULUM VITAE], listed: false)
    s("biography")
  }
  if has(s("publications")) and not meta.is_blind {
    prelim([PUBLICATIONS], listed: false)
    s("publications")
  }
}
