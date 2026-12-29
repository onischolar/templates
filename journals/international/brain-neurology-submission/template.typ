#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { (("data-availability", meta.at("anonymous_data_availability", default: "")),).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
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
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default: "review-copy")
  let complete = mode == "review-copy"
  let named = not meta.is_blind
  let author-list = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en", default: "") != "" { u.name_en } else { u.at("name", default: "") }
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = author-list.map(units).flatten().dedup()
  let degrees = str(get("author_degrees", default: "")).split(";")
  let part(k, title, level: 1, fresh: false, allow: true) = {
    if allow and has(k) {
      if fresh { pagebreak(weak: true) }
      let item = slot(k)
      let children = item.fields().at("children", default: (item,))
      if not children.any(el => el.func() == heading and el.fields().at("depth", default: 0) == 1) {
        heading(level: level, numbering: none, title)
      }
      item
      parbreak()
    }
  }
  let field(k, title) = {
    let val = get(k, default: "")
    if val not in ("", none, []) {
      [#strong(title) #val]
      parbreak()
    }
  }
  let abstract-parts = (("abstract-background", "Background"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusion", "Conclusion"),)
  let has-abstract = has("abstract") or abstract-parts.any(x => has(x.first()))
  set document(title: if meta.title == "" { "Untitled manuscript" } else { meta.title }, author: author-list.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: none)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: true, leading: 15.6pt, spacing: 18.6pt)
  set heading(numbering: none)
  show heading: set text(size: 14pt, weight: "bold")
  show heading.where(level: 1): set text(size: 18pt)
  show heading.where(level: 2): set text(size: 16pt)
  show heading: set block(above: 22.6pt, below: 15.6pt, sticky: true)
  show heading.where(level: 4): set text(size: 12pt, weight: "regular")
  show heading.where(level: 5): set text(size: 12pt, weight: "regular", style: "italic")
  show heading.where(level: 6): set text(size: 12pt, weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 18pt, below: 18pt)
  set table(align: left + top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt, justify: false)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 16pt, below: 16pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set footnote.entry(clearance: 18pt, gap: 5pt)
  let print-title(details: true) = {
    if meta.title != "" {
      block(width: 100%, below: 12pt, sticky: details and author-list.len() > 0,
        text(size: 14pt, weight: "bold", meta.title))
    }
    if details and author-list.len() > 0 {
      block(width: 100%, below: 12pt, {
        for (i,a) in author-list.enumerate() {
          if i > 0 { [, ] }
          a.name
          let degree = degrees.at(i, default: "")
          if degree != "" { [, #degree] }
          let marks = units(a).map(u => str(all-units.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i,u) in all-units.enumerate() { [#super(str(i + 1)) #u]; parbreak() }
      let contacts = author-list.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 {
        let eligible = author-list.filter(a => a.at("email", default: "") not in ("", none))
        if eligible.len() > 0 { contacts = (eligible.first(),) }
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let email = a.at("email", default: "")
        if email not in ("", none) { [, #link("mailto:" + email, email)] }
        parbreak()
      }
    }
    if details and named {
      field("correspondence_address", [Correspondence address:])
      if has("correspondence") { slot("correspondence"); parbreak() }
      field("short_title", [Short title:])
      field("word_count", [Main text word count:])
      field("abstract_word_count", [Abstract word count:])
      part("equal-contributions", "Equal contributions")
    }
  }
  let print-abstract() = {
    if has-abstract {
      heading(numbering: none)[Abstract]
      if has("abstract") { slot("abstract"); parbreak() }
      for (k,title) in abstract-parts {
        if has(k) { slot(k); parbreak() }
      }
    }
  }
  let print-references(fresh: false) = {
    if has("bibliography") or has("bib_manual") {
      if fresh { pagebreak(weak: true) }
      heading(numbering: none)[References]
      if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt) }
      else { slot("bib_manual") }
    }
  }
  let art-data(f)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,alt:meaningful-alt(data.body,data.title)))<art-item>])
  }
  let raw-data(t)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none,alt:()))<art-item>])
  let draw(item,legend:false)={
    let title=if item.n!=none and item.numbering!=none {block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
    if item.kind==table {title}
    if not legend {if item.kind==table {item.body} else {align(center,item.body)}}
    if item.kind==image {title}
    if item.kind==image {alt-line(item.alt)}
    if item.translated!=none {block(item.translated)}
    if item.note!=none {block(item.note)}
    item.footnotes
  }
  let separate-art(kind)={
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):_=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<art-source-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):art-data
      show table:raw-data
      for v in ("introduction","methods","statistical-analyses","body","results","discussion").map(slot).filter(v=>v not in (none,[],[ ])) {v}
      for v in ("tables","figures").map(slot).filter(v=>v not in (none,[],[ ])) {v}
    }
    context for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if i>0 {pagebreak(weak:true)}
      draw(item)
    }
    if kind==image and has("figure-legends") {block(above:8pt,slot("figure-legends"))}
  }
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<art-source-note>).any(m=>m.value==e.note.location()) {e}
  let record(f)=context {
    art-data(f)
    let number=if f.numbering!=none {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
    block(width:100%,above:6pt,below:6pt,align(left,[#f.supplement #number #if f.kind==image {[is supplied separately; the legend follows the references.]} else {[is supplied separately.]}]))
  }
  let raw-record(t)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none,alt:()))<art-item>#block(above:6pt)[#[Unnumbered table is supplied separately.]]])
  let print-legends()=context {
    let items=query(<art-item>).map(m=>m.value).filter(v=>v.kind==image)
    if items.len()>0 or has("figure-legends") {
      pagebreak(weak:true)
      heading(numbering:none)[Figure legends]
      for item in items {draw(item,legend:true)}
      if has("figure-legends") {slot("figure-legends")}
    }
  }
  let text-body()={
    let body=slot("body")
    let parts=if has("body") {body.at("children",default:(body,))} else {()}
    let defs=(
      ([Introduction],"introduction",([Introduction],[INTRODUCTION])),
      ([Materials and methods],"methods",([Methods],[Materials and Methods],[Materials and methods],[Patients and Methods])),
      ([Results],"results",([Results],[RESULTS])),
      ([Discussion],"discussion",([Discussion],[DISCUSSION])),
    )
    let indices=defs.map(d=>parts.position(e=>e.func()==heading and e.depth==1 and e.body in d.at(2)))
    let method-start=indices.at(1)
    let method-end=if method-start==none{none}else{parts.enumerate().filter(((i,e))=>i > method-start and e.func()==heading and e.depth==1).at(0,default:(parts.len(),none)).first()}
    let stats-heading=if method-start==none{none}else{parts.enumerate().filter(((i,e))=>i > method-start and i < method-end and e.func()==heading and lower(number-text(e.body)) in ("statistical analysis","statistical analyses","data and statistical analyses","statistics")).at(0,default:(none,none)).first()}
    let content-of(i)={
      slot(defs.at(i).at(1))
      if i==1 and method-start==none{part("statistical-analyses",[Statistical analysis],level:2)}
      parbreak()
    }
    for i in range(2) {
      if indices.at(i)==none and (has(defs.at(i).at(1)) or (i==1 and has("statistical-analyses"))) {heading(defs.at(i).first());content-of(i)}
    }
    for (i,el) in parts.enumerate() {
      if i==method-end and stats-heading==none{part("statistical-analyses",[Statistical analysis],level:2)}
      el
      if i in indices {content-of(indices.position(v=>v==i))}
      if i==stats-heading and has("statistical-analyses"){slot("statistical-analyses");parbreak()}
    }
    if method-end==parts.len() and stats-heading==none{part("statistical-analyses",[Statistical analysis],level:2)}
    for i in range(2,defs.len()) {
      if indices.at(i)==none and (has(defs.at(i).at(1)) or (i==1 and has("statistical-analyses"))) {heading(defs.at(i).first());content-of(i)}
    }
  }
  if mode=="figures-file" {separate-art(image)}
  else if mode=="tables-file" {separate-art(table)}
  else if mode=="thumbnail" {
    show figure.where(kind:image):set figure(numbering:none)
    show figure.caption:none
    slot("thumbnail")
  }
  else if mode=="supplement" {
    if meta.title!="" {block(below:12pt,text(size:14pt,weight:"bold",meta.title))}
    if has("appendix") {part("appendix","Supplementary material")}
    else {text-body();part("tables","Tables");part("figure-legends","Figure legends");part("figures","Figures")}
    print-references()
  }
  else if mode=="title-page" {print-title()}
  else {
    print-title()
    if meta.title!="" and (has-abstract or ("body","introduction","methods","results","discussion","bibliography","figures","tables","appendix").any(has)) {pagebreak(weak:true)}
    print-abstract()
    if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join("; ")];parbreak()}
    part("abbreviated-summary","Abbreviated summary")
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>if complete {f}else{record(f)}
      show table:t=>if complete{t}else{raw-record(t)}
      text-body()
    }
    part("data-availability","Data availability")
    part("acknowledgements","Acknowledgements",allow:named)
    part("funding","Funding",allow:named)
    part("competing-interests","Competing interests",allow:named)
    part("supplementary-material-statement","Supplementary material")
    part("consortium-members","Appendix: Consortium members",allow:named)
    if mode=="manuscript" {
      show figure.where(kind:image).or(figure.where(kind:table)):art-data
      show table:raw-data
      slot("tables")
      slot("figures")
    }
    print-references()
    if mode=="manuscript" {if has("tables") {block(above:8pt)[Tables are supplied separately.]};print-legends()}
    else {
      part("tables","Tables")
      part("figure-legends","Figure legends")
      part("figures","Figures")
      part("appendix","Supplementary material")
      if has("thumbnail") {show figure.where(kind:image):set figure(numbering:none);show figure.caption:none;part("thumbnail","Thumbnail")}
    }
    if mode=="manuscript" and has("appendix") {block(above:8pt)[Supplementary material is supplied separately.]}
    if mode=="manuscript" and has("thumbnail") {block(above:8pt)[Thumbnail is supplied separately.]}
  }
}
