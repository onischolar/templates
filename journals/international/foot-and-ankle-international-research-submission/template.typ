#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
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
  set page(paper:"us-letter",margin:(left:1.25in,right:1.25in,top:0.5in,bottom:0.5in),numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false, first-line-indent:0.5in,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1): h=>context {
    block(width:100%,above:27.6pt,below:15.6pt,sticky:true,[
      #if h.numbering!=none { [#numbering(h.numbering,..counter(heading).at(h.location())) ] }#upper(h.body)
    ])
  }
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
  let study=meta.at("study_type",default:"clinical")
  let title-top() = {
    if has(meta.title) { block(width:100%,below:15.6pt,sticky:true,underline(text(weight:"bold",meta.title))) }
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
      field([Acknowledgements],s("acknowledgements"))
      field([Author contributions],s("author-contributions"))
      field([CRediT],s("credit"))
      heading(numbering:none,outlined:false)[Statements and Declarations]
      for (k,l) in (("ethics",[Ethical considerations]),("consent",[Consent to participate]),("consent-publication",[Consent for publication]),("conflict-of-interest",[Declaration of conflicting interest]),("funding",[Funding]),("data-availability",[Data availability])) {
        heading(level:2,numbering:none,outlined:false,l)
        if has(s(k)) { s(k) }
        else { [Not applicable] }
        parbreak()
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
    if study=="clinical" { pair([Level of Evidence],meta.at("level_of_evidence",default:"")) }
    if study=="basic" { pair([Clinical Relevance],meta.at("clinical_relevance",default:"")) }
    if (study!="clinical" and has(meta.at("level_of_evidence",default:""))) or (study!="basic" and has(meta.at("clinical_relevance",default:""))) {
      if mode=="complete" {
        pair([Level of Evidence],meta.at("level_of_evidence",default:""))
        pair([Clinical Relevance],meta.at("clinical_relevance",default:""))
      } else { block(above:8pt)[This study type does not use the supplied evidence/relevance note. Choose Complete review copy to review it.] }
    }
    if meta.keywords_list.len()>0 { pair([Keywords],meta.keywords_list.join("; ")) }
  }
  let art-number(f)=f.counter.at(f.location()).first()
  let record-art(f)=context {
    let p=oni-parts(f)
    if p==none {return f}
    let n=art-number(f)
    pdf.artifact([#metadata((kind:f.kind,n:n,numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if main {
      if f.kind==table {block(above:6pt,below:6pt)[Insert #f.supplement #numbering(f.numbering,n) here. The table is set after the references.]}
      else {block(above:6pt,below:6pt)[#f.supplement #numbering(f.numbering,n) is included in Separate artwork. Its legend follows the references.]}
    }
  }
  let record-table(t)={
    pdf.artifact([
      #metadata(t)<submission-plain-table>
      #if main {block(above:6pt,below:6pt)[Unnumbered table is set after the references.]}
    ])
  }
  let deferred-art(kind)=context {
    for (index,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if kind==table and (mode!="artwork" or index>0) { pagebreak(weak:true) }
      let title=block(width:100%,above:8pt,below:5pt,sticky:kind==table,[
        #strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none { item.title }
      ])
      if kind==table { title; item.body } else { if mode=="artwork" {align(center,item.body)}; title }
      if item.translated!=none { block(item.translated) }
      if item.note!=none { block(item.note) }
      item.footnotes
    }
  }
  let print-body() = {
    show figure.where(kind:table): f=>if main {record-art(f)} else {f}
    show figure.where(kind:image): f=>if main {record-art(f)} else {f}
    show table:t=>if main {record-table(t)} else {t}
    field([Introduction],s("introduction"))
    let content=s("body")
    let items=if has(content) {content.at("children",default:(content,))} else {()}
    let is-method(el)=el.func()==heading and el.at("body",default:none) in ([Methods],[METHODS],[Materials and Methods],[Materials and methods],[Material and Methods],[Material & Methods],[Materials & Methods])
    let ai-note()=if has(s("ai-disclosure")) {s("ai-disclosure");parbreak()}
    if has(s("methods")) {
      heading[Materials and Methods]
      s("methods")
      parbreak()
      ai-note()
    }
    if has(content) {
      if items.any(is-method) and not has(s("methods")) {
        let first=items.position(is-method)
        let level=items.at(first).depth
        let next=range(first+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).depth<=level)
        let end=if next==none {items.len()} else {next}
        items.slice(0,end).join()
        ai-note()
        items.slice(end).join()
      } else {content}
      parbreak()
    }
    if not has(s("methods")) and not items.any(is-method) and has(s("ai-disclosure")) {
      heading[Materials and Methods]
      ai-note()
    }
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Limitations],s("limitations"),level:2)
    field([Conclusion],s("conclusions"))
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
  show footnote.entry: e=>context {
    if mode!="artwork" or not query(<artwork-suppressed-note>).any(m=>m.value==e.note.location()) {e}
  }
  let artwork() = {
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak): _=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<artwork-suppressed-note>])}
      show figure.where(kind:table):record-art
      show figure.where(kind:image):record-art
      show table:record-table
      for k in ("introduction","methods","body","results","discussion","limitations","conclusions") {
        if has(s(k)) {s(k)}
      }
    }
    deferred-art(table)
    context for t in query(<submission-plain-table>) {pagebreak(weak:true);t.value}
    if has(s("tables")) {pagebreak(weak:true);s("tables");parbreak()}
    deferred-art(image)
    if has(s("figures")) {pagebreak(weak:true);s("figures");parbreak()}
    field([Figure legends],s("figure-legends"))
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
    if main {
      {show figure.where(kind:image):record-art
        if has(s("figures")) {s("figures")}
      }
      if has(s("bibliography")) or has(s("bib_manual")) {pagebreak(weak:true)}
      refs()
      deferred-art(table)
      context for item in query(<submission-plain-table>) {pagebreak(weak:true);item.value}
      if has(s("tables")) {pagebreak(weak:true);s("tables");parbreak()}
      deferred-art(image)
      field([Figure legends],s("figure-legends"))
    } else {
      refs()
      if has(s("tables")) {pagebreak(weak:true);s("tables");parbreak()}
      if has(s("figures")) {pagebreak(weak:true);s("figures");parbreak()}
      field([Figure legends],s("figure-legends"))
    }
    if has-supp {
      if mode=="complete" { heading[Supplementary material]; supplements() }
      else { block(above:8pt)[Submit supplementary material separately.] }
    }
  }
}
