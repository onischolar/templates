#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("consent", meta.at("anonymous_consent", default: "")), ("consent-publication", meta.at("anonymous_consent_publication", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: "")), ("patient-public-involvement", meta.at("anonymous_ppi", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=meta.at("document_mode",default:"complete")
  let complete=mode=="complete"
  let main=mode=="main"
  let named=not meta.is_blind and mode in ("main","complete","cover-letter")
  let authors=if named {meta.authors} else {()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt+3pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:15.6pt+12pt,below:15.6pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,above:27.6pt,below:15.6pt,sticky:true,upper(if h.numbering!=none{[#h.supplement #context numbering(h.numbering,..counter(heading).at(h.location())): #h.body]}else{h.body}))
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(weight:"regular",style:"italic")
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set figure(gap:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  let field(label,value,level:1)=if has(value) {
    heading(level:level,numbering:none,label)
    value
    parbreak()
  }
  let pair(label,value)=if has(value) {[*#label:* #value];parbreak()}
  let title-top()=if has(meta.title) {block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
    else {s("bib_manual")}
  }
  let appendices()=context {
    let doc=s("appendix")
    if not has(doc) {return}
    let saved=(counter(heading),counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)).map(c=>(c,c.get()))
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    let parts=doc.at("children",default:(doc,))
    let arm=0
    if not parts.any(e=>e.func()==heading and e.depth==1) {heading[Additional material]}
    for el in parts {
      if el.func()==heading and el.depth==1 {
        arm+=1
        for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)) {c.update(0)}
        el
      } else {
        let n=calc.max(arm,1)
        set figure(numbering:i=>numbering("A.1",n,i))
        set math.equation(numbering:i=>[(#numbering("A.1",n,i))])
        el
      }
    }
    for (c,n) in saved {c.update(n)}
  }
  let title-page()={
    title-top()
    pair([Article type],if g("article_type")=="systematic-review"{[Systematic review]}else if g("article_type")=="short-report"{[Short report]}else if g("article_type")=="special-communication"{[Special communication]}else{[Original research]})
    if named {
      authors.map(a=>[#a.name#if units(a).len()>0 {super(units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1)).join(","))}]).join(parbreak())
      parbreak()
      orgs.enumerate().map(((i,u))=>[#super(numbering("a",i+1)) #u]).join(parbreak())
      parbreak()
      for a in authors{
        for (label,k) in (([Present address],"present_address"),([ORCID],"orcid")){if has(a.at(k,default:"")){pair(label,[#a.name: #a.at(k)])}}
      }
      pair([Collaborative group],g("group_author"))
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{contacts=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      for a in contacts {
        for (label,k) in (([Corresponding author],"name"),([Email],"email"),([Postal address],"address")){pair(label,a.at(k,default:""))}
      }
      for (label,k) in (([Correspondence address],"correspondence_address"), ([Telephone],"correspondence_phone"), ([Main text word count],"word_count"), ([Abstract word count],"abstract_word_count"), ([Figures and tables],"figure_table_count"),) {pair(label,g(k))}
    }
  }
  let abs-labs=if g("article_type")=="systematic-review"{((("abstract-objective","abstract-background"),[Objective]),(("abstract-data-sources",),[Data sources]),(("abstract-study-selection",),[Study selection]),(("abstract-data-extraction",),[Data extraction]),(("abstract-data-synthesis","abstract-methods","abstract-results"),[Data synthesis]),(("abstract-conclusion","abstract-conclusions"),[Conclusions]))}
  else{((("abstract-background","abstract-objective"),[Background]),(("abstract-aim",),[Aim]),(("abstract-trial-design",),[Trial design]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions"),[Conclusions]))}
  let abstract-block()={
    let special=g("article_type")=="special-communication"
    if has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))) {
      heading(numbering:none)[Abstract]
      if special{if has(s("abstract")){s("abstract");parbreak()};for (keys,label) in abs-labs{for k in keys{if has(s(k)){s(k);parbreak()}}}}
      else{for (keys,label) in abs-labs {let values=keys.map(s).filter(has);if label==abs-labs.first().last() and has(s("abstract")){values.insert(0,s("abstract"))};pair(label,values.join([ ]))}}
      let used=abs-labs.map(x=>x.first()).flatten()
      for k in ("abstract-aim","abstract-trial-design","abstract-data-sources","abstract-study-selection","abstract-data-extraction","abstract-data-synthesis"){if k not in used and has(s(k)){s(k);parbreak()}}
    }
    if named{pair([Trial registration],g("trial_registration"))}
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
    let short=g("article_type")=="short-report"
    let keys=if short{(([What is already known on this subject?],"key-known"),([What important gaps in knowledge exist on this topic],"key-gaps"),([What this study adds],"key-adds"),([How this study might affect research, practice or policy],"key-implications"))}else{(([What is already known on this topic],"key-known"),([What this study adds],"key-adds"),([How this study might affect research, practice or policy],"key-implications"),([Gaps in knowledge],"key-gaps"))}
    if has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))) or keys.any(x=>has(s(x.last()))){heading(numbering:none,if special or short{[What this paper adds]}else{[Key messages]});for (label,key) in keys{if (short and key!="key-implications" or not short and not special and key!="key-gaps") or has(s(key)){heading(numbering:none,level:2,label);s(key);parbreak()}}}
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
  set footnote.entry(separator:none) if mode in ("figures-file","tables-file")
  show footnote.entry:e=>context if mode not in ("figures-file","tables-file") or not query(<art-source-note>).any(m=>m.value==e.note.location()) {e}
  let record(f)=context {
    art-data(f)
    let number=if f.numbering!=none {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
    block(width:100%,above:6pt,below:6pt,align(left,[#f.supplement #number is supplied separately; the legend follows the references.]))
  }
  let figure-legends()=context {
    let items=query(<art-item>).map(m=>m.value).filter(v=>v.kind==image)
    if items.len()>0 or has(s("figure-legends")) {
      pagebreak(weak:true)
      heading(numbering:none)[Figure legends]
      for item in items {draw(item,legend:true)}
      if has(s("figure-legends")) {s("figure-legends")}
    }
  }
  let methods-notes()={
    field([Ethics approval],s("ethics"),level:2)
    field([Informed consent],s("consent"),level:2)
    let pp=if has(s("patient-public-involvement")){s("patient-public-involvement")}else if named{g("ppi_statement")}else{none}
    field([Patient and public involvement],pp,level:2)
  }
  let text-body()={
    let body=s("body")
    let parts=if has(body) {body.at("children",default:(body,))} else {()}
    let defs=(
      ([Introduction],"introduction",([Introduction],[INTRODUCTION])),
      ([Methods],"methods",([Methods],[Materials and Methods],[Materials and methods],[Patients and Methods])),
      ([Results],"results",([Results],[RESULTS])),
      ([Discussion],"discussion",([Discussion],[DISCUSSION])),
      ([Limitations],"limitations",([Limitations],[LIMITATIONS])),
      ([Conclusion],"conclusions",([Conclusion],[Conclusions],[CONCLUSION])),
    )
    let indices=defs.map(d=>parts.position(e=>e.func()==heading and e.depth==1 and e.body in d.at(2)))
    let content-of(i)={
      s(defs.at(i).at(1))
      parbreak()
    }
    for i in range(2) {
      if indices.at(i)==none and has(s(defs.at(i).at(1))) {heading(defs.at(i).first());content-of(i);if i==1{methods-notes()}}
    }
    let in-methods=false
    for (i,el) in parts.enumerate() {
      if el.func()==heading and el.depth==1{if in-methods{methods-notes()};in-methods=i==indices.at(1)}
      el
      if i in indices {content-of(indices.position(v=>v==i))}
    }
    if in-methods{methods-notes()}
    if indices.at(1)==none and not has(s("methods")) and has(body) {heading[Methods];methods-notes()}
    for i in range(2,defs.len()) {
      if indices.at(i)==none and has(s(defs.at(i).at(1))) {heading(defs.at(i).first());content-of(i);if i==1{methods-notes()}}
    }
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
  let separate-art(kind)={
    pdf.artifact({
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):_=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<art-source-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):art-data
      show table:raw-data
      place-tables(text-body())
      if has(s("figures")) {s("figures")}
    })
    context for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if i>0 {pagebreak(weak:true)}
      draw(item)
    }
    if kind==image and has(s("figure-legends")) {block(above:8pt,s("figure-legends"))}
  }
  let has-supp=("appendix","supplementary","supplementary-references").any(k=>has(s(k)))
  let supplements()={
    appendices()
    field([Supporting information],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  if mode=="figures-file" {separate-art(image)}
  else if mode=="tables-file" {separate-art(table)}
  else if mode=="supplement" {title-top();supplements();refs()}
  else if mode=="cover-letter" {title-top();field([Cover letter],s("cover-letter"))}
  else {
    title-page()
    if named and (has(meta.title) and ("abstract","body","introduction","methods","results","discussion").any(k=>has(s(k))) or abs-labs.any(x=>x.first().any(k=>has(s(k))))) {pagebreak(weak:true)}
    abstract-block()
    {
      show figure.where(kind:image):f=>if complete {f} else {record(f)}
      place-tables(text-body())
    }
    if named {
      for (label,key) in (([Collaborative group members],"collaborators"),([Funding],"funding"),([Declaration of competing interest],"competing-interests"),([Conflict of interest],"conflict-of-interest"),([CRediT authorship contribution statement],"credit"),([Author contributions],"author-contributions")) {field(label,s(key))}
    }
    let data=if has(s("data-availability")){s("data-availability")}else if named{g("data_statement")}else{none}
    if has(data) or ("body","introduction","methods","results","discussion").any(k=>has(s(k))){heading(numbering:none)[Data availability statement];data;parbreak()}
    for (label,key) in (([Consent for publication],"consent-publication"),([Provenance and peer review],"provenance"),([AI disclosure],"ai-disclosure")) {field(label,s(key))}
    if main and has(s("figures")) {
      show figure.where(kind:image):record
      s("figures")
    }
    if named {field([Acknowledgements],s("acknowledgements"));field([Author reflexivity statement],s("author-reflexivity"))}
    refs()
    if not complete {figure-legends()}
    if complete {for (label,key) in (([Figure legends],"figure-legends"),([Figures],"figures")) {field(label,s(key))}}
    if has-supp {
      if complete {supplements()}
      else {block(above:8pt)[#if has(s("appendix")){[Appendix and supporting content]}else{[Supporting content]} is supplied as a separate supplementary file.]}
    }
    if named and has(s("cover-letter")) {
      if complete {field([Cover letter],s("cover-letter"))}
      else {block(above:8pt)[The cover letter is supplied separately.]}
    }
  }
}
