#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("consent", meta.at("anonymous_consent", default: "")), ("competing-interests", meta.at("anonymous_competing_interests", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  show: oni-academic-defaults
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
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
  let mark(n) = str(n + 1)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: top + right)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: "en", region: "GB", top-edge: 0.85em, bottom-edge: -0.15em)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 21pt, below: 15.6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4).or(heading.where(level: 5)).or(heading.where(level: 6)): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [. ])
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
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
      let item = s(k)
      let pieces = item.at("children", default: (item,))
      if not pieces.any(el => el.func() == heading and el.at("depth", default: 1) == 1) { heading(level: level, numbering: none, title) }
      item
      parbreak()
    }
  }
  let title-line() = {
    if has(meta.title) { block(width: 100%, below: 16pt, sticky: true, text(size: 14pt, weight: "bold", meta.title)) }
  }
  let title-page() = {
    title-line()
    if authors.len() > 0 {
      let degrees = str(g("author_degrees")).split(regex(";\\s*"))
      block(width: 100%, below: 10pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { [, ] }
          a.name
          let degree = degrees.at(i, default: "")
          if has(degree) { [, #degree] }
          let marks = units(a).map(u => mark(orgs.position(x => x == u)))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i, u) in orgs.enumerate() { block(width: 100%, [#super(mark(i)) #u]) }
      for a in authors.filter(a=>a.at("corresponding",default:false)) {
        [*Corresponding author:* #a.name#if has(a.at("email",default:"")) {[, #link("mailto:"+a.email,a.email)]}]
        parbreak()
      }
    }
    if named {
      if has(g("correspondence_address")) { [*Address:* #g("correspondence_address")]; parbreak() }
      section("correspondence", [Correspondence])
    }
    if has(g("running_title")) { [*Running title:* #g("running_title")]; parbreak() }
    if named {
      section("funding", [Financial support])
      if has(s("prior-presentation")) { [Previous presentation#footnote(s("prior-presentation"))]; parbreak() }
    }
  }
  let print-abstract() = {
    let pairs = (("abstract-background", "Background"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"))
    if has(s("abstract")) or pairs.any(p => has(s(p.first()))) or has(s("abstract-trial-registration")) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k, title) in pairs { if has(s(k)) { [*#title:* #s(k)]; parbreak() } }
      if has(s("abstract-trial-registration")) { [*Trial registration:* #s("abstract-trial-registration")]; parbreak() }
    }
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 12pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
  }
  let method-notes(level: 2) = {
    section("ethics", [Ethics approval], level: level)
    section("consent", [Informed consent], level: level)
    section("ai-disclosure", [AI disclosure], level: level)
  }
  let print-body() = {
    let body = s("body")
    let method-titles = ([Methods], [METHODS], [Materials and Methods], [Materials and methods], [Material and Methods], [Patients and Methods], [Patients and methods])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in method-titles
    let in-body = has(body) and body.at("children", default: (body,)).any(is-method)
    for (key,label) in (("introduction",[Introduction]), ("methods",[Methods])) {section(key,label)}
    if has(s("methods")) { method-notes() }
    section("results", [Results])
    if has(body) {
      if in-body and not has(s("methods")) {
        let level = none
        let inserted = false
        for el in body.at("children", default: (body,)) {
          if level != none and el.func() == heading and el.depth <= level and not inserted {
            method-notes(level: level + 1)
            inserted = true
          }
          el
          if is-method(el) and level == none { level = el.depth }
        }
        if level != none and not inserted { method-notes(level: level + 1) }
      } else { body }
      parbreak()
    }
    if not has(s("methods")) and not in-body { method-notes(level: 1) }
    for (key,label) in (("discussion",[Discussion]), ("conclusions",[Conclusions])) {section(key,label)}
    if named {
      section("acknowledgements", [Acknowledgements])
      section("author-contributions", [Author contributions])
    }
    for (key,label) in (("competing-interests",[Conflict of interest]), ("data-availability",[Data availability])) {section(key,label)}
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
    for (key,label) in (("appendix",[Supplementary material]), ("supplementary",[Supporting information]), ("supplementary-references",[Supplementary references])) {section(key,label)}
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
  let mark-image(f,source-only:false) = context {
    let p = oni-parts(f)
    if p == none { return [Image supplied separately. Choose Export mode → Full preview to view it.] }
    let n = f.counter.at(f.location()).first()
    pdf.artifact([#metadata((number: numbering(f.numbering, n), title: p.title, note: p.note, translated: p.translated, alt: meaningful-alt(p.body,p.title), body:p.body))<deferred-legend>])
    if not source-only {block(width: 100%, above: 8pt, below: 8pt, align(left, [Figure #numbering(f.numbering, n) is supplied separately. Find its caption in Figure legends. Choose Full preview or Separate figures to view the original.]))}
  }
  let deferred-legends(draw:false) = context {
    let items = query(<deferred-legend>).map(x => x.value)
    if items.len() > 0 or has(s("figure-legends")) or has(s("figures")) {
      if not draw {pagebreak(weak:true)}
      heading(numbering:none,if draw {[Figures]} else {[Figure legends]})
      for (i,item) in items.enumerate() {
        if draw {if i>0 {pagebreak(weak:true)};align(center,item.body)}
        block(width: 100%, above: 8pt, below: 8pt, align(left, {
          [Figure #item.number. #if item.title != none {item.title}]
          parbreak()
          alt-line(item.alt)
          if item.translated != none { parbreak(); item.translated }
          if item.note != none { parbreak(); item.note }
        }))
      }
      if has(s("figure-legends")) { s("figure-legends"); parbreak() }
    }
  }
  let figures-file()={
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,table,figure.where(kind:table)): _=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<alt-hidden-note>])}
      show figure.where(kind:image):set figure(alt:"Artwork collected for the separate figure file.")
      show figure.where(kind:image):f=>mark-image(f,source-only:true)
      pdf.artifact({for k in ("introduction","methods","results","body","discussion","conclusions","figures") {slots.at(k,default:[])}})
    }
    deferred-legends(draw:true)
  }
  show footnote.entry:e=>context if mode!="figures-file" or not query(<alt-hidden-note>).any(m=>m.value==e.note.location()) {e}
  if mode == "title-page" { title-page() }
  else if mode == "cover-letter" { cover-file() }
  else if mode == "supplement" { supplement-file() }
  else if mode == "figures-file" { figures-file() }
  else {
    title-page()
    if has(s("abstract")) or ("abstract-background", "abstract-methods", "abstract-results", "abstract-conclusions", "abstract-trial-registration").any(k => has(s(k))) { pagebreak(weak: true) }
    print-abstract()
    {
      show figure.where(kind: table): set figure(alt: "Table follows the main text.")
      show figure.where(kind: table): f => defer-table(f)
      show table: t => [#metadata((body: t, title: none, note: none, number: none))<journal-deferred-table>]
      show figure.where(kind:image):set figure(alt:"Caption for image supplied separately.") if mode=="manuscript"
      show figure.where(kind:image):f=>if mode=="manuscript" {mark-image(f)} else {f}
      print-body()
      if mode=="manuscript" and has(s("figures")) {s("figures")}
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
