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
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 0.85em, bottom-edge: -0.15em)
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
  let section(k, title, fresh: false) = {
    if has(s(k)) {
      if fresh { pagebreak(weak: true) }
      let item = s(k)
      let pieces = item.at("children", default: (item,))
      if not pieces.any(el => el.func() == heading and el.at("depth", default: 1) == 1) { heading(numbering: none, title) }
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
      block(width: 100%, below: 10pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { [, ] }
          a.name
          let degree = g("author_degrees").split(";").at(i, default: "")
          if has(degree) { [, #degree] }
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
      if has(g("correspondence_phone")) { [*Telephone:* #g("correspondence_phone")]; parbreak() }
      for args in (("author-contributions", [Author contributions]), ("competing-interests", [Disclosures]), ("funding", [Funding])) { section(..args) }
    }
  }
  let print-abstract() = {
    let pairs = (("abstract-background", "Background"), ("abstract-hypothesis", "Hypothesis"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"))
    if has(s("abstract")) or pairs.any(p => has(s(p.first()))) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k, title) in pairs {
        if has(s(k)) { [*#title:* #s(k)]; parbreak() }
      }
    }
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 12pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
    section("key-messages", [Practitioner points])
  }
  let print-body() = {
    for args in (("introduction", [Introduction]), ("methods", [Materials and Methods]), ("results", [Results])) { section(..args) }
    if has(s("body")) { s("body"); parbreak() }
    for args in (("discussion", [Discussion]), ("conclusions", [Conclusions]), ("data-availability", [Data availability]), ("ethics", [Ethics approval]), ("consent", [Consent statement])) { section(..args) }
    if named { section("acknowledgements", [Acknowledgments]) }
    section("permissions", [Permissions])
    section("trial-registration", [Clinical trial registration])
    if not named { section("competing-interests", [Conflict of interest]) }
    section("ai-disclosure", [Declaration of AI use])
  }
  let refs(fresh: false, header: true) = {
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
    show figure.where(kind: image): set figure(numbering: "S1")
    show figure.where(kind: table): set figure(numbering: "S1")
    for args in (("appendix", [Supplementary material]), ("supplementary", [Supporting information]), ("supplementary-references", [Supplementary references])) { section(..args) }
  }
  let art-number(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let art-anchor(kind,n)=label("submission-art-" + (if kind==table {"table"} else {"figure"}) + "-" + str(n))
  let record-art(f)=context {
    let p=oni-parts(f)
    if p==none { return f }
    pdf.artifact([#metadata((kind:f.kind,n:art-number(f),numbering:f.numbering,supplement:f.supplement,origin:f.location(),body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if mode=="manuscript" {block(above:6pt,below:6pt)[Insert #f.supplement #art-number(f) here. It is included in the manuscript end matter.]}
  }
  show ref:r=>context {
    let f=r.element
    if f!=none and f.func()==figure and query(<submission-art>).any(m=>m.value.origin==f.location()) {
      let tag=if r.supplement==auto {f.supplement} else {r.supplement}
      link(art-anchor(f.kind,art-number(f)), [#if tag!=none { [#tag ] }#numbering(f.numbering,art-number(f))])
    } else { r }
  }
  let deferred-art(kind)=context {
    for item in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind) {
      if kind==table { pagebreak(weak:true) }
      pdf.artifact([#metadata(none)#art-anchor(kind,item.n)])
      let title=block(width:100%,above:8pt,below:5pt,sticky:kind==table,[
        #strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none { item.title }
      ])
      if kind==table { title; item.body } else { title }
      if item.translated!=none { block(item.translated) }
      if item.note!=none { block(item.note) }
      item.footnotes
    }
  }
  let separate-art(kind:none) = {
    let capture(f)=context {
      let p=oni-parts(f)
      let n=f.counter.at(f.location()).first()
      let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
      pdf.artifact([#metadata((kind:f.kind,n:n,numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<separate-artwork-item>])
    }
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak): _=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<separate-artwork-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):capture
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<separate-artwork-item>])
      for value in ("introduction","methods","body","results","discussion","limitations","conclusions","tables","figures").map(s).filter(has) {value}
    }
    context {
      let items=query(<separate-artwork-item>).map(m=>m.value).filter(v=>kind==none or v.kind==kind)
      for (index,item) in items.enumerate() {
        if index>0 {pagebreak(weak:true)}
        let caption=if item.n!=none and item.numbering!=none {
          block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])
        } else {item.title}
        if item.kind==table {caption}
        if item.kind==table {item.body} else {align(center,item.body)}
        if item.kind!=table {caption}
        if item.translated!=none {block(item.translated)}
        if item.note!=none {block(item.note)}
        item.footnotes
      }
    }
    if kind!=table and s("figure-legends") not in (none,"",[],[ ],()) {block(above:8pt,s("figure-legends"))}
  }
  show footnote.entry:e=>context {
    if mode not in ("artwork","figures-file","tables-file","legend-file","figures","tables") or not query(<separate-artwork-note>).any(m=>m.value==e.note.location()) {e}
  }
  if mode == "supplement" {
    title-line()
    if supplied { supplement-content() }
    else {
      if has(s("body")) { s("body"); parbreak() }
      section("tables", [Tables])
      section("figures", [Figures])
    }
    refs(header: not has(s("supplementary-references")))
  } else if mode == "figures-file" {
    separate-art(kind:image)
  } else if mode == "tables-file" {
    separate-art(kind:table)
  } else if mode == "graphical-abstract-file" {
    show figure.where(kind: image): set figure(numbering: none)
    section("graphical-abstract", [Graphical abstract])
    section("graphical-abstract-text", [Graphical abstract text])
  } else {
    title-page()
    if ("abstract", "abstract-background", "abstract-hypothesis", "abstract-methods", "abstract-results", "abstract-conclusions", "key-messages").any(k => has(s(k))) or meta.keywords_list.len() > 0 {
      pagebreak(weak: true)
      print-abstract()
    }
    if ("body", "introduction", "methods", "results", "discussion", "conclusions", "acknowledgements", "funding", "ethics", "competing-interests", "data-availability", "author-contributions", "ai-disclosure", "permissions", "trial-registration", "consent").any(k => has(s(k))) {
      pagebreak(weak: true)
      if mode == "manuscript" {
        show figure.where(kind: image): record-art
        show figure.where(kind: table): record-art
        show table: t => pdf.artifact([#metadata(t)<submission-plain-table>#if mode=="manuscript" {block(above:6pt)[Unnumbered table is included after the main text.]}])
        print-body()
      } else { print-body() }
    }
    if mode == "manuscript" {
      { show figure.where(kind:image): record-art
        if has(s("figures")) { s("figures") }
      }
      deferred-art(table)
      context for item in query(<submission-plain-table>) { pagebreak(weak:true); item.value }
      section("tables", [Tables], fresh:true)
      context if query(<submission-art>).any(m=>m.value.kind==image) or has(s("figure-legends")) {
        pagebreak(weak:true)
        heading(numbering:none)[Figure legends]
      }
      deferred-art(image)
      if has(s("figure-legends")) { s("figure-legends"); parbreak() }
      context {
        let items=query(<submission-art>).map(m=>m.value).filter(v=>v.kind==image)
        if items.len()>0 { pagebreak(weak:true); heading(numbering:none)[Figures] }
        for item in items { align(center,item.body); parbreak() }
      }
      refs(fresh:true)
      section("abbreviations", [Abbreviations and acronyms])
      if (has(s("graphical-abstract")) or has(s("graphical-abstract-text")) ) { block(width: 100%, above: 8pt, [Graphical abstract is submitted separately. Choose Export mode → Graphical abstract.]) }
      if supplied { block(width: 100%, above: 10pt, [Supporting information is submitted separately. Choose Export mode → Supplementary material. For an independently numbered reference list, create a separate supplement manuscript.]) }
    } else {
      refs(fresh:true)
      section("abbreviations", [Abbreviations and acronyms])
      for args in (("tables", [Tables]), ("figure-legends", [Figure legends]), ("figures", [Figures])) { section(..args, fresh: true) }
      if mode == "complete" and supplied { pagebreak(weak: true); supplement-content() }
      else if supplied { block(width: 100%, above: 10pt, [Supporting information is submitted separately. Choose Export mode → Supplementary material. For independently numbered references, create a separate supplement manuscript.]) }
      if mode == "complete" {
        show figure.where(kind: image): set figure(numbering: none)
        section("graphical-abstract", [Graphical abstract], fresh: true)
        section("graphical-abstract-text", [Graphical abstract text])
      } else if (has(s("graphical-abstract")) or has(s("graphical-abstract-text")) ) { [Graphical abstract is submitted separately. Choose Export mode → Graphical abstract.] }
    }
  }
}
