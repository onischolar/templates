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
  let s(k) = slots.at(if (meta.is_blind) and k in ("funding-role", "consent", "data-availability", "ethics") { "anonymous-" + k } else { k }, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let mode=meta.at("document_mode", default:"manuscript")
  let named=not meta.is_blind and (mode=="complete" or mode in ("title-page","cover","supplement") or mode=="manuscript")
  let authors=if named { meta.authors } else { () }
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  set document(title:meta.title, author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,lang:"en",region:"GB",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false, first-line-indent:0.5in,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure:set block(above:15.6pt,below:15.6pt)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt)
  let field(label,value,level:1) = if has(value) {
    heading(level:level,numbering:none,label)
    value
    parbreak()
  }
  let pair(label,value) = if has(value) {
    [*#label:* #value]
    parbreak()
  }
  let refs() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading[References]
    if has(s("bibliography")) { render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in) }
    else { s("bib_manual") }
  }
  let article=meta.at("article_type",default:"original")
  let title-page() = {
    set par(first-line-indent:0pt)
    if has(meta.title) { align(center,text(weight:"bold",if article=="review" {"Review"} else if article=="trial" {"Randomized clinical trial"} else {"Original Article"})); parbreak() }
    if has(meta.title) { block(width:100%,below:15.6pt,sticky:true,align(center,text(weight:"bold",meta.title))) }
    if named {
      for a in authors {
        a.name
        parbreak()
        for u in units(a) { u; parbreak() }
        if a.at("corresponding",default:false) {
          pair([Correspondence],a.at("email",default:""))
          pair([Address], meta.at("correspondence_address", default: ""))
        }
      }
      for args in (([Funding], s("funding")), ([Disclosure], s("conflict-of-interest")), ([Previous presentation], s("previous-presentation"))) { field(..args) }
    }
    field([Data availability], s("data-availability"))
  }
  let abs-keys=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions")
  let abs-present=abs-keys.any(k=>has(s(k))) or meta.keywords_list.len()>0 or has(meta.at("trial_registration",default:""))
  let beyond-abs=("body","introduction","methods","results","discussion","conclusions","bibliography","bib_manual","appendix","supplementary","supplementary-references","figures","tables","figure-legends").any(k=>has(s(k)))
  let abstract-block() = {
    set par(first-line-indent:0pt)
    if abs-keys.any(k=>has(s(k))) {
      heading[Abstract]
        if has(s("abstract")) { s("abstract"); parbreak() }
        for (keys,label) in ((( "abstract-background","abstract-objective"),[Background]),(("abstract-methods",),[Method]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions"),[Conclusions])) {
          let values=keys.filter(k=>has(s(k))).map(s)
          if values.len()>0 { pair(label,values.join([ ])) }
        }
    }
    pair([Trial registration], meta.at("trial_registration", default: ""))
    pair([Keywords],meta.keywords_list.sorted(key:x=>lower(x)).join("; "))
  }
  let methods-extra() = {
    for (label,k) in (([Ethical approval],"ethics"),([Informed consent],"consent"),([Role of the Funding Source],"funding-role"),([AI disclosure],"ai-disclosure")) {field(label,s(k),level:2)}
  }
  let art-number(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let art-anchor(kind,n)=label("submission-art-" + (if kind==table {"table"} else {"figure"}) + "-" + str(n))
  let record-art(f)=context {
    let p=oni-parts(f)
    if p==none { return f }
    pdf.artifact([#metadata((kind:f.kind,n:art-number(f),numbering:f.numbering,supplement:f.supplement,origin:f.location(),body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if mode=="manuscript" {block(above:6pt,below:6pt)[#if f.kind==table {[Insert Table #art-number(f) here.]} else {[Figure #art-number(f) is included in Separate artwork.]}]}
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
      if kind==table { title; item.body } else { if mode=="complete" { align(center,item.body) }; title }
      if kind==image {alt-line(meaningful-alt(item.body,item.title))}
      if item.translated!=none { block(item.translated) }
      if item.note!=none { block(item.note) }
      item.footnotes
    }
  }
  let print-body() = {
    show figure.where(kind:table).or(figure.where(kind:image)):record-art
    show table:t=>pdf.artifact([#metadata(t)<submission-plain-table>#if mode=="manuscript" {block(above:6pt)[Unnumbered table is included after the main text.]}])
    field([Introduction], s("introduction"))
    field([Materials and methods], s("methods"))
    let contents=s("body")
    let method-title=([Methods],[METHODS],[Method],[Materials and Methods],[Materials and methods],[Design and Methods],[Methodology])
    let is-method(h)=h.func()==heading and h.at("body",default:none) in method-title
    let items=if has(contents) { contents.at("children",default:(contents,)) } else { () }
    let body-method=has(contents) and items.any(is-method)
    if has(s("methods")) { methods-extra() }
    if has(contents) {
      if body-method and not has(s("methods")) {
        let first=items.position(is-method)
        let level=items.at(first).depth
        let end=range(first+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).depth<=level)
        items.slice(0,if end==none {items.len()} else {end}).join()
        methods-extra()
        if end!=none {items.slice(end).join()}
      } else { contents }
      parbreak()
    }
    if not has(s("methods")) and not body-method { methods-extra() }
    for (label,k) in (([Results],"results"),([Discussion],"discussion"),([Limitations],"limitations"),([Conclusion],"conclusions"),([Consent for publication],"consent-publication"),([Author Notes],"author-notes")) {
      field(label,s(k))
    }
  }
  let supplements() = {
    for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)) {c.update(0)}
    show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for (label,k) in (([Supplementary Materials - Index],"supplementary-index"),([Supplementary Methods],"supplementary-methods"),([Supplementary Results],"supplementary-results")) { field(label,s(k)) }
    if has(s("appendix")) { context {
      let previous=counter(heading).get()
      counter(heading).update(0)
      set heading(numbering: (..ns) => numbering("A.1", ..ns.pos()), supplement:[Appendix])
      let doc=s("appendix")
      if not doc.at("children",default:(doc,)).any(e=>e.func()==heading and e.depth==1) { heading[Appendix] }
      doc
      counter(heading).update(previous)
    } }
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field([Supplementary Figures and Tables],s("supplementary-artwork"))
    field([Supplementary references], s("supplementary-references"))
  }
  let has-supp=("appendix","supplementary","supplementary-references","supplementary-index","supplementary-methods","supplementary-results","supplementary-artwork").any(k=>has(s(k)))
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
        if item.kind!=table {caption;alt-line(meaningful-alt(item.body,item.title))}
        if item.translated!=none {block(item.translated)}
        if item.note!=none {block(item.note)}
        item.footnotes
    }
    if kind!=table and s("figure-legends") not in (none,"",[],[ ],()) {block(above:8pt,s("figure-legends"))}
  }
  show footnote.entry:e=>context if mode not in ("artwork","figures-file","tables-file","legend-file","figures","tables") or not query(<separate-artwork-note>).any(m=>m.value==e.note.location()) {e}
  if mode=="title-page" { title-page() }
  else if mode=="cover" { title-page(); field([Cover letter], s("cover-letter")) }
  else if mode=="supplement" {
    set page(paper:"a4",margin:(left:50.7pt,right:1in,top:1in,bottom:1in),numbering:none)
    set text(font:("Calibri",)+latin-sans,size:12pt)
    set par(leading:3pt,spacing:5pt,first-line-indent:0pt,justify:true)
    show heading: set text(size:11pt,weight:"bold")
    show heading.where(level:1): set align(left)
    if has(meta.title) { block(below:8pt,text(size:14pt,weight:"bold",meta.title)) }
    let affiliations=authors.map(units).flatten().dedup()
    if authors.len()>0 {
      text(size:11pt,authors.map(a=>[#a.name#if units(a).len()>0 { super(units(a).map(u=>str(affiliations.position(v=>v==u)+1)).join(",")) }]).join([, ]))
      parbreak()
    }
    for (i,u) in affiliations.enumerate() { text(size:10pt,[#super(str(i+1))#u]); parbreak() }
    for a in authors.filter(a=>a.at("corresponding",default:false)) {
      text(size:10.5pt,[*Corresponding author.* #a.name #meta.at("correspondence_address",default:"") #a.at("email",default:"") #a.at("orcid",default:"") #meta.at("correspondence_social",default:"")])
      parbreak()
    }
    supplements()
    refs()
  } else if mode=="artwork" { separate-art() }
  else {
    title-page()
    if abs-present or beyond-abs { pagebreak(weak:true) }
    abstract-block()
    print-body()
    if named {
      field([Author contributions], s("author-contributions"))
      field([CRediT], s("credit"))
      if ("acknowledgements","preprint").any(k=>has(s(k))) {
        heading[Acknowledgements]
        for k in ("acknowledgements","preprint") { if has(s(k)) { s(k); parbreak() } }
      }
    }
    {
      show figure.where(kind:image): record-art
      if has(s("figures")) { s("figures") }
    }
    refs()
    deferred-art(table)
    context for item in query(<submission-plain-table>) { pagebreak(weak:true); item.value }
    if has(s("tables")) {
      pagebreak(weak:true)
      let tables=s("tables")
      for item in tables.at("children",default:(tables,)) {
        if item.func()==figure or item.func()==table { pagebreak(weak:true) }
        item
      }
      parbreak()
    }
    deferred-art(image)
    context if mode=="manuscript" and query(<submission-art>).any(m=>m.value.kind==image) {
      block(above:8pt)[Submit the original figure files separately. Choose Export mode → Separate artwork; all manuscript figures are included automatically.]
    }
    field([Figure legends], s("figure-legends"))
    if has-supp {
      if mode=="complete" { heading[Supplementary material]; supplements() }
      else { block(above:8pt)[Submit supplementary material separately. Choose Export mode → Supplementary material.] }
    }
    if named and has(s("cover-letter")) { block(above:8pt)[Choose Export mode → Cover letter for the separate submission letter.] }
  }
}
