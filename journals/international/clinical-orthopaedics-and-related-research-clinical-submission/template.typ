#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let mode = meta.at("document_mode", default:"manuscript")
  let main=mode=="manuscript"
  let named = not meta.is_blind and mode in ("complete", "title-page", "manuscript",)
  let authors=if named { meta.authors } else { () }
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  set document(title:meta.title, author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt)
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
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt)
  let field(label,value,level:1) = {
    if has(value) {
      heading(level:level,numbering:none,label)
      value
      parbreak()
    }
  }
  let pair(label,value) = {
    if has(value) {
      [*#label:* #value]
      parbreak()
    }
  }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading[References]
      if has(s("bibliography")) { render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in) }
      else { s("bib_manual") }
    }
  }

  let title-top() = {
    if has(meta.title) { block(width:100%,below:15.6pt,sticky:true,text(weight:"bold",meta.title)) }
  }
  let title-page() = {
    set par(first-line-indent:0pt)
    title-top()
    if named {
      let degrees=meta.at("author_degrees",default:"").split(";")
      for (i,a) in authors.enumerate() {
        let degree=degrees.at(i,default:"")
        [#a.name#if has(degree) { [, #degree] }]
        parbreak()
        for u in units(a) { u; parbreak() }
        pair([Email],a.at("email",default:""))
      }
      for a in authors.filter(a=>a.at("corresponding",default:false)) {
        pair([Corresponding author],a.name)
        pair([Address],meta.at("correspondence_address",default:""))
        pair([Telephone],meta.at("correspondence_phone",default:""))
      }
      for (label,k) in (([Acknowledgements],"acknowledgements"),([Conflict of interest],"conflict-of-interest"),([Funding],"funding"),([Ethical approval],"ethics"),([Informed consent],"consent"),([Data availability],"data-availability"),([Author contributions],"author-contributions"),([CRediT],"credit")) {
        field(label,s(k))
      }
      pair([Location where work was performed],meta.at("study_location",default:""))
    }
  }
  let abs-keys=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions")
  let abs-present=abs-keys.any(k=>has(s(k)))
  let abstract-block() = {
    set par(first-line-indent:0pt)
    if abs-present {
      heading[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (keys,label) in ((( "abstract-background",),[Background]),(("abstract-objective",),[Questions/purposes]),(("abstract-methods",),[Patients/Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions"),[Conclusion])) {
        let values=keys.filter(k=>has(s(k))).map(s)
        if values.len()>0 { pair(label,values.join([ ])) }
      }
    }
    pair([Level of Evidence],meta.at("level_of_evidence",default:""))
    if meta.keywords_list.len()>0 { pair([Keywords],meta.keywords_list.join("; ")) }
  }
  let art-number(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let art-anchor(kind,n)=label("submission-art-" + (if kind==table {"table"} else {"figure"}) + "-" + str(n))
  let record-art(f)=context {
    let p=oni-parts(f)
    if p==none { return f }
    pdf.artifact([#metadata((kind:f.kind,n:art-number(f),numbering:f.numbering,supplement:f.supplement,origin:f.location(),body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
  
    if mode=="manuscript" {block(above:6pt,below:6pt)[#f.supplement #art-number(f) is included in Separate artwork.]}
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
      if kind==table { if mode=="complete" { title; item.body } else { block(above:8pt)[#item.supplement #numbering(item.numbering,item.n): Upload the editable table separately; choose Complete review copy to see it.] } } else { if mode=="complete" { align(center,item.body) }; title }
      if item.translated!=none { block(item.translated) }
      if item.note!=none { block(item.note) }
      item.footnotes
    }
  }
  let print-body() = {
    show figure.where(kind:table): record-art
    show figure.where(kind:image): record-art
    show table:t=>pdf.artifact([#metadata(t)<submission-plain-table>#if mode=="manuscript" {block(above:6pt)[Unnumbered table is included in Separate artwork.]}])
    field([Introduction],s("introduction"))
    field([Patients/Methods],s("methods"))
    if has(s("body")) { s("body"); parbreak() }
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Limitations],s("limitations"),level:2)
    field([Conclusion],s("conclusions"))
    field([AI disclosure],s("ai-disclosure"))
  }
  let supplements() = {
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
    field([Supplementary references], s("supplementary-references"))
  }
  let has-supp=("appendix","supplementary","supplementary-references").any(k=>has(s(k)))
  let separate-art(kind:none, legends-only:false) = {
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
      show figure.where(kind:image):capture
      show figure.where(kind:table):capture
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<separate-artwork-item>])
      for key in ("introduction","methods","body","results","discussion","limitations","conclusions","tables","figures") {
        let value=s(key)
        if value not in (none,"",[],[ ],()) {value}
      }
    }
    context {
      let items=query(<separate-artwork-item>).map(m=>m.value).filter(v=>kind==none or v.kind==kind)
      for (index,item) in items.enumerate() {
        if index>0 and not legends-only {pagebreak(weak:true)}
        let caption=if item.n!=none and item.numbering!=none {
          block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])
        } else {item.title}
        if item.kind==table {
          if not legends-only {caption;item.body}
        } else {
          if not legends-only {align(center,item.body)}
          caption
        }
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
  let artwork() = {
    separate-art()
  }
  if mode=="title-page" { title-page() }
  else if mode=="supplement" {
    heading[Supplementary material]
    supplements()
    refs()
  } else if mode=="artwork" { artwork() }
  else {
    if mode=="complete" {
      title-page()
      if abs-present or has(s("body")) { pagebreak(weak:true) }
    }
    if mode!="complete" or abs-present or has(s("body")) { if named and mode!="complete"{title-page()}else{title-top()} }
    abstract-block()
    print-body()
    {
      show figure.where(kind:image): record-art
      if has(s("figures")) { s("figures") }
    }
    if mode=="manuscript" and has(s("tables")) {
      show figure.where(kind:table): f=>pdf.artifact([#metadata(f.location())])
      show table:t=>pdf.artifact([#metadata(t)])
      s("tables")
    }
    refs()
    context if query(<submission-art>).any(m=>m.value.kind==image) or has(s("figure-legends")) { heading[Figure legends] }
    deferred-art(image)
    if has(s("figure-legends")) { s("figure-legends"); parbreak() }
    if main { context {
      if query(<submission-art>).any(m=>m.value.kind==image) {
        block(above:8pt)[Submit the original figure files separately. Choose Export mode → Separate artwork; all manuscript figures are included automatically.]
      }
    } }
    deferred-art(table)
    context for item in query(<submission-plain-table>) { if mode=="complete" { item.value } else { block(above:8pt)[Upload this uncaptioned table separately. Choose Export mode → Separate artwork; it is included automatically.] } }
    if has(s("tables")) { if mode=="complete" { s("tables"); parbreak() } else { block(above:8pt)[Tables are separate files. Select Export mode → Separate artwork.] } }
    if has-supp {
      if mode=="complete" { heading[Supplementary material]; supplements() }
      else { block(above:8pt)[Submit supplementary material separately. Choose Export mode → Supplementary material.] }
    }
  }
}
