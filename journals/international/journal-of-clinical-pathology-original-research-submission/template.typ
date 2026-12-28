#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("consent", meta.at("anonymous_consent", default: "")), ("consent-publication", meta.at("anonymous_consent_publication", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  let valid-alt(a,t)=a not in (none,"") and a.replace(regex("[[:space:]]+")," ")!="" and a.replace(regex("[[:space:]]+")," ")!=number-text(t).replace(regex("[[:space:]]+")," ")
  show: oni-academic-defaults
  show: oni-figures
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
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "GB", top-edge: 0.85em, bottom-edge: 0.15em)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 21pt, below: 15.6pt, sticky: true)
  show heading.where(level: 1): it => upper(it)
  show heading.where(level: 2): set text(style: "normal")
  show heading.where(level: 3): set text(style: "normal", weight: "regular")
  show heading.where(level: 4).or(heading.where(level: 5)).or(heading.where(level: 6)): set text(weight: "regular", style: "italic")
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
    if named {
      if has(g("correspondence_address")) { [*Address:* #g("correspondence_address")]; parbreak() }
      section("correspondence", [Correspondence])
    }
  }
  let print-abstract() = {
    let pairs = (("abstract-objectives", "Aims"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"))
    if has(s("abstract")) or pairs.any(p => has(s(p.first()))) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k, label) in pairs {
        if has(s(k)) { [*#label:* #s(k)]; parbreak() }
      }
    }
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 12pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
    section("key-known", [What is already known on this topic])
    section("key-adds", [What this study adds])
    section("key-implications", [How this study might affect research, practice or policy])
  }
  let method-notes(level: 2) = {
    section("ethics", [Ethics approval], level: level)
    section("consent", [Informed consent], level: level)
    section("ai-disclosure", [AI disclosure], level: level)
  }
  let paragraphs(c,art:false)=c.at("children",default:(c,)).fold(([],),(out,el)=>if el.func()==parbreak {out+([],)} else if art and ((el.has("child") and el.child.func()==(context none).func()) or el.func() in (figure,table)) {out.slice(0,-1)+(out.last()+el,[],)} else {out.slice(0,-1)+(out.last()+el,)}).filter(c=>c!=[])
  let references(c)={
    if c.func()==ref {return (c.target,)}
    let children=c.at("children",default:())
    if c.has("body") {children.push(c.body)}
    if c.has("child") {children.push(c.child)}
    children.map(references).flatten()
  }
  let table-chunk(i,c)={
    show figure.where(kind:table):f=>[#if f.has("label"){pdf.artifact([#metadata((i,f.label))<table-position>])}#f]
    c
    parbreak()
  }
  let place-tables(c)=context {
    let chunks=if has(s("tables")) {paragraphs(s("tables"),art:true).enumerate().map(((i,c))=>table-chunk(i,c))} else {()}
    let labels=query(<table-position>).map(m=>m.value)
    let used=()
    for paragraph in paragraphs(c) {
      paragraph
      parbreak()
      let next=references(paragraph).map(t=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().filter(i=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().len()==1)).flatten().dedup().filter(i=>i not in used)
      for i in next {chunks.at(i)}
      used+=next
    }
    for (i,chunk) in chunks.enumerate().filter(((i,c))=>i not in used) {chunk}
  }
  let print-body() = {
    let body = s("body")
    let method-titles = ([Methods], [METHODS], [Materials and Methods], [Materials and methods], [Material and Methods], [Patients and Methods], [Patients and methods])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in method-titles
    let in-body = has(body) and body.at("children", default: (body,)).any(is-method)
    section("introduction", [Introduction])
    section("methods", [Methods])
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
    section("discussion", [Discussion])
    section("conclusions", [Conclusions])
  }
  let print-declarations() = {
    if named {for (key,label) in (("acknowledgements",[Acknowledgments]),("author-contributions",[Contributors]),("funding",[Funding]),("competing-interests",[Competing interests])) {section(key,label)}}
    section("consent-publication", [Patient consent for publication])
    section("data-availability", [Data availability])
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
  set footnote.entry(separator:none) if mode=="figures-file"
  show footnote.entry:e=>context if mode!="figures-file" or not query(<hidden-figures-note>).any(m=>m.value==e.note.location()) {e}
  let mark-image(f) = context {
    let p = oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none} else {f.caption.body},note:none,translated:none,footnotes:none)} else {p}
    let n = f.counter.at(f.location()).first()
    pdf.artifact([#metadata((number:if f.numbering==none {none} else {numbering(f.numbering,n)},title:data.title,note:data.note,translated:data.translated,alt:data.body.at("alt",default:none),body:data.body,footnotes:data.footnotes))<deferred-legend>])
    if mode!="figures-file" {block(width:100%,above:8pt,below:8pt,[Figure #if f.numbering!=none {numbering(f.numbering,n)} is supplied separately. Choose Export mode → Separate figures to view the original.])}
  }
  let deferred-legends() = context {
    let items = query(<deferred-legend>).map(x => x.value)
    if items.len() > 0 or has(s("figure-legends")) or has(s("figures")) {
      pagebreak(weak: true)
      heading(numbering: none,if mode=="figures-file" {[Figures]} else {[Figure legends]})
      for (i,item) in items.enumerate() {
        if mode=="figures-file" {align(center,item.body)}
        block(width: 100%, above: 8pt, below: 8pt, align(left, {
          [#if item.number!=none {[Figure #item.number. ]}#if item.title != none {item.title}]
          if item.translated != none { parbreak(); item.translated }
          if item.note != none { parbreak(); item.note }
          if valid-alt(item.alt,item.title) { parbreak(); [Alt text: #item.alt] }
          if item.footnotes!=none {item.footnotes}
        }))
      }
      if has(s("figure-legends")) { s("figure-legends"); parbreak() }
    }
  }
  if mode == "title-page" { title-page() }
  else if mode == "cover-letter" { cover-file() }
  else if mode == "supplement" { supplement-file() }
  else if mode == "translated-abstract" { title-line(); section("translated-abstract", [Translated abstract]) }
  else if mode == "figures-file" {
    pdf.artifact({
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,table):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<hidden-figures-note>])}
      show figure.where(kind:image):mark-image
      place-tables(print-body())
      if has(s("figures")) {s("figures")}
    })
    deferred-legends()
  }
  else {
    title-page()
    print-abstract()
    {
      show figure.where(kind:image):set figure(alt:"Caption for image supplied separately.") if mode=="manuscript"
      show figure.where(kind:image):f=>if mode=="manuscript" {mark-image(f)} else {f}
      place-tables(print-body())
      if mode=="manuscript" and has(s("figures")) {s("figures")}
      print-declarations()
    }
    refs(fresh: true)
    if mode == "manuscript" { deferred-legends() }
    else { section("figure-legends", [Figure legends], fresh: true); section("figures", [Figures], fresh: true) }
    if supplied {
      if mode == "complete" { pagebreak(weak: true); supplement-content() }
      else { [Supporting information is submitted separately. Choose Export mode → Supplementary material. For independently numbered references, create a new supplement manuscript.] }
    }
    if has(s("translated-abstract")) {
      if mode == "complete" { section("translated-abstract", [Translated abstract], fresh: true) }
      else { [Translated abstract is supplied after acceptance as a separate supplementary file. Choose Export mode → Translated abstract.] }
    }
    if named and has(s("cover-letter")) {
      if mode == "complete" { section("cover-letter", [Cover letter], fresh: true) }
      else { [Cover letter is submitted separately. Choose Export mode → Cover letter.] }
    }
  }
}
