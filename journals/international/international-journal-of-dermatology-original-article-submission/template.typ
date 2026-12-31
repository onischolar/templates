#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: "")), ("competing-interests", meta.at("anonymous_competing_interests", default: "")), ("consent", meta.at("anonymous_consent", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    oni-figure-layout(p)
    if p.kind == image {
      let alt = p.body.at("alt", default: none)
      if alt not in (none,"") and alt.replace(regex("[[:space:]]+")," ")!=number-text(p.title).replace(regex("[[:space:]]+")," ") { block(width: 100%, above: 4pt, align(left, [Alt text: #alt])) }
    }
  })
  let s(k) = slots.at(if meta.is_blind and k=="ai-disclosure" {"ai-disclosure-blind"} else {k}, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(c) = c not in (none, "", [], [ ], ())
  let mode = g("document_mode", d: "manuscript")
  let named = not meta.is_blind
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
          let marks = units(a).map(u => str(orgs.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i, u) in orgs.enumerate() { block(width: 100%, [#super(str(i + 1)) #u]) }
      for a in authors.filter(a => a.at("corresponding", default: false)) {
        [*Corresponding author:* #a.name]
        if has(a.at("email", default: "")) { [, #link("mailto:" + a.email, a.email)] }
        parbreak()
      }
    }
    if has(g("running_title")) { [*Running title:* #g("running_title")]; parbreak() }
    for (key, title) in (("word_count", "Word count"), ("table_count", "Tables"), ("figure_count", "Figures")) {
      if has(g(key)) { [*#title:* #g(key)]; parbreak() }
    }
    if named {
      if has(g("correspondence_address")) { [*Address:* #g("correspondence_address")]; parbreak() }
      if has(s("correspondence")) { s("correspondence"); parbreak() }
      if has(g("correspondence_phone")) { [*Telephone:* #g("correspondence_phone")]; parbreak() }
      if has(g("author_orcids")) { [*ORCID:* #g("author_orcids")]; parbreak() }
      section("funding", [Funding])
    }
    section("competing-interests", [Conflict of interest])
    section("data-availability", [Data availability])
    section("ethics", [Ethics approval])
    section("consent", [Consent statement])
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 12pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
  }
  let print-abstract() = {
    let pairs = (("abstract-background", "Background"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"))
    if has(s("abstract")) or pairs.any(p => has(s(p.first()))) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k, title) in pairs { if has(s(k)) { [*#title:* #s(k)]; parbreak() } }
    }
    section("plain-language-summary", [Plain language summary])
  }
  let print-body() = {
    section("introduction", [Introduction])
    section("methods", [Materials and Methods])
    section("results", [Results])
    if has(s("body")) { s("body"); parbreak() }
    section("discussion", [Discussion])
    section("conclusions", [Conclusions])
    section("permissions", [Permissions])
    section("trial-registration", [Clinical trial registration])
    if named { section("author-contributions", [Author contributions]); section("acknowledgements", [Acknowledgements]) }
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
  let art-data(f)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    let n=f.counter.at(f.location()).first()
    pdf.artifact([#metadata((kind:f.kind,number:if f.numbering!=none{numbering(f.numbering,n)}else{none},body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,alt:data.body.at("alt",default:none)))<deferred-art>])
  }
  let raw-data(t)=pdf.artifact([#metadata((kind:table,number:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<deferred-art>])
  let mark-art(f)=context {
    art-data(f)
    let n=f.counter.at(f.location()).first()
    block(width:100%,above:8pt,below:8pt,align(left,if f.kind==image{[Figure #numbering(f.numbering,n) is supplied separately. Choose Export mode → Figure proof; the caption follows in Figure legends.]}else{[Table #numbering(f.numbering,n) follows the main text.]}))
  }
  let mark-table(t)=pdf.artifact([#raw-data(t) #block(above:6pt,below:6pt)[Unnumbered table follows the main text.]])
  let caption(item)=block(width:100%,above:8pt,below:8pt,sticky:item.kind==table,{
    set align(left)
    if item.number!=none{[#if item.kind==table{[Table]}else{[Figure]} #item.number. #if item.title!=none{item.title}]}
    else if item.title!=none{item.title}
    if item.translated!=none{parbreak();item.translated}
    if item.note!=none and item.kind==image{parbreak();item.note}
    if item.kind==image and has(item.alt) and item.alt.replace(regex("[[:space:]]+")," ")!=number-text(item.title).replace(regex("[[:space:]]+")," "){parbreak();[Alt text: #item.alt]}
  })
  let replay(kind,legends:false,fresh:false)=context {
    let items=query(<deferred-art>).map(m=>m.value).filter(v=>v.kind==kind)
    if items.len()>0 or (legends and has(s("figure-legends"))){
      if fresh{pagebreak(weak:true)}
      if legends{heading(numbering:none)[Figure legends]}
      for (i,item) in items.enumerate(){
        if not legends and i>0{pagebreak(weak:true)}
        if kind==table{caption(item);item.body;if item.note!=none{block(above:5pt,item.note)}}
        else{if not legends{align(center,item.body)};caption(item)}
        if not legends and item.footnotes!=none{item.footnotes}
      }
      if legends and has(s("figure-legends")){s("figure-legends");parbreak()}
    }
  }
  let source-content()={
    print-body()
    s("tables")
    s("figures")
  }
  let separate-art(kind)={
    set footnote.entry(separator:none)
    {
      show figure:f=>if f.kind==kind{art-data(f)}
      show table:t=>if kind==table{raw-data(t)}
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact(source-content())
    }
    replay(kind)
  }
  show footnote.entry:e=>context if mode not in ("figures-file","tables-file") or not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let supplied = ("appendix", "supplementary", "supplementary-references").any(k => has(s(k)))
  let supplement-content() = {
    set heading(numbering: "A.1")
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    show figure.where(kind: image): set figure(numbering: "S1")
    show figure.where(kind: table): set figure(numbering: "S1")
    section("appendix", [Supplementary material])
    section("supplementary", [Supporting information])
    section("supplementary-references", [Supplementary references])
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
    separate-art(image)
  } else if mode == "tables-file" {
    separate-art(table)
  } else if mode == "graphical-abstract-file" {
    set page(paper: "a4", flipped: true, margin: 0.5in, numbering: none)
    show figure.where(kind: image): set figure(numbering: none)
    section("graphical-abstract", [Graphical abstract])
    section("graphical-abstract-text", [Graphical abstract text])
  } else {
    title-page()
    if ("abstract", "abstract-background", "abstract-objectives", "abstract-methods", "abstract-results", "abstract-conclusions").any(k => has(s(k))) or has(s("plain-language-summary")) or meta.keywords_list.len() > 0 {
      pagebreak(weak: true)
      print-abstract()
    }
    if ("body", "introduction", "methods", "results", "discussion", "conclusions", "acknowledgements", "funding", "ethics", "competing-interests", "data-availability", "author-contributions", "ai-disclosure", "permissions", "trial-registration", "consent", "tables", "figures").any(k => has(s(k))) {
      parbreak()
      if mode == "manuscript" {
        show figure.where(kind: image): set figure(alt: "Caption for image supplied separately.")
        show figure.where(kind: image): mark-art
        show figure.where(kind: table): set figure(alt: "Table follows the main text.")
        show figure.where(kind: table): mark-art
        show table: mark-table
        print-body()
        s("tables")
        {
          show figure.where(kind:image):art-data
          s("figures")
        }
      } else {
        show figure.where(kind: table): set figure(alt: "Table follows the main text.")
        show figure.where(kind: table): mark-art
        show table: mark-table
        print-body()
        if has(s("tables")) { s("tables") }
      }
    }
    refs(fresh: true)
    if mode == "manuscript" {
      replay(image,legends:true,fresh:true)
      replay(table,fresh:true)
      if (has(s("graphical-abstract")) or has(s("graphical-abstract-text")) ) { block(width: 100%, above: 8pt, [Graphical abstract is submitted separately. Choose Export mode → Graphical abstract.]) }
      if supplied { block(width: 100%, above: 10pt, [Supporting information is submitted separately. Choose Export mode → Supplementary material. For an independently numbered reference list, create a separate supplement manuscript.]) }
    } else {
      section("figure-legends", [Figure legends], fresh: true)
      replay(table,fresh:true)
      section("figures", [Figures])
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
