#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { ("ai-disclosure","ethics","consent","data-availability").fold(slots, (out, key) => out + ((key): slots.at(key + "-blind", default: none))) } else { slots }
  show: oni-academic-defaults
  let alt-plain(c)=if c==none {""} else if c.has("text") {c.text} else if c.func() in ([ ].func(),linebreak,parbreak) {" "} else if c.has("children") {c.children.map(alt-plain).join("")} else if c.has("body") {alt-plain(c.body)} else {""}
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
  let alt-line(body,title)=block(width:100%,above:4pt,align(left,[*Alt text:* #let values=meaningful-alt(body,title); #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    p.body
    p.captions
    alt-line(p.body,p.title)
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(c) = c not in (none, "", [], [ ], ())
  let mode = g("document_mode", d: "manuscript")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "GB", top-edge: 0.85em, bottom-edge: 0.15em)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 21pt, below: 15.6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4).or(heading.where(level: 5)).or(heading.where(level: 6)): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure(supplement: [Table], numbering: "I")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: [. ])
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  show figure: set block(above: 12pt, below: 12pt)
  set table(align: left + top, inset: (x: 5pt, y: 5pt))
  show table.cell: set footnote(numbering: "a")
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
      let designations = str(g("author_designations")).split(regex(";\\s*"))
      block(width: 100%, below: 10pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { [, ] }
          a.name
          let designation = designations.at(i, default: "")
          if has(designation) { [, #designation] }
          let marks = units(a).map(u => str(orgs.position(x => x == u)+1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i, u) in orgs.enumerate() { block(width: 100%, [#super(str(i+1)) #u]) }
      for a in authors.filter(a => a.at("corresponding", default: false)) {
        [*Corresponding author:* #a.name]
        if has(a.at("email", default: "")) { [, #link("mailto:" + a.email, a.email)] }
        parbreak()
      }
    }
    if named {
      if has(g("correspondence_address")) { [*Address:* #g("correspondence_address")]; parbreak() }
      section("correspondence", [Correspondence])
    }
  }
  let print-abstract() = {
    let pairs = (("abstract-background", "Background"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"))
    if has(s("abstract")) or pairs.any(p => has(s(p.first()))) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k, title) in pairs { if has(s(k)) { [*#title:* #s(k)]; parbreak() } }
    }
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 12pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
  }
  let discussion-notes(level: 2) = {
    section("main-finding", [Main finding of this study], level: level)
    section("already-known", [What is already known on this topic], level: level)
    section("study-addition", [What this study adds], level: level)
    section("limitations", [Limitations of this study], level: level)
  }
  let print-body() = {
    let body = s("body")
    let is-discussion(el) = el.func() == heading and el.at("body", default: none) in ([Discussion], [DISCUSSION])
    let in-body = has(body) and body.at("children", default: (body,)).any(is-discussion)
    section("introduction", [Introduction])
    section("methods", [Methods])
    section("results", [Results])
    if has(body) {
      if in-body and not has(s("discussion")) {
        let level = none
        let inserted = false
        for el in body.at("children", default: (body,)) {
          if level != none and el.func() == heading and el.depth <= level and not inserted {
            discussion-notes(level: level + 1)
            inserted = true
          }
          el
          if is-discussion(el) and level == none { level = el.depth }
        }
        if level != none and not inserted { discussion-notes(level: level + 1) }
      } else { body }
      parbreak()
    }
    section("discussion", [Discussion])
    if has(s("discussion")) or not in-body {
      if not has(s("discussion")) and ("main-finding", "already-known", "study-addition", "limitations").any(k => has(s(k))) { heading(numbering: none)[Discussion] }
      discussion-notes()
    }
    section("conclusions", [Conclusions])
    if named {
      section("acknowledgements", [Acknowledgements])
      section("author-contributions", [Author contributions])
    }
    section(if named{"competing-interests"}else{"anonymous-competing-interests"}, [Conflict of interest])
    if named { section("funding", [Funding]) }
    section("data-availability", [Data availability])
    section("ethics", [Ethics approval])
    section("consent", [Informed consent])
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
      {
        set footnote(numbering: "a")
        counter(footnote).update(0)
        item.body
      }
      if item.note != none { block(width: 100%, above: 5pt, item.note) }
    }
  }
  let mark-image(f) = context {
    let p = oni-parts(f)
    if p == none { return [Image supplied separately. Choose Export mode → Full preview to view it.] }
    let n = f.counter.at(f.location()).first()
    [#metadata((number: numbering(f.numbering, n), title: p.title, note: p.note, translated: p.translated, body: p.body))<deferred-legend>]
    if mode!="figures-file" {block(width:100%,above:8pt,below:8pt,align(left,[Figure #numbering(f.numbering,n) is supplied separately. Select Export mode → Separate figures.]))}
  }
  let deferred-legends() = context {
    let items = query(<deferred-legend>).map(x => x.value)
    if items.len() > 0 or has(s("figure-legends")) or has(s("figures")) {
      pagebreak(weak: true)
      heading(numbering: none)[Figure legends]
      for item in items {
        block(width: 100%, above: 8pt, below: 8pt, align(left, {
          [Fig. #item.number. #if item.title != none {item.title}]
          if item.translated != none { parbreak(); item.translated }
          alt-line(item.body,item.title)
          if item.note != none { parbreak(); item.note }
        }))
      }
      if has(s("figure-legends")) { s("figure-legends"); parbreak() }
    }
  }
  if mode == "title-page" { title-page() }
  else if mode == "cover-letter" { if named {title-line();section("cover-letter",[Cover letter])} }
  else if mode == "supplement" { supplement-file() }
  else if mode == "figures-file" {
    {
      show figure.where(kind:image):set figure(alt:"Figure caption follows the main text.")
      show figure.where(kind:image):mark-image
      show selector(text).or(heading,ref,math.equation,footnote,table,list,enum,parbreak):none
      print-body()
    }
    context{for item in query(<deferred-legend>).map(m=>m.value){item.body;block([Figure #item.number. #item.title]);alt-line(item.body,item.title);if item.note!=none{item.note}}}
    section("figures",[Figures])
  }
  else {
    title-page()
    if has(s("abstract")) or ("abstract-background", "abstract-methods", "abstract-results", "abstract-conclusions").any(k => has(s(k))) or meta.keywords_list.len() > 0 { pagebreak(weak: true) }
    print-abstract()
    if has(s("abstract")) or ("abstract-background", "abstract-methods", "abstract-results", "abstract-conclusions").any(k => has(s(k))) or meta.keywords_list.len() > 0 { pagebreak(weak: true) }
    {
      set figure(alt:"Figure or table follows the main text.")
      show figure.where(kind: table): f => defer-table(f)
      show table: t => [#metadata((body: t, title: none, note: none, number: none))<journal-deferred-table>]
      if mode == "manuscript" {
      show figure.where(kind:image):mark-image
        print-body()
        s("figures")
      } else {print-body()}
      if has(s("tables")) { s("tables") }
    }
    refs(fresh: true)
    deferred-tables()
    if mode == "manuscript" { deferred-legends() }
    else { section("figure-legends", [Figure legends], fresh: true); section("figures", [Figures], fresh: true) }
    if supplied {
      if mode == "complete" { pagebreak(weak: true); supplement-content() }
      else { [Supporting information is submitted separately. Choose Export mode → Supplementary material. For independently numbered references, create a new supplement manuscript.] }
    }
    if named and has(s("cover-letter")) {
      if mode == "complete" { section("cover-letter", [Cover letter], fresh: true) }
      else { [Cover letter is submitted separately. Choose Export mode → Cover letter.] }
    }
  }
}
