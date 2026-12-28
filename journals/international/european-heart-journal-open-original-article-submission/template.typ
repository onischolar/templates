#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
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
  let s(k) = slots.at(if (meta.is_blind) and k in ("competing-interests", "consent", "data-availability", "ethics") { "anonymous-" + k } else { k }, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(c) = c not in (none, "", [], [ ], ())
  let mode = g("document_mode", d: "manuscript")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "GB", top-edge: 0.85em, bottom-edge: -0.15em, hyphenate: false)
  set par(first-line-indent: 1.25cm, justify: false, leading: 15.6pt, spacing: 15.6pt)
  set par.line(numbering: n => text(size: 8pt, str(n)), numbering-scope: "page", number-margin: left) if g("line_numbers", d: true) and mode not in ("graphical-abstract-file", "figures-file")
  show table: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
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
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  show figure: set block(above: 12pt, below: 12pt)
  set table(align: center + top, inset: (x: 5pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
  set math.equation(numbering: "(1)")
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  let body-numbering(..ns) = numbering("1.1", ..ns.pos()) + if ns.pos().len() == 1 { "." } else { "" }
  let section(k, title, fresh: false, level: 1, numbered: false) = {
    if has(s(k)) {
      if fresh { pagebreak(weak: true) }
      let item = s(k)
      if not item.at("children",default:(item,)).any(el => el.func() == heading and el.at("depth", default: 1) == 1) { heading(level: level, numbering: if numbered { body-numbering } else { none }, title) }
      item
      parbreak()
    }
  }
  let title-line() = if has(meta.title) { block(width: 100%, below: 16pt, sticky: true, text(size: 14pt, weight: "bold", meta.title)) }
  let title-page() = {
    title-line()
    if authors.len() > 0 {
      block(width:100%,below:10pt,authors.map(a=>{
        let marks=units(a).map(u=>str(orgs.position(x=>x==u)+1))
        [#a.name#if marks.len()>0 {super(marks.join(","))}]
      }).join([, ]))
      for (i, u) in orgs.enumerate() { block(width: 100%, [#super(str(i + 1)) #u]) }
      for a in authors.filter(a=>a.at("corresponding",default:false)) {
        [*Corresponding author:* #a.name#if has(a.at("email",default:"")) {[, #link("mailto:"+a.email,a.email)]}]
        parbreak()
      }
    }
    if named {
      for (key,label) in (("study_institution",[Study institution]),("correspondence_address",[Address])) {if has(g(key)) {[*#label:* #g(key)];parbreak()}}
      if has(s("correspondence")) { s("correspondence"); parbreak() }
    }
    if has(g("word_count")) { [*Word count:* #g("word_count")]; parbreak() }
  }
  let print-abstract() = {
    let pairs = ((s("abstract-objectives"), "Aims"), (if has(s("abstract-methods")) or has(s("abstract-results")) { [#s("abstract-methods") #s("abstract-results")] } else { none }, "Methods and results"), (s("abstract-conclusions"), "Conclusion"), (s("abstract-trial-registration"), "Trial registration number"))
    if has(s("abstract")) or pairs.any(p => has(p.first())) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (content, title) in pairs { if has(content) { [*#title:* #content]; parbreak() } }
    }
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 12pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
    if mode != "abstract-file" { section("plain-language-summary", [Lay summary]) }
  }
  let method-notes(level: 2) = {
      section("ethics", [Ethics approval], level: level, numbered: true)
      section("ai-disclosure", [Declaration of AI use], level: level, numbered: true)
  }
  let print-body() = {
    set heading(numbering: body-numbering)
    counter(heading).update(0)
    let body = s("body")
    let method-titles = ([Methods], [METHODS], [Material and Methods], [Material and methods], [Materials and Methods], [Materials and methods], [Patients and methods])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in method-titles
    section("introduction", [Introduction], numbered: true)
    section("methods", [Methods], numbered: true)
    if has(s("methods")) { method-notes() }
    section("results", [Results], numbered: true)
    if has(body) {
      if body.at("children", default: (body,)).any(is-method) and not has(s("methods")) {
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
    if not has(s("methods")) and not (has(body) and body.at("children", default: (body,)).any(is-method)) { method-notes(level: 1) }
    section("discussion", [Discussion], numbered: true)
    section("conclusions", [Conclusions], numbered: true)
    set heading(numbering: none)
    for (key,label) in (("translational-perspective",[Translational Perspective]), ("permissions",[Permissions])) {section(key,label)}
    if named { section("funding", [Funding]) }
    for (key,label) in (("competing-interests",[Disclosure statement]), ("data-availability",[Data availability])) {section(key,label)}
    if named { section("author-contributions", [Author contributions]); section("acknowledgements", [Acknowledgements]) }
    section("consent", [Consent])
  }
  let refs(fresh:false, header:true)=if has(s("bibliography")) or has(s("bib_manual")) {
    if fresh { pagebreak(weak: true) }
    if header { heading(numbering: none)[References] }
    if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
    else { s("bib_manual") }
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
      item.body
      if item.note != none { block(width: 100%, above: 5pt, item.note) }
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
  let mark-image(f,source-only:false,graphical:false) = context {
    let p = oni-parts(f)
    if p == none { return [Image supplied separately. Choose Export mode → Full preview to view it.] }
    let n = f.counter.at(f.location()).first()
    pdf.artifact([#metadata((number: if graphical {[Graphical abstract]}else{[Figure #numbering(f.numbering,n).]}, title: p.title, note: p.note, translated: p.translated, alt: meaningful-alt(p.body,p.title), body:p.body))<deferred-legend>])
    if not source-only {block(width: 100%, above: 8pt, below: 8pt, align(left, [Figure #numbering(f.numbering, n) is supplied separately. Find its caption in Figure legends. Choose Full preview or Separate figures to view the original.]))}
  }
  let deferred-legends(draw:false) = context {
    let items = query(<deferred-legend>).map(x => x.value)
    if items.len() > 0 or has(s("figure-legends")) or has(s("figures")) {
      if not draw {pagebreak(weak:true)}
      heading(numbering:none,if draw {[Figures]} else {[Legends]})
      for (i,item) in items.enumerate() {
        if draw and i>0 {pagebreak(weak:true)}
        if draw {align(center,item.body)}
        block(width: 100%, above: 8pt, below: 8pt, align(left, {
          [#item.number #if item.title != none {item.title}]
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
  if mode == "cover-letter" {
    if named {for (key,label) in (("cover-letter",[Cover letter]),("ai-disclosure",[AI disclosure])) {section(key,label)}}
  } else if mode == "supplement" {
    title-line()
    if supplied { supplement-content() }
    else {
      if has(s("body")) {s("body");parbreak()}
      for (key,label) in (("tables",[Tables]),("figures",[Figures])) {section(key,label)}
    }
    refs(header: not has(s("supplementary-references")))
  } else if mode == "figures-file" {
    figures-file()
  } else if mode == "biography-file" {
    if named { section("author-biography", [Lead author biography]) }
  } else if mode == "abstract-file" {
    print-abstract()
  } else if mode == "graphical-abstract-file" {
    set page(width: 180mm, height: 110mm, margin: 0pt, numbering: none)
    set text(font: ("Gill Sans",) + latin-sans, size: 11pt)
    set par(first-line-indent: 0pt)
    show figure.where(kind:image):f=>f.body
    if has(s("graphical-abstract")) { s("graphical-abstract") }
  } else {
    title-page()
    if ("abstract", "abstract-objectives", "abstract-methods", "abstract-results", "abstract-conclusions", "abstract-trial-registration", "translational-perspective").any(k => has(s(k))) or has(s("plain-language-summary")) or meta.keywords_list.len() > 0 {
      pagebreak(weak: true)
      print-abstract()
    }
    if ("body", "introduction", "methods", "results", "discussion", "conclusions", "acknowledgements", "funding", "ethics", "competing-interests", "data-availability", "author-contributions", "ai-disclosure", "permissions", "consent", "tables", "figures").any(k => has(s(k))) {
      parbreak()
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
    if mode == "manuscript" {
      show figure.where(kind:image):f=>mark-image(f,source-only:true,graphical:true)
      s("graphical-abstract")
      deferred-legends()
      deferred-tables()
      if has(s("graphical-abstract")) { block(width: 100%, above: 8pt, [The graphical abstract image is submitted separately from the Graphical abstract export; its legend and Alt text are in Legends.]) }
      if supplied { block(width: 100%, above: 10pt, [Supporting information is submitted separately. Choose Export mode → Supplementary material. For an independently numbered reference list, create a separate supplement manuscript.]) }
    } else {
      section("figure-legends", [Legends], fresh: true)
      deferred-tables()
      section("figures", [Figures], fresh: true)
      if supplied { pagebreak(weak: true); supplement-content() }
      show figure.where(kind: image): set figure(numbering: none)
      section("graphical-abstract", [Graphical abstract], fresh: true)
    }
    if named and mode == "complete" { section("author-biography", [Lead author biography], fresh: true) }
    if named and mode == "manuscript" and has(s("author-biography")) { [Lead author biography is submitted separately. Choose Export mode → Lead author biography.] }
    if named and mode=="complete" {section("cover-letter",[Cover letter],fresh:true)}
    if named and (has(s("cover-letter")) or has(s("ai-disclosure"))) and mode == "manuscript" { [Cover letter is submitted separately. Choose Export mode → Cover letter.] }
  }
}
