#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: "")), ("competing-interests", meta.at("anonymous_competing_interests", default: "")), ("consent", meta.at("anonymous_consent", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(c) = c not in (none, "", [], [ ], ())
  let mode = g("document_mode", d: "initial")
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
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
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
  let section(k, title, fresh: false, level: 1) = if has(s(k)) {
    if fresh { pagebreak(weak: true) }
    let item = s(k)
    let pieces = item.at("children", default: (item,))
    if not pieces.any(el => el.func() == heading and el.at("depth", default: 1) == 1) { heading(numbering: none, level: level, title) }
    item
    parbreak()
  }
  let title-line() = if has(meta.title) { block(width: 100%, below: 16pt, sticky: true, text(size: 14pt, weight: "bold", meta.title)) }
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
      for a in authors.filter(a => a.at("corresponding", default: false)) {
        [*Corresponding author:* #a.name]
        if has(a.at("email", default: "")) { [, #link("mailto:" + a.email, a.email)] }
        parbreak()
      }
    }
    if has(g("running_title")) { [*Running title:* #g("running_title")]; parbreak() }
    if named {
      if has(g("correspondence_address")) { [*Address:* #g("correspondence_address")]; parbreak() }
      if has(s("correspondence")) { s("correspondence"); parbreak() }
      if has(s("present-address")) { [Present address: #footnote(s("present-address"))]; parbreak() }
      if has(g("correspondence_phone")) { [*Telephone:* #g("correspondence_phone")]; parbreak() }
      for args in (("author-contributions", [Author contributions]), ("acknowledgements", [Acknowledgments]), ("funding", [Funding])) { section(..args) }
    }
    section("competing-interests", [Conflict of interest])
  }
  let print-abstract() = {
    let pairs = (("abstract-background", "Objectives"), ("abstract-methods", "Material and methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"))
    if has(s("abstract")) or pairs.any(p => has(s(p.first()))) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k, title) in pairs {
        if has(s(k)) { [*#title:* #s(k)]; parbreak() }
      }
      if has(s("trial-registration")) { [*Clinical trial registration:* #s("trial-registration")]; parbreak() }
    }
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 12pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
    if has(g("word_count")) { [*Word count:* #g("word_count")]; parbreak() }
  }
  let print-body() = {
    section("introduction", [Introduction])
    let method-notes(level: 2) = {
      for args in (("ethics", [Ethics approval]), ("consent", [Consent statement]), ("trial-registration", [Clinical trial registration])) { section(..args, level: level) }
    }
    let body = s("body")
    let method-titles = ([Methods], [METHODS], [Material and Methods], [Material and methods], [Materials and Methods], [Materials and methods], [Patients and Methods], [Patients and methods])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in method-titles
    let in-body = has(body) and body.at("children", default: (body,)).any(is-method)
    section("methods", [Material and Methods])
    if has(s("methods")) { method-notes() }
    section("results", [Results])
    if has(body) {
      if in-body and not has(s("methods")) {
        let method-level = none
        let inserted = false
        for el in body.at("children", default: (body,)) {
          if method-level != none and el.func() == heading and el.depth <= method-level and not inserted {
            method-notes(level: method-level + 1)
            inserted = true
          }
          el
          if is-method(el) and method-level == none { method-level = el.depth }
        }
        if method-level != none and not inserted { method-notes(level: method-level + 1) }
      } else { body }
      parbreak()
    }
    if not has(s("methods")) and not in-body { method-notes(level: 1) }
    for args in (("discussion", [Discussion]), ("conclusions", [Conclusions]), ("data-availability", [Data availability]), ("permissions", [Permissions]), ("ai-disclosure", [Declaration of AI use])) { section(..args) }
  }
  let refs(fresh: false, header: true) = if has(s("bibliography")) or has(s("bib_manual")) {
    if fresh { pagebreak(weak: true) }
    if header { heading(numbering: none)[References] }
    if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
    else { s("bib_manual") }
  }
  let supplied = ("appendix", "supplementary", "supplementary-references").any(k => has(s(k)))
  let supplement-content() = {
    set heading(numbering: "A.1")
    counter(heading).update(0)
    for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table))) {c.update(0)}
    show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: "S1")
    for args in (("appendix", [Supplementary material]), ("supplementary", [Supporting information]), ("supplementary-references", [Supplementary references])) { section(..args) }
  }
  let image-legend(f) = context {
    let p = oni-parts(f)
    if p == none { [Image supplied separately. Choose Export mode → Figure proof to export it automatically.] }
    else {
      block(width: 100%, above: 8pt, below: 8pt, {
        set align(left)
        if p.number != none { p.number; [. ] }
        if p.title != none { p.title } else { [Image supplied separately] }
        if p.note != none { parbreak(); p.note }
        parbreak()
        text(style: "italic", [Original image is supplied separately. Choose Export mode → Figure proof to export it automatically.])
      })
    }
  }
  let mark-image(f) = context {
    let p = oni-parts(f)
    if p == none { return [Image supplied separately. Choose Export mode → Figure proof to export it automatically.] }
    let n = f.counter.at(f.location()).first()
    [#metadata((number: numbering(f.numbering, n), title: p.title, note: p.note, translated: p.translated))<deferred-legend>]
    block(width: 100%, above: 8pt, below: 8pt, align(left, [Figure #numbering(f.numbering, n) is supplied separately. Find its caption in Figure legends. Choose Export mode → Figure proof to export the original automatically.]))
  }
  let deferred-legends() = context {
    let items = query(<deferred-legend>).map(x => x.value)
    if items.len() > 0 or has(s("figure-legends")) or has(s("figures")) {
      pagebreak(weak: true)
      heading(numbering: none)[Figure legends]
      for item in items {
        block(width: 100%, above: 8pt, below: 8pt, align(left, {
          [Figure #item.number. #if item.title != none {item.title}]
          if item.translated != none { parbreak(); item.translated }
          if item.note != none { parbreak(); item.note }
        }))
      }
      if has(s("figure-legends")) { s("figure-legends"); parbreak() }
    }
  }
  let separate-art(kind:none) = {
    let capture(f)=context {
      let p=oni-parts(f)
      let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
      pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<separate-artwork-item>])
    }
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak): _=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<separate-artwork-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):capture
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<separate-artwork-item>])
      for value in ("introduction","methods","body","results","discussion","limitations","conclusions","tables","figures").map(s).filter(has) {value}
    }
    context for (index,item) in query(<separate-artwork-item>).map(m=>m.value).filter(v=>kind==none or v.kind==kind).enumerate() {
        if index>0 {pagebreak(weak:true)}
        let caption=if item.n!=none and item.numbering!=none {block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
        if item.kind==table {caption}
        if item.kind==table {item.body} else {align(center,item.body)}
        if item.kind!=table {caption}
        if item.translated!=none {block(item.translated)}
        if item.note!=none {block(item.note)}
        item.footnotes
    }
    if kind!=table and s("figure-legends") not in (none,"",[],[ ],()) {block(above:8pt,s("figure-legends"))}
  }
  show footnote.entry:e=>context if mode not in ("artwork","figures-file","tables-file","legend-file","figures","tables") or not query(<separate-artwork-note>).any(m=>m.value==e.note.location()) {e}
  if mode == "supplement" {
    title-line()
    if has(s("supplementary")) {
      section("supplementary", [Supporting information])
      section("supplementary-references", [Supplementary references])
    } else if supplied { supplement-content() }
    else {
      if has(s("body")) { s("body"); parbreak() }
      section("tables", [Tables])
      section("figures", [Figures])
    }
    refs(header: not has(s("supplementary-references")))
  } else if mode == "appendix-file" {
    title-line()
    set heading(numbering: "A.1", supplement: [Appendix])
    counter(heading).update(0)
    section("appendix", [Appendix])
    refs()
  } else if mode == "figures-file" {
    separate-art(kind:image)
  } else if mode == "tables-file" {
    separate-art(kind:table)
  } else {
    title-page()
    if ("abstract", "abstract-background", "abstract-methods", "abstract-results", "abstract-conclusions").any(k => has(s(k))) or meta.keywords_list.len() > 0 {
      parbreak()
      print-abstract()
    }
    if ("body", "introduction", "methods", "results", "discussion", "conclusions", "acknowledgements", "funding", "ethics", "competing-interests", "data-availability", "author-contributions", "ai-disclosure", "permissions", "trial-registration", "consent").any(k => has(s(k))) {
      parbreak()
      if mode == "manuscript" {
        show figure.where(kind: image): set figure(alt: "Caption for image supplied separately.")
        show figure.where(kind: image): f => mark-image(f)
        show table: t => pdf.artifact([#metadata("body")<omitted-bare-table>#block(above:6pt)[Unnumbered table is in Export mode → Tables file.]])
        show figure.where(kind: table): t => context [Table #numbering(t.numbering,t.counter.at(t.location()).first()) is supplied separately. Choose Export mode → Tables file; it is included automatically.]
        print-body()
      } else { print-body() }
    }
    refs(fresh: true)
    if mode == "manuscript" {
      if has(s("tables")) { block(width: 100%, above: 8pt, [Tables are submitted in a separate file. Choose Export mode → Tables file.]) }
      deferred-legends()
      if has(s("figures")) {
        show figure.where(kind: image): set figure(alt: "Caption for image supplied separately.")
        show figure.where(kind: image): f => image-legend(f)
        s("figures")
      }
      if has(s("appendix")) { block(width: 100%, above: 10pt, [Appendices are submitted separately. Choose Export mode → Appendix file.]) }
      if ("supplementary", "supplementary-references").any(k => has(s(k))) { block(width: 100%, above: 10pt, [Supporting information is submitted separately. Choose Export mode → Supplementary material. For independently numbered references, create a separate supplement manuscript.]) }
    } else {
      for args in (("tables", [Tables]), ("figure-legends", [Figure legends]), ("figures", [Figures])) { section(..args, fresh: true) }
      if mode == "complete" and supplied { pagebreak(weak: true); supplement-content() }
      else {
        if has(s("appendix")) { block(width: 100%, above: 10pt, [Appendices are submitted separately. Choose Export mode → Appendix file.]) }
        if ("supplementary", "supplementary-references").any(k => has(s(k))) { block(width: 100%, above: 10pt, [Supporting information is submitted separately. Choose Export mode → Supplementary material. For independently numbered references, create a separate supplement manuscript.]) }
      }
    }
  }
}
