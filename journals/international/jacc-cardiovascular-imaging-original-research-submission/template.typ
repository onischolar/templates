#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=meta.at("document_mode",default:"manuscript")
  let main=mode=="manuscript"
  let complete=mode=="complete"
  let named=not meta.is_blind and mode in ("complete","title-page","cover","manuscript")
  let authors=if named {meta.authors} else {()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")) {u.name_en} else {u.name}).filter(has).dedup()
  let affiliations=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead+3pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+12pt,below:lead,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show figure.caption.where(position:top):set align(center)
  set figure(gap:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt)
  let field(label,value,level:1)={
    if has(value) { heading(level:level,numbering:none,label); value; parbreak() }
  }
  let pair(label,value)={
    if has(value) { [*#label:* #value];parbreak() }
  }
  let title-top()={
    if has(meta.title) { block(width:100%,below:10pt,sticky:true,text(size:16pt,weight:"bold",meta.title)) }
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading[References]
      if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
      else { s("bib_manual") }
    }
  }
  let abstract-labs=((("abstract-background",),[Background]),(("abstract-objective",),[Objectives]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions",),[Conclusions]),)
  let abs-present=has(s("abstract")) or abstract-labs.any(x=>x.first().any(k=>has(s(k))))
  let abstract-block()={
    set par(leading:2.4pt,spacing:5pt)
    if abs-present {
      heading[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      for (keys,label) in abstract-labs {
        let values=keys.filter(k=>has(s(k))).map(s)
        if values.len()>0 { pair(label,values.join([ ])) }
      }
    }
    pair([Trial registration],meta.at("trial_registration",default:""))
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
  }
  let title-page()={
    set par(leading:2.4pt,spacing:5pt)
    title-top()
    if named {
      let degrees=meta.at("author_degrees",default:"").split(";")
      for (i,a) in authors.enumerate() {
        let degree=degrees.at(i,default:"")
        [#a.name#if has(degree) {[, #degree]}#if units(a).len()>0 {super(units(a).map(u=>numbering("a",affiliations.position(v=>v==u)+1)).join(","))}]
        parbreak()
      }
      for (i,u) in affiliations.enumerate() { [#super(numbering("a",i+1)) #u];parbreak() }
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0 {contacts=authors.filter(a=>has(a.at("email",default:"")))}
      for a in contacts {
        for args in (([Corresponding author],a.name), ([Email],a.at("email",default:"")), ([Postal address],meta.at("correspondence_address",default:"")), ([Telephone],meta.at("correspondence_phone",default:"")), ([Fax],meta.at("correspondence_fax",default:""))) { pair(..args) }
      }
      for (label,key) in (([Running title],"running_title"),([Text word count],"word_count"),([Abstract word count],"abstract_word_count"),([Social media handle],"social_handle"),([Social media summary],"social_summary"),) {pair(label,meta.at(key,default:""))}
      for (label,key) in (([Funding],"funding"),([Competing interests],"competing-interests"),([Conflict of interest],"conflict-of-interest"),) {field(label,s(key))}
    }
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
      let caption-text=[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none { item.title }]
      let title=block(width:100%,above:8pt,below:5pt,sticky:kind==table,if kind==table {align(center,caption-text)} else {caption-text})
      if kind==table { title; item.body } else { title }
      if item.translated!=none { block(item.translated) }
      if item.note!=none { block(item.note) }
      item.footnotes
    }
  }
  let print-body()={
    show figure.where(kind:table):record-art
    show figure.where(kind:image):record-art
    show table:t=>pdf.artifact([#metadata(t)<submission-plain-table>#if mode=="manuscript" {block(above:6pt)[Unnumbered table is included after the main text.]}])
    field([Introduction],s("introduction"))
    let method-notes()={
      if not named {pair([Ethical approval],s("anonymous-ethics"));pair([Informed consent],s("anonymous-consent"))}
      else {pair([Ethical approval],s("ethics"));pair([Informed consent],s("consent"))}
    }
    let doc=s("body")
    let items=if has(doc) {doc.at("children",default:(doc,))} else {()}
    let is-method(el)=el.func()==heading and el.at("body",default:none) in ([Methods],[METHODS],[Materials and Methods],[Materials and methods])
    if has(s("methods")) {heading[Materials and Methods];method-notes();s("methods");parbreak()}
    if items.any(is-method) and not has(s("methods")) {
      let first=items.position(is-method)
      items.slice(0,first+1).join()
      method-notes()
      items.slice(first+1).join()
      parbreak()
    } else {
      if not has(s("methods")) {method-notes()}
      if has(doc) {doc;parbreak()}
    }
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Limitations],s("limitations"),level:2)
    field([Conclusion],s("conclusions"))
    field([AI disclosure],s("ai-disclosure"))
    if not named {field([Data availability],s("anonymous-data-availability"))}
  }
  let supplements() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      let doc=s("appendix")
      if not doc.at("children",default:(doc,)).any(e=>e.func()==heading and e.depth==1) { heading[Additional material] }
      doc
    }
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field([Supplementary references], s("supplementary-references"))
  }
  let has-supp=("appendix","supplementary","supplementary-references").any(k=>has(s(k)))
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
          let caption-text=[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}]
          block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,if item.kind==table {align(center,caption-text)} else {caption-text})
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
  if mode=="cover" {title-page();field([Cover letter],s("cover-letter"))}
  else if mode=="title-page" {title-page()}
  else if mode=="supplement" {heading[Supplementary material];supplements();refs()}
  else if mode=="artwork" {
    separate-art()
  }
  else if mode=="central" {
    set figure(numbering:none)
    field([Central illustration],s("central-illustration"))
    s("central-illustration-legend")
  }
  else {
    title-page()
    if abs-present {pagebreak(weak:true)}
    abstract-block()
    if has(s("abbreviations")) {pagebreak(weak:true);{set par(leading:2.4pt,spacing:5pt);field([Abbreviations],s("abbreviations"))}}
    if abs-present and ("body","introduction","methods","results","discussion").any(k=>has(s(k))) {pagebreak(weak:true)}
    print-body()
    if ("clinical-perspectives","clinical-competencies","translational-outlook").any(k=>has(s(k))) {
      pagebreak(weak:true)
      heading[Clinical Perspectives]
      if has(s("clinical-perspectives")) {s("clinical-perspectives");parbreak()}
      field([Clinical Competencies],s("clinical-competencies"),level:2)
      field([Translational Outlook],s("translational-outlook"),level:2)
      pagebreak(weak:true)
    }
    if named {for (label,k) in (([Acknowledgments],"acknowledgements"),([Data availability],"data-availability"),([Author contributions],"author-contributions"),([CRediT],"credit")) {field(label,s(k))}}
    { show figure.where(kind:image):record-art
      if has(s("figures")) {s("figures")}
    }
    if has(s("bibliography")) or has(s("bib_manual")) {pagebreak(weak:true)}
    refs()
    context if query(<submission-art>).any(m=>m.value.kind==image) or has(s("figure-legends")) or has(s("central-illustration-legend")) {pagebreak(weak:true);heading[Figure legends]}
    deferred-art(image)
    if has(s("figure-legends")) {s("figure-legends");parbreak()}
    field([Central illustration legend],s("central-illustration-legend"))
    deferred-art(table)
    context for item in query(<submission-plain-table>) {pagebreak(weak:true);item.value}
    if has(s("tables")) {
      pagebreak(weak:true)
      show figure.where(kind:table): f=>{pagebreak(weak:true);f}
      s("tables")
      parbreak()
    }
    if complete {context for item in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==image) {pagebreak(weak:true);align(center,item.body)}}
    else {context if query(<submission-art>).any(m=>m.value.kind==image) {block(above:8pt)[Submit original artwork separately. Choose Export mode → Separate artwork; all manuscript figures are included automatically.]}}
    if has(s("central-illustration")) {
      if complete {set figure(numbering:none);field([Central illustration],s("central-illustration"))}
      else {block(above:8pt)[Submit the central illustration separately. Choose Export mode → Central illustration.]}
    }
    if has-supp {
      if complete {heading[Supplementary material];supplements()}
      else {block(above:8pt)[Submit supplementary material separately. Choose Export mode → Supplementary material.]}
    }
    if named and has(s("cover-letter")) {
      if complete {field([Cover letter],s("cover-letter"))}
      else {block(above:8pt)[Choose Export mode → Cover letter to generate the separate submission letter.]}
    }
  }
}
