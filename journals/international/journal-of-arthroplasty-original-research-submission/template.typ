#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let mode = meta.at("document_mode", default:"complete")
  let main=mode=="manuscript"
  let named = not meta.is_blind and mode in ("complete", "title-page", "manuscript",)
  let authors=if named { meta.authors } else { () }
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name) or has(u.at("name_en",default:""))).map(u=>if has(u.at("name_en",default:"")) {u.name_en} else {u.name}).dedup()
  let affiliations=authors.map(units).flatten().dedup()
  set document(title:meta.title, author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt)
  let lead=if meta.at("line_spacing",default:"double")=="one-half" {8.7pt} else {15.6pt}
  set par(justify:false, first-line-indent:0.5in,leading:lead,spacing:lead)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document") if main and meta.at("line_numbers",default:true)
  set heading(numbering:none)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[. ])
  set math.equation(numbering:"(1)")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt+lead,below:lead,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure:set block(above:lead,below:lead)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,leading:lead)
  let field(label,value,level:1) = if has(value) {
    heading(level:level,numbering:none,label)
    value
    parbreak()
  }
  let pair(label,value) = if has(value) {
    [*#label:* #value]
    parbreak()
  }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading[References]
      if has(s("bibliography")) { render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0.5in) }
      else { s("bib_manual") }
    }
  }
  let title-top() = if has(meta.title) { block(width:100%,below:lead,sticky:true,text(weight:"bold",meta.title)) }
  let title-page() = {
    set par(first-line-indent:0pt)
    title-top()
    if named {
      let degrees=meta.at("author_degrees",default:"").split(";")
      for (i,a) in authors.enumerate() {
        let degree=degrees.at(i,default:"")
        [#a.name#if has(degree) { [, #degree] }#if units(a).len()>0 { super(units(a).map(u=>numbering("a",affiliations.position(v=>v==u)+1)).join(",")) }]
        parbreak()
      }
      for (i,u) in affiliations.enumerate() { [#super(numbering("a",i+1)) #u]; parbreak() }
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0 { contacts=authors.filter(a=>has(a.at("email",default:""))) }
      for a in contacts.slice(0,calc.min(1,contacts.len())) {
        for args in (([Corresponding author],a.name), ([Email],a.at("email",default:"")), ([Address],meta.at("correspondence_address",default:"")), ([Telephone],meta.at("correspondence_phone",default:""))) { pair(..args) }
      }
      if contacts.len()==0 { pair([Address],meta.at("correspondence_address",default:"")); pair([Telephone],meta.at("correspondence_phone",default:"")) }
      field([Correspondence],s("correspondence"))
      for args in (([Trial or review registration],meta.at("trial_registration",default:"")), ([Group authorship],meta.at("group_authorship",default:"")), ([PROSPERO registration],meta.at("prospero",default:""))) { pair(..args) }
      field([Collaborative group members],s("group-members"))
      for (label,k) in (([Acknowledgements],"acknowledgements"),([Conflict of interest],"conflict-of-interest"),([Declaration of competing interests],"competing-interests"),([Funding],"funding"),([Ethical approval],"ethics"),([Informed consent],"consent"),([Data availability],"data-availability"),([Author contributions],"author-contributions"),([CRediT],"credit")) {
        field(label,s(k))
      }
    }
  }
  let abs-keys=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions")
  let abs-present=abs-keys.any(k=>has(s(k)))
  let abstract-block() = {
    set par(first-line-indent:0pt)
    if abs-present {
      heading[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (keys,label) in ((( "abstract-background","abstract-objective"),[Background]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions"),[Conclusion])) {
        let values=keys.filter(k=>has(s(k))).map(s)
        if values.len()>0 { pair(label,values.join([ ])) }
      }
    }
    if meta.keywords_list.len()>0 { pair([Keywords],meta.keywords_list.join("; ")) }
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
      if kind==table { title; item.body } else { align(center,item.body); title }
      if item.translated!=none { block(item.translated) }
      if item.note!=none { block(item.note) }
      item.footnotes
    }
  }
  let print-body() = {
    show figure.where(kind:table): record-art
    show figure.where(kind:image): record-art
    show table:t=>pdf.artifact([#metadata(t)<submission-plain-table>#if mode=="manuscript" {block(above:6pt)[Unnumbered table is included after the main text.]}])
    field([Introduction],s("introduction"))
    field([Methods],s("methods"))
    let method-extra()={
      field([Data Analyses],s("data-analyses"),level:2)
    }
    let content=s("body")
    let is-method(el)=el.func()==heading and el.at("body",default:none) in ([Methods],[METHODS],[Materials and Methods],[Materials and methods])
    let items=if has(content) { content.at("children",default:(content,)) } else { () }
    let in-body=items.any(is-method)
    if has(s("methods")) { method-extra() }
    if has(content) {
      if in-body and not has(s("methods")) {
        let level=none
        let inserted=false
        for el in items {
          if level!=none and el.func()==heading and el.depth<=level and not inserted {
            method-extra()
            inserted=true
          }
          el
          if is-method(el) and level==none { level=el.depth }
        }
        if level!=none and not inserted { method-extra() }
      } else { content }
      parbreak()
    }
    if not has(s("methods")) and not in-body { method-extra() }
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Limitations],s("limitations"),level:2)
    field([Conclusion],s("conclusions"))
    field([AI disclosure],s("ai-disclosure"))
  }
  let supplements() = {
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      let doc=s("appendix")
      let parts=doc.at("children",default:(doc,))
      let index=0
      if not parts.any(e=>e.func()==heading and e.depth==1) { heading[Appendix] }
      for e in parts {
        if e.func()==heading and e.depth==1 {
          index+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        } else {
          let arm=calc.max(index,1)
          set figure(numbering:n=>numbering("A.1",arm,n))
          set math.equation(numbering:n=>[(#numbering("A.1",arm,n))])
          e
        }
      }
    }
    if mode in ("complete","supplement") {
      if has(s("supplementary")) { s("supplementary"); parbreak() }
      field([Supplementary references], s("supplementary-references"))
    } else if ("supplementary","supplementary-references").any(k=>has(s(k))) { block(above:8pt)[Submit supplementary material separately. Choose Export mode → Supplementary material.] }
  }
  let has-supp=("appendix","supplementary","supplementary-references").any(k=>has(s(k)))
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
    context {
      let items=query(<separate-artwork-item>).map(m=>m.value).filter(v=>kind==none or v.kind==kind)
      for (index,item) in items.enumerate() {
        if index>0 {pagebreak(weak:true)}
        let caption=if item.n!=none and item.numbering!=none {block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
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
  show footnote.entry:e=>context if mode not in ("artwork","figures-file","tables-file","legend-file","figures","tables") or not query(<separate-artwork-note>).any(m=>m.value==e.note.location()) {e}
  if mode=="title-page" { title-page() }
  else if mode=="supplement" {
    heading[Supplementary material]
    supplements()
    refs()
  } else if mode=="artwork" { separate-art() }
  else if mode=="figures-file" {
    separate-art(kind:image)
  }
  else {
    if mode=="complete" and named {
      title-page()
      if abs-present or has(s("body")) { pagebreak(weak:true) }
    }
    if mode!="complete" or not named or abs-present or has(s("body")) { if named and mode!="complete"{title-page()}else{title-top()} }
    abstract-block()
    print-body()
    {
      show figure.where(kind:image): record-art
      if has(s("figures")) { s("figures") }
    }
    refs()
    deferred-art(table)
    context for item in query(<submission-plain-table>) { pagebreak(weak:true); item.value }
    if has(s("tables")) { pagebreak(weak:true); s("tables"); parbreak() }
    deferred-art(image)
    field([Figure legends],s("figure-legends"))
    for (k,label) in (("highlights",[Highlights]),("abbreviations",[Abbreviations])) {
      if has(s(k)) {
        if mode=="complete" { field(label,s(k)) }
        else { block(above:8pt)[The journal does not accept a separate #label section. Incorporate the information into your manuscript; choose Complete review copy to see it.] }
      }
    }
    if has(s("appendix")) { supplements() }
    else if has-supp {
      if mode=="complete" { heading[Supplementary material]; supplements() }
      else { block(above:8pt)[Submit supplementary material separately. Choose Export mode → Supplementary material.] }
    }
  }
}
