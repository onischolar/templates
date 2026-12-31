#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("consent", meta.at("anonymous_consent", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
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
      for a in authors.filter(a => a.at("corresponding", default: false)) {
        [*Corresponding author:* #a.name]
        if has(a.at("email", default: "")) { [, #link("mailto:" + a.email, a.email)] }
        parbreak()
      }
    }
    if named {
      if has(g("correspondence_address")) { [*Address:* #g("correspondence_address")]; parbreak() }
      if has(g("correspondence_phone")) { [*Telephone:* #g("correspondence_phone")]; parbreak() }
      section("correspondence", [Correspondence])
    }
    if has(g("running_title")) { [*Running title:* #g("running_title")]; parbreak() }
    if has(g("abstract_word_count")) { [*Abstract word count:* #g("abstract_word_count")]; parbreak() }
    if has(g("manuscript_word_count")) { [*Manuscript word count:* #g("manuscript_word_count")]; parbreak() }
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 12pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
    if named {
      if has(g("correspondence_x")) { [*X:* #g("correspondence_x")]; parbreak() }
      if has(s("present-address")) { [Present address: #footnote(s("present-address"))]; parbreak() }
      section("competing-interests", [Financial disclosures and conflicts of interest])
      section("acknowledgements", [Acknowledgments])
      section("funding", [Funding])
      section("author-contributions", [Author contributions])
    }
  }
  let print-abstract() = {
    let pairs = (("abstract-background", "Background"), ("abstract-objectives", "Objectives"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"))
    if has(s("abstract")) or pairs.any(p => has(s(p.first()))) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k, title) in pairs { if has(s(k)) { [*#title:* #s(k)]; parbreak() } }
    }
    section("abstract-trial-registration", [Trial Registration])
  }
  let method-notes(level: 2) = {
    section("ethics", [Ethics approval], level: level)
    section("consent", [Informed consent], level: level)
    section("ai-disclosure", [AI disclosure], level: level)
  }
  let print-body() = {
    let body=s("body")
    let parts=if has(body) {body.at("children",default:(body,))} else {()}
    let defs=(
      ([Introduction],"introduction",([Introduction],[INTRODUCTION])),
      ([Methods],"methods",([Methods],[METHODS],[Materials and Methods],[Materials and methods],[Patients and Methods],[Patients and methods])),
      ([Results],"results",([Results],[RESULTS])),
      ([Discussion],"discussion",([Discussion],[DISCUSSION])),
      ([Conclusions],"conclusions",([Conclusion],[Conclusions],[CONCLUSIONS])),
    )
    let indices=defs.map(d=>parts.position(e=>e.func()==heading and e.depth==1 and e.body in d.at(2)))
    let content-of(i)={
      s(defs.at(i).at(1))
      if i==1 {method-notes()}
      parbreak()
    }
    for i in range(2) {
      if indices.at(i)==none and has(s(defs.at(i).at(1))) {heading(numbering:none,defs.at(i).first());content-of(i)}
    }
    for (i,el) in parts.enumerate() {
      el
      if i in indices {content-of(indices.position(v=>v==i))}
    }
    if indices.at(1)==none and not has(s("methods")) {method-notes(level:1)}
    for i in range(2,defs.len()) {
      if indices.at(i)==none and has(s(defs.at(i).at(1))) {heading(numbering:none,defs.at(i).first());content-of(i)}
    }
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
  let art-data(f)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<art-item>])
  }
  let raw-data(t)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>])
  let draw(item,legend:false)={
    let title=if item.n!=none and item.numbering!=none {block(width:100%,above:6pt,below:5pt,sticky:true,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
    if item.kind==table {title}
    if not legend {if item.kind==table {item.body} else {align(center,item.body)}}
    if item.kind==image {title}
    if item.translated!=none {block(item.translated)}
    if item.note!=none {block(item.note)}
    item.footnotes
  }
  let separate-art(kind)={
    pdf.artifact({
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):_=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<art-source-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):art-data
      show table:raw-data
      for v in ("introduction","methods","body","results","discussion","limitations","conclusions").map(s).filter(has) {v}
      for v in ("tables","figures").map(s).filter(has) {v}
    })
    context for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if i>0 {pagebreak(weak:true)}
      draw(item)
    }
    if kind==image and has(s("figure-legends")) {block(above:8pt,s("figure-legends"))}
  }
  set footnote.entry(separator:none) if mode=="figures-file"
  show footnote.entry:e=>context if mode!="figures-file" or not query(<art-source-note>).any(m=>m.value==e.note.location()) {e}
  let record(f)=context {
    art-data(f)
    let number=if f.numbering!=none {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
    block(width:100%,above:6pt,below:6pt,align(left,[#f.supplement #number #if f.kind==image {[is supplied separately; the legend follows the tables.]} else {[follows the references in this manuscript.]}]))
  }
  let raw-record(t)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>#block(above:6pt)[Unnumbered table follows the references.]])
  let body-art(kind,legend:false)=context {
    let items=query(<art-item>).map(m=>m.value).filter(v=>v.kind==kind)
    if items.len()>0 or (legend and has(s("figure-legends"))) {
      pagebreak(weak:true)
      if legend {heading(numbering:none,text(size:13pt)[Figure legends])}
      for (i,item) in items.enumerate() {
        if not legend and i>0 {pagebreak(weak:true)}
        draw(item,legend:legend)
      }
      if kind==image and has(s("figure-legends")) {s("figure-legends")}
    }
  }
  if mode == "title-page" { title-page() }
  else if mode == "cover-letter" { cover-file() }
  else if mode == "supplement" { supplement-file() }
  else if mode == "figures-file" { separate-art(image) }
  else {
    title-page()
    if has(s("elevator-pitch")) or has(s("abstract")) or ("abstract-background", "abstract-objectives", "abstract-methods", "abstract-results", "abstract-conclusions").any(k => has(s(k))) { pagebreak(weak: true) }
    section("elevator-pitch", [Elevator Pitch])
    print-abstract()
    {
      show figure.where(kind: table): record
      show table: raw-record
      if mode == "manuscript" {
        show figure.where(kind: image): record
        print-body()
        if has(s("figures")) {s("figures")}
      } else {print-body()}
      if has(s("tables")) {s("tables")}
    }
    refs(fresh: true)
    body-art(table)
    if mode == "manuscript" {body-art(image,legend:true)}
    else {section("figure-legends", [Figure legends], fresh: true);section("figures", [Figures], fresh: true)}
    if supplied {
      if mode == "complete" { pagebreak(weak: true); supplement-content() }
      else { [Supporting information is submitted separately. For independently numbered references, create a new supplement manuscript.] }
    }
    if named and has(s("cover-letter")) {
      if mode == "complete" { section("cover-letter", [Cover letter], fresh: true) }
      else { [Cover letter is submitted separately.] }
    }
  }
}
