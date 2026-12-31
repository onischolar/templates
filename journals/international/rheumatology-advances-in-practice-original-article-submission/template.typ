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
  let s(k) = slots.at(if meta.is_blind and k=="ai-disclosure" {"ai-disclosure-blind"} else if (meta.is_blind) and k in ("competing-interests", "consent", "data-availability", "ethics",) {k+"-blind"} else {k}, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(c) = c not in (none, "", [], [ ], ())
  let mode = g("document_mode", d: "manuscript")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  let mark(n) = str(n + 1)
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
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [. ])
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  show figure: set block(above: 12pt, below: 12pt)
  set table(align: left + top, inset: (x: 5pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  let section(k, title, fresh:false, level:1)=if has(s(k)) {
    if fresh { pagebreak(weak: true) }
    let item = s(k)
    let pieces = item.at("children", default: (item,))
    if not pieces.any(el => el.func() == heading and el.at("depth", default: 1) == 1) { heading(level: level, numbering: none, title) }
    item
    parbreak()
  }
  let title-line() = {
    if has(meta.title) { block(width: 100%, below: 16pt, sticky: true, text(size: 14pt, weight: "bold", meta.title)) }
  }
  let title-page() = {
    title-line()
    if authors.len() > 0 {
      block(width: 100%, below: 10pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { [, ] }
          a.name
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
      if has(s("correspondence")) { s("correspondence"); parbreak() }
      for (key,label) in (("correspondence_phone",[Telephone:]),("author_orcids",[ORCID:])) {if has(g(key)) { [#strong(label) #g(key)];parbreak() }}
    }
  }
  let print-abstract() = {
    let pairs = (("abstract-objectives", "Objectives"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusion"), ("abstract-trial-registration", "Trial registration"), ("abstract-data-identifier", "Data set identifier"))
    if has(s("abstract")) or pairs.any(p => has(s(p.first()))) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k, title) in pairs { if has(s(k)) { [*#title:* #s(k)]; parbreak() } }
    }
    if has(s("plain-language-summary")) {
      heading(numbering: none)[Lay summary]
      section("plain-language-summary", [What does this mean for patients?], level: 2)
    }
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 12pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
    section("key-messages", [Key messages])
  }
  let method-notes(level: 2) = {
      section("ethics", [Ethics approval], level: level)
      section("consent", [Consent statement], level: level)
      section("patient-involvement", [Patient and public involvement], level: level)
      section("ai-disclosure", [Declaration of AI use], level: level)
  }
  let print-body() = {
    let body = s("body")
    let method-titles = ([Methods], [Materials and Methods], [Materials and methods], [Patients and methods])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in method-titles
    let in-body = has(body) and body.at("children", default: (body,)).any(is-method)
    for (key,label) in (("introduction",[Introduction]), ("methods",[Methods])) {section(key,label)}
    if has(s("methods")) { method-notes() }
    section("results", [Results])
    if has(body) {
      if in-body and not has(s("methods")) {
        let after-methods = false
        for el in body.at("children", default: (body,)) {
          if after-methods and el.func() == heading and el.at("depth", default: 1) == 1 { method-notes(); after-methods = false }
          el
          if is-method(el) { after-methods = true }
        }
        if after-methods { method-notes() }
      } else { body }
      parbreak()
    }
    if not has(s("methods")) and not in-body { method-notes(level: 1) }
    for (key,label) in (("discussion",[Discussion]), ("conclusions",[Conclusions]), ("permissions",[Permissions])) {section(key,label)}
    if named { section("funding", [Funding]) }
    for (key,label) in (("competing-interests",[Disclosure statement]), ("data-availability",[Data availability])) {section(key,label)}
    if named { section("author-contributions", [Author contributions]); section("acknowledgements", [Acknowledgements]) }
  }
  let refs(fresh:false, header:true)=if has(s("bibliography")) or has(s("bib_manual")) {
    if fresh { pagebreak(weak: true) }
    if header { heading(numbering: none)[References] }
    if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
    else { s("bib_manual") }
  }
  let defer-table(f, source-only: false) = context {
    let p = oni-parts(f)
    if p == none and not source-only { return f }
    let n = if f.numbering==none {none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let item=(body:if p==none {f.body}else{p.body}, title:if p!=none {p.title}else if f.caption!=none {f.caption.body}, translated:if p!=none {p.translated}, note:if p!=none {p.note}, number:n)
    if source-only {pdf.artifact([#metadata(item)<journal-deferred-table>])} else {
      [#metadata(item)<journal-deferred-table>]
      align(left, [Table #n follows the main text.])
    }
  }
  let deferred-tables() = context {
    let items = query(<journal-deferred-table>).map(x => x.value)
    for (i,item) in items.enumerate() {
      if i>0 or mode!="tables-file" {pagebreak(weak:true)}
      if item.number != none { block(width: 100%, sticky: true, above: 12pt, below: 5pt, [Table #item.number. #if item.title != none {item.title}]) }
      if item.at("translated", default: none) != none { block(width: 100%, sticky: true, below: 4pt, item.translated) }
      item.body
      if item.note != none { block(width: 100%, above: 5pt, item.note) }
    }
  }
  let supplied = ("appendix", "supplementary", "supplementary-references").any(k => has(s(k)))
  let supplement-content() = {
    set heading(numbering: "A.1")
    for target in (heading,figure.where(kind:image),figure.where(kind:table)) {counter(target).update(0)}
    show figure.where(kind: image): set figure(supplement: [Supplementary Figure], numbering: "S1")
    show figure.where(kind: table): set figure(supplement: [Supplementary Table], numbering: "S1")
    for (key,label) in (("appendix",[Supplementary material]), ("supplementary",[Supporting information]), ("supplementary-references",[Supplementary references])) {section(key,label)}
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
  let figures-file(kind: image)={
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak): _=>[]
      show table:t=>if kind==table {pdf.artifact([#metadata((body:t,title:none,note:none,number:none))<journal-deferred-table>])}
      show figure.where(kind:table):f=>if kind==table {defer-table(f,source-only:true)}
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<alt-hidden-note>])}
      show figure.where(kind:image):set figure(alt:"Artwork collected for the separate figure file.")
      show figure.where(kind:image):f=>if kind==image {mark-image(f,source-only:true)}
      pdf.artifact({for k in ("introduction","methods","results","body","discussion","conclusions",if kind==table {"tables"} else {"figures"}) {slots.at(k,default:[])}})
    }
    if kind==table {deferred-tables()}else{deferred-legends(draw:true)}
  }
  show footnote.entry:e=>context if mode not in ("figures-file","tables-file") or not query(<alt-hidden-note>).any(m=>m.value==e.note.location()) {e}
  if mode == "supplement" {
    title-line()
    if supplied { supplement-content() }
    else {
      if has(s("body")) {s("body");parbreak()}
      for (key,label) in (("tables",[Tables]),("figures",[Figures])) {section(key,label)}
    }
    refs(header: not has(s("supplementary-references")))
  } else if mode == "figures-file" {
    figures-file()
  } else if mode == "tables-file" {
    figures-file(kind:table)
  } else if mode == "graphical-abstract-file" {
    set page(paper: "a4", flipped: true, margin: 0.5in, numbering: none)
    show figure.where(kind: image): set figure(numbering: none)
    section("graphical-abstract", [Graphical abstract])
  } else {
    title-page()
    if ("abstract", "abstract-objectives", "abstract-methods", "abstract-results", "abstract-conclusions", "abstract-trial-registration", "abstract-data-identifier", "key-messages").any(k => has(s(k))) or has(s("plain-language-summary")) or meta.keywords_list.len() > 0 {
      pagebreak(weak: true)
      print-abstract()
    }
    if ("body", "introduction", "methods", "results", "discussion", "conclusions", "acknowledgements", "funding", "ethics", "competing-interests", "data-availability", "author-contributions", "ai-disclosure", "permissions", "consent", "tables", "patient-involvement", "figures").any(k => has(s(k))) {
      parbreak()
      if mode == "manuscript" {
        show figure.where(kind: image): set figure(alt: "Caption for image supplied separately.")
        show figure.where(kind: image): f => mark-image(f)
        show figure.where(kind: table): set figure(alt: "Table follows the main text.")
        show figure.where(kind: table): f => defer-table(f)
        show table: t => [#metadata((body: t, title: none, note: none, number: none))<journal-deferred-table>]
        print-body()
        if has(s("figures")) { s("figures") }
        if has(s("tables")) { s("tables") }
      } else {
        show figure.where(kind: table): set figure(alt: "Table follows the main text.")
        show figure.where(kind: table): f => defer-table(f)
        show table: t => [#metadata((body: t, title: none, note: none, number: none))<journal-deferred-table>]
        print-body()
        if has(s("tables")) { s("tables") }
      }
    }
    refs(fresh: true)
    if mode == "manuscript" {
      deferred-legends()
      deferred-tables()
      if (has(s("graphical-abstract")) ) { block(width: 100%, above: 8pt, [Graphical abstract is submitted separately. Choose Export mode → Graphical abstract.]) }
      if supplied { block(width: 100%, above: 10pt, [Supporting information is submitted separately. Choose Export mode → Supplementary material. For an independently numbered reference list, create a separate supplement manuscript.]) }
    } else {
      section("figure-legends", [Figure legends], fresh: true)
      deferred-tables()
      section("figures", [Figures], fresh: true)
      if mode == "complete" and supplied { pagebreak(weak: true); supplement-content() }
      else if supplied { block(width: 100%, above: 10pt, [Supporting information is submitted separately. Choose Export mode → Supplementary material. For independently numbered references, create a separate supplement manuscript.]) }
      if mode == "complete" {
        show figure.where(kind: image): set figure(numbering: none)
        section("graphical-abstract", [Graphical abstract], fresh: true)
      } else if (has(s("graphical-abstract")) ) { [Graphical abstract is submitted separately. Choose Export mode → Graphical abstract.] }
    }
  }
}
