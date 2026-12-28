#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let alt-plain(c)=if c==none {""} else if c.has("text") {c.text} else if c.func() in ([ ].func(),linebreak,parbreak) {" "} else if c.has("children") {c.children.map(alt-plain).join("")} else if c.has("body") {alt-plain(c.body)} else {""}
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
  let alt-line(body,title)=block(width:100%,above:4pt,align(left,[*Alt text:* #let values=meaningful-alt(body,title); #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(c) = c not in (none, "", [], [ ], ())
  let mode = g("document_mode", d: "manuscript")
  let named = not meta.is_blind and mode in ("manuscript", "complete", "title-page", "cover-letter", "end-matter")
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "GB", top-edge: 0.85em, bottom-edge: -0.15em)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 21pt, below: 15.6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4).or(heading.where(level: 5)).or(heading.where(level: 6)): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  show figure: set block(above: 12pt, below: 12pt)
  set table(align: left + top, inset: (x: 5pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  let section(k, title, fresh: false, level: 1) = {
    if has(s(k)) {
      if fresh { pagebreak(weak: true) }
      if not s(k).at("children", default: (s(k),)).any(el => el.func() == heading and el.at("depth", default: 1) == 1) { heading(level: level, numbering: none, title) }
      s(k)
      parbreak()
    }
  }
  let title-line() = if has(meta.title) {block(width:100%,below:16pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let title-page() = {
    title-line()
    if authors.len() > 0 {
      block(width: 100%, below: 10pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { [, ] }
          a.name
          let marks = units(a).map(u => str(orgs.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
          if has(a.at("orcid", default: "")) { [ (#a.orcid)] }
        }
      })
      for (i, u) in orgs.enumerate() { block(width: 100%, [#super(str(i + 1)) #u]) }
    }
    if named {
      for a in authors.filter(a => a.at("corresponding", default: false)) {
        [*Corresponding author:* #a.name]
        if has(a.at("email", default: "")) { [, #link("mailto:" + a.email, a.email)] }
        parbreak()
      }
      if has(g("correspondence_address")) { [*Address:* #g("correspondence_address")]; parbreak() }
      section("correspondence", [Correspondence])
    }
    if has(g("running_title")) { [*Running title:* #g("running_title")]; parbreak() }
  }
  let print-abstract() = {
    let pairs = (("abstract-background", "Background"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusion"))
    if has(s("abstract")) or pairs.any(p => has(s(p.first())))  {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k, title) in pairs {
        if has(s(k)) { [*#title:* #s(k)]; parbreak() }
      }
    }
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 12pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
  }
  let print-body() = {
    let items = (("discussion-principal", [Statement of principal findings]), ("discussion-limitations", [Strengths and limitations]), ("discussion-context", [Interpretation within the context of the wider literature]), ("discussion-implications", [Implications for policy, practice and research]))
    let subparts(level: 2) = for (k, title) in items { section(k, title, level: level) }
    let body = s("body")
    let is-discuss(el) = el.func() == heading and el.at("body", default: none) in ([Discussion], [DISCUSSION])
    let embedded = has(body) and body.at("children", default: (body,)).any(is-discuss)
    section("introduction", [Introduction])
    section("methods", [Methods])
    section("results", [Results])
    if has(body) {
      if embedded and not has(s("discussion")) {
        let level = none
        let inserted = false
        for el in body.at("children", default: (body,)) {
          if level != none and el.func() == heading and el.depth <= level and not inserted {
            subparts(level: level + 1)
            inserted = true
          }
          el
          if is-discuss(el) and level == none { level = el.depth }
        }
        if level != none and not inserted { subparts(level: level + 1) }
      } else { body }
      parbreak()
    }
    if has(s("discussion")) { section("discussion", [Discussion]); subparts() }
    else if not embedded and items.any(p => has(s(p.first()))) { heading(numbering: none)[Discussion]; subparts() }
    section("conclusions", [Conclusions])
  }
  let print-end() = {
    section("author-contributions", [Contributorship])
    section("ethics", [Ethics and other permissions])
    section("permissions", [Permissions])
    section("acknowledgements", [Acknowledgements])
    section("funding", [Funding])
    section("competing-interests", [Conflict of interests])
    section("data-availability", [Data availability statement])
    section("ai-disclosure", [AI disclosure])
  }
  let refs(header: true, fresh: false) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      if fresh { pagebreak(weak: true) }
      if header { heading(numbering: none)[References] }
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
      else { s("bib_manual") }
    }
  }
  let supplied = ("appendix", "supplementary", "supplementary-references").any(k => has(s(k)))
  let supplement-content() = {
    set heading(numbering: "A.1")
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    show figure.where(kind: image): set figure(supplement: [Supplementary Figure], numbering: "1")
    show figure.where(kind: table): set figure(supplement: [Supplementary Table], numbering: "1")
    section("appendix", [Supplementary material])
    section("supplementary", [Supporting information])
    section("supplementary-references", [Supplementary references])
  }
  let supplement-file() = {
    title-line()
    if supplied { supplement-content() }
    else {
      if has(s("body")) { s("body"); parbreak() }
      section("figures", [Figures])
      section("tables", [Tables])
    }
    refs(header: not has(s("supplementary-references")))
  }
  let cover-file() = if named { title-line(); section("cover-letter", [Cover letter]) }
  let defer-table(f) = context {
    let p = oni-parts(f)
    if p == none { return f }
    let n = f.counter.at(f.location()).first()
    [#metadata((body: p.body, title: p.title, translated: p.translated, note: p.note, number: numbering(f.numbering, n)))<journal-deferred-table>]
    align(left, [Table #numbering(f.numbering, n) follows the main text.])
  }
  let deferred-tables() = context {
    let items = query(<journal-deferred-table>).map(x => x.value)
    for item in items {
      pagebreak(weak: true)
      if item.number != none { block(width: 100%, sticky: true, above: 12pt, below: 5pt, [Table #item.number. #if item.title != none {item.title}]) }
      if item.at("translated", default: none) != none { block(width: 100%, sticky: true, below: 4pt, item.translated) }
      item.body
      if item.note != none { block(width: 100%, above: 5pt, item.note) }
    }
  }
  let collect-image(f) = context {
    let p = oni-parts(f)
    if p == none { return f }
    let n = f.counter.at(f.location()).first()
    [#metadata((body: p.body, number: numbering(f.numbering, n), title: p.title, note: p.note, translated: p.translated))<deferred-graphic>]
    if mode!="figures-file" {block(width:100%,above:8pt,below:8pt,[Figure #numbering(f.numbering,n) follows the main text.])}
  }
  let print-figures() = context {
    let items = query(<deferred-graphic>).map(x => x.value)
    if items.len() > 0 or has(s("figure-legends")) {
      if mode!="figures-file"{pagebreak(weak:true)}
      heading(numbering: none)[Figure legends]
      for item in items {
        [Figure #item.number. #if item.title != none { item.title }]
        parbreak()
        alt-line(item.body,item.title)
        if item.translated != none { item.translated; parbreak() }
        if item.note != none { item.note; parbreak() }
      }
      if has(s("figure-legends")) { s("figure-legends") }
    }
    for item in items {
      pagebreak(weak: true)
      heading(numbering: none)[Figure #item.number]
      item.body
    }
  }
  if mode == "title-page" { title-page() }
  else if mode == "cover-letter" { cover-file() }
  else if mode == "end-matter" {
    if named { title-line(); heading(numbering: none)[End Matter]; print-end() }
  } else if mode == "supplement" { supplement-file() }
  else if mode == "figures-file" {
    {
      show figure.where(kind:image):set figure(alt:"Figure caption follows the main text.")
      show figure.where(kind:image):collect-image
      show selector(text).or(heading,ref,math.equation,footnote,table,list,enum,parbreak):none
      print-body()
      s("figures")
    }
    print-figures()
  }
  else if mode == "graphical-abstract-file" {
    show figure.where(kind: image): set figure(numbering: none)
    section("graphical-abstract", [Graphical abstract])
  } else {
    title-page()
    if has(s("abstract")) or ("abstract-background", "abstract-methods", "abstract-results", "abstract-conclusions").any(k => has(s(k))) {
      pagebreak(weak: true)
      title-line()
    }
    print-abstract()
    {
      show figure.where(kind: table): f => defer-table(f)
      show table: t => [#metadata((body: t, title: none, note: none, number: none))<journal-deferred-table>]
      set figure(alt:"Figure or table follows the main text.")
      show figure.where(kind: image): f => collect-image(f)
      {
        show footnote: f => [#metadata("body-note")<ijqhc-body-note>#f]
        print-body()
      }
      if has(s("figures")) { s("figures") }
      if has(s("tables")) { s("tables") }
    }
    context if query(<ijqhc-body-note>).len() > 0 { [Body footnotes are not accepted by the journal. Their content is retained; incorporate the notes in the manuscript text before submission.] }
    refs(fresh: true)
    deferred-tables()
    print-figures()
    if supplied {
      if mode == "complete" { pagebreak(weak: true); supplement-content() }
      else { [Supplementary files are submitted separately. Choose Export mode → Supplementary material. For independent reference numbering, create a separate supplement manuscript.] }
    }
    if has(s("graphical-abstract")) {
      if mode == "complete" {
        show figure.where(kind: image): set figure(numbering: none)
        section("graphical-abstract", [Graphical abstract], fresh: true)
      }
      else { [Graphical abstract is submitted separately. Choose Export mode → Graphical abstract.] }
    }
    if named and ("author-contributions", "ethics", "permissions", "acknowledgements", "funding", "competing-interests", "data-availability", "ai-disclosure").any(k => has(s(k))) {
      pagebreak(weak: true)
      heading(numbering: none)[End Matter]
      print-end()
    }
    if named and has(s("cover-letter")) { section("cover-letter", [Cover letter], fresh: true) }
  }
}
