#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots={
    let out=slots
    for (k,safe) in (("data-availability","data-availability-blind"), ("ethics","ethics-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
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
  let is-title = false
  let is-main = mode == "manuscript"
  let named = not meta.is_blind

  let authors = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en",default:"") != "" { u.name_en } else { u.at("name",default:"") }
  let units(a) = a.at("affiliation_list",default:()).map(affname).filter(x=>x!="").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let degrees = str(get("author_degrees",default:"")).split(";")
  let part(k, title, allow:true, level:1) = {
    if allow and has(k) {
      let content = slot(k)
      let cs = content.fields().at("children",default:(content,))
      if not cs.any(el=>el.func()==heading and el.fields().at("depth",default:0)==1) { heading(numbering:none,level:level,title) }
      content
      parbreak()
    }
  }
  let method-notes(level: 2) = {
    part("ethics", "Ethics approval and consent to participate", level: level)
  }
  let method-titles = ([Methods], [METHODS], [Material and Methods], [Material and methods], [Materials and Methods], [Materials and methods], [Patients and Methods], [Patients and methods])
  let is-method(el) = el.func() == heading and el.at("body", default: none) in method-titles
  let body = slot("body")
  let body-has-method = has("body") and body.at("children", default: (body,)).any(is-method)
  let field(k, title) = {
    let val=get(k,default:"")
    if val not in ("",none,[]) { [#strong(title) #val]; parbreak() }
  }
  let sections = (("author-contributions", "Author contributions"), ("competing-interests", "Competing interests"), ("funding", "Funding"), ("acknowledgements", "Acknowledgments"),)
  let abs-parts = (("abstract-rationale", "Rationale"), ("abstract-objectives", "Objectives"), ("abstract-methods", "Methods"), ("abstract-measurements", "Measurements and Main Results"), ("abstract-conclusions", "Conclusions"),)
  let has-abstract = has("abstract") or abs-parts.any(x=>has(x.first()))
  let has-body = has("body") or ("introduction","methods","results","discussion","ethics","bibliography","tables","figures","appendix").any(has)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper: "us-letter", margin: 1in, numbering: none)
  set text(font: latin-serif,size:12pt,lang:"en",region: "US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent: 0pt, justify:false,leading:15.6pt,spacing:18pt)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:22pt,below:15.6pt,sticky:true)
  show heading.where(level:2): set text(style:"italic")
  show heading.where(level:3): set text(weight:"regular",style:"italic")
  show heading.where(level:4): set text(weight:"regular")
  show heading.where(level:5): set text(weight:"regular",style:"italic")
  show heading.where(level:6): set text(weight:"regular")
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above:18pt,below:18pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true): set block(above:16pt,below:16pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(clearance:18pt,gap:5pt)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if get("line_numbers",default:true)
  show raw: set par.line(numbering:none)
  show figure: set par.line(numbering:none)
  show footnote.entry: set par.line(numbering:none)
  let capture-figure(f,source-only:false)=context {
    let p=oni-parts(f)
    if p==none {if not source-only {f};return}
    let n=if f.numbering==none {none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((body:p.body,title:p.title,n:n,supplement:f.supplement,translated:p.translated,note:p.note,footnotes:p.footnotes))<alt-art>])
    if not source-only {block(above:6pt,below:6pt)[#f.supplement #n is supplied separately. See Figure legends and Export mode → Separate figures.]}
  }
  let replay-figures(legends:false)=context {
    let items=query(<alt-art>).map(m=>m.value)
    if items.len()>0 {
      if legends {pagebreak(weak:true)}
      heading(numbering:none,if legends {[Figure legends]} else {[Figures]})
      for (i,p) in items.enumerate() {
        if not legends {
          if i>0 {pagebreak(weak:true)}
          align(center,p.body)
        }
        block(width:100%,above:6pt,[#p.supplement #p.n. #p.title])
        alt-line(meaningful-alt(p.body,p.title))
        if p.translated!=none {p.translated}
        if p.note!=none {p.note}
        p.footnotes
      }
    }
  }
  let figures-file()={
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,table,figure.where(kind:table)): _=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<alt-hidden-note>])}
      show figure.where(kind:image):set figure(alt:"Artwork collected for the separate figure file.")
      show figure.where(kind:image):f=>capture-figure(f,source-only:true)
      pdf.artifact({for k in ("introduction","methods","results","body","discussion","figures","appendix") {slots.at(k,default:[])}})
    }
    replay-figures()
  }
  show footnote.entry:e=>context if mode!="figures-file" or not query(<alt-hidden-note>).any(m=>m.value==e.note.location()) {e}
  if mode=="figures-file" {figures-file()} else {
  if not is-main or not false {
    {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if meta.title != "" { block(below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title)) }
      if authors.len()>0 {
        block(width:100%,below:12pt,{
          for (i,a) in authors.enumerate() {
            if i>0 { [, ] }
            a.name
            let deg=degrees.at(i,default:"")
            if deg!="" { [, #deg] }
            let marks=units(a).map(u=>str(all-units.position(q=>q==u)+1))
            if marks.len()>0 { super(marks.join(",")) }
          }
        })
        for (i,u) in all-units.enumerate() { [#super(str(i+1)) #u]; parbreak() }
        let contacts=authors.filter(a=>a.at("corresponding",default:false))
        if contacts.len()==0 { let eligible=authors.filter(a=>a.at("email",default:"") not in ("",none)); contacts=if eligible.len()>0 {(eligible.first(),)}else{()} }
        for a in contacts {
          [*Corresponding author:* #a.name]
          let email=a.at("email",default:"")
          if email not in ("",none) { [, #link("mailto:"+email,email)] }
          parbreak()
        }
      }
      if named {
        field("correspondence_address",[Correspondence address:])
        if has("correspondence") { slot("correspondence"); parbreak() }
        field("short_title",[Short title:])
        field("word_count",[Text word count:])
        field("abstract_word_count",[Abstract word count:])
      }
      if named { for (k,title) in sections { part(k,title) } }
    }
  } else {
    if meta.title!="" { block(below:12pt, text(size:14pt,weight:"bold",meta.title)) }
  }
  if not is-title {
  if (meta.title!="" or authors.len()>0) and (has-abstract or has-body) and not (is-main and false) { pagebreak(weak:true) }
  set page(numbering:"1",number-align:bottom+right) if has-abstract or has-body
  if has-abstract or has-body { counter(page).update(1) }
  if has-abstract {
    {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      heading(numbering:none)[Abstract]
      if has("abstract") { slot("abstract"); parbreak() }
      for (key,title) in abs-parts {
        if has(key) { [#strong(title) #slot(key)]; parbreak() }
      }
    }
  }
  if meta.keywords_list.len()>0 { [*Keywords:* #meta.keywords_list.join(", ")]; parbreak() }
  part("lay-summary","Lay summary")
  if has-abstract and has-body { pagebreak(weak:true) }
  part("introduction","Introduction")
  part("methods","Methods")
  if has("methods") { method-notes() }
  part("results","Results")
  if has("body") {
    if body-has-method and not has("methods") {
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
  if not has("methods") and not body-has-method { method-notes(level: 1) }
  part("discussion","Discussion")
  part("data-availability","Availability of data and materials")
  if has("bibliography") {
    pagebreak(weak:true)

    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16pt)
  }
  if has("tables") { pagebreak(weak:true); part("tables","Tables") }
  if has("figure-legends") { pagebreak(weak:true); part("figure-legends","Figure legends") }
  if has("figures") { pagebreak(weak:true); part("figures","Figures") }
  if has("appendix") { pagebreak(weak:true); part("appendix","Supplementary material") }
  }
  }
}
