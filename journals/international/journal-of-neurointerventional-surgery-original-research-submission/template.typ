#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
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
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,lang:"en",region:"GB",size:12pt,top-edge:1em,bottom-edge:0pt)
  let lead=8pt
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
  let abstract-labs=((("abstract-background","abstract-objective",),[Background]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions",),[Conclusion]),)
  let abs-present=has(s("abstract")) or abstract-labs.any(x=>x.first().any(k=>has(s(k))))
  let abstract-block()={
    if abs-present {
      heading[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      for (keys,label) in abstract-labs {
        let values=keys.filter(k=>has(s(k))).map(s)
        if values.len()>0 { pair(label,values.join([ ])) }
      }
    }
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
  }
  let title-page()={
    title-top()
    if named {
      let degrees=meta.at("author_degrees",default:"").split(";")
      for (i,a) in authors.enumerate() {
        let degree=degrees.at(i,default:"")
        [#a.name#if has(degree) {[, #degree]}#if units(a).len()>0 {super(units(a).map(u=>numbering("1",affiliations.position(v=>v==u)+1)).join(","))}]
        parbreak()
      }
      for (i,u) in affiliations.enumerate() { [#super(numbering("1",i+1)) #u];parbreak() }
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0 {contacts=authors.filter(a=>has(a.at("email",default:"")))}
      for a in contacts {
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
        pair([Postal address],meta.at("correspondence_address",default:""))
        pair([Telephone],meta.at("correspondence_phone",default:""))
      }
      for (label,key) in (([Running title],"running_title"),([Text word count],"word_count"),([Abstract word count],"abstract_word_count"),) {pair(label,meta.at(key,default:""))}
      for (label,key) in (([Author contributions],"author-contributions"),([Funding],"funding"),([Competing interests],"competing-interests"),([Conflict of interest],"conflict-of-interest"),([Ethics approval],"ethics"),([Consent],"consent"),([Acknowledgments],"acknowledgements"),([Data availability],"data-availability"),([CRediT],"credit"),) {field(label,s(key))}
    }
  }
  let paragraphs(c,art:false)=if c==none{()}else{c.at("children",default:(c,)).fold(([],),(out,el)=>if el.func()==parbreak {out+([],)} else if art and ((el.has("child") and el.child.func()==(context none).func()) or el.func() in (figure,table)) {out.slice(0,-1)+(out.last()+el,[],)} else {out.slice(0,-1)+(out.last()+el,)}).filter(c=>c!=[])}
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
  let print-body()={
    field([Introduction],s("introduction"))
    let method-notes()={
      if not named {pair([Ethical approval],s("anonymous-ethics"));pair([Informed consent],s("anonymous-consent"))}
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
  }
  let declaration-tail()={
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
  let art-data(f)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<art-item>])
  }
  let raw-data(t)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>])
  let draw(item,legend:false)={
    let title=if item.n!=none and item.numbering!=none {block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
    if item.kind==table {title}
    if not legend {if item.kind==table {item.body} else {align(center,item.body)}}
    if item.kind==image {title}
    if item.translated!=none {block(item.translated)}
    if item.note!=none {block(item.note)}
    item.footnotes
  }
  set footnote.entry(separator:none) if mode=="artwork"
  show footnote.entry:e=>context if mode!="artwork" or not query(<art-source-note>).any(m=>m.value==e.note.location()) {e}
  let artwork-file()={
    pdf.artifact({
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<art-source-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):art-data
      show table:raw-data
      place-tables(print-body())
      if has(s("figures")) {s("figures")}
    })
    context for (i,item) in query(<art-item>).map(m=>m.value).enumerate() {
      if i>0 {pagebreak(weak:true)}
      draw(item)
    }
    field([Figure legends],s("figure-legends"))
  }
  let has-supp=("appendix","supplementary","supplementary-references").any(k=>has(s(k)))
  if mode=="cover" {title-page();field([Cover letter],s("cover-letter"))}
  else if mode=="title-page" {title-page()}
  else if mode=="supplement" {heading[Supplementary material];supplements();refs()}
  else if mode=="artwork" {artwork-file()}
  else {
    title-page()
    abstract-block()
    for (label,key) in (([What is already known on this topic],"key-already-known"),([What this study adds],"key-study-adds"),([How this study might affect research, practice or policy],"key-impact")) {field(label,s(key),level:2)}
    if abs-present and ("body","introduction","methods","results","discussion").any(k=>has(s(k))) {pagebreak(weak:true)}
    place-tables(print-body())
    declaration-tail()
    if has(s("figures")) {s("figures")}
    refs()
    field([Figure legends],s("figure-legends"))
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
