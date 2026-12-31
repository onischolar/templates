#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let ms=meta.lang_code=="ms"
  let t(m,e)=if ms {m} else {e}
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=meta.at("document_mode",default:"main")
  let named=not meta.is_blind
  let authors=if named {meta.authors} else {()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:meta.lang_code)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:0pt)
  let field(label,v)=if has(v) {
    heading(numbering:none,label)
    v
    parbreak()
  }
  let pair(label,v)=if has(v) {
    parbreak()
    [#strong(label) #v]
    parbreak()
  }
  show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:27.6pt,below:lead)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show figure.where(kind:image):set figure(supplement:t([Rajah],[Figure]))
  show figure.where(kind:table):set figure(supplement:t([Jadual],[Table]))
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show figure.caption:set align(left)
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:3pt)
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:bottom+right)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"page",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers")!=false
  set heading(numbering:"1.1.")
  let author-name(i,a)={
    let families=g("author_surnames").split(";").map(str.trim)
    let family=if i < families.len() and has(families.at(i)){families.at(i)}else{a.name.split(" ").last()}
    let norm(v)=lower(v.replace("İ","i")).replace("ı","i")
    let chars=a.name.clusters()
    let count=family.clusters().len()
    if has(family) and count<=chars.len() and norm(chars.slice(chars.len() - count).join(""))==norm(family){
      chars.slice(0,chars.len() - count).join("")+upper(family)
    }else{a.name}
  }
  let title-line(c)=if has(c){block(width:100%,sticky:true,below:lead,align(left,strong(c)))}
  let title-page()={
    title-line(meta.title)
    if named {
      let names=authors.enumerate().map(((i,a))=>[#author-name(i,a)#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}])
      if names.len()>0{strong(names.join(", "));parbreak()}
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Correspondence:],a.at("email",default:""))}
      for a in authors.filter(a=>has(a.at("orcid",default:""))){pair([ORCID:],a.orcid)}
      field([Acknowledgments and disclaimers],s("acknowledgements"))
      field([Funding],s("funding"))
      field([Conflict of interest],s("competing-interests"))
    }
  }
  if mode=="title-page"{title-page();return}
  if mode=="complete" and named{title-page();pagebreak(weak:true)}
  if mode=="main" and named{title-page()}else{title-line(meta.title)}
  if has(s("abstract")) or ("abstract-background","abstract-methods","abstract-results","abstract-conclusion").any(k=>has(s(k))){
    heading(numbering:none,[Abstract])
  }
  if has(s("abstract")){s("abstract");parbreak()}
  for (label,key) in (([Background/aim:], "abstract-background"),([Materials and methods:], "abstract-methods"),([Results:], "abstract-results"),([Conclusion:], "abstract-conclusion")){pair(label,s(key))}
  let words=meta.at("keywords_list",default:())
  if words.len()>0{let w=words.map(lower);let c=w.first().clusters();if c.len()>0{w.at(0)=upper(c.first())+c.slice(1).join("")};pair([Key words:],w.join(", "))}
  let art-data(f,group)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,label:f.at("label",default:none),body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,group:group))<art-item>])
  }
  let raw-data(tbl,group)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:t([Jadual],[Table]),label:none,body:tbl,title:none,translated:none,note:none,footnotes:none,group:group))<art-item>])
  show ref:r=>context {
    let data=query(<art-item>).map(m=>m.value).find(v=>v.label==r.target)
    if data!=none and query(<art-item>).map(m=>m.value).filter(v=>v.kind==data.kind and v.n!=none).len()==1{link(r.target,data.supplement)}else{r}
  }
  let capture(c,group:0)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
      art-data(f,group)
      let num=if f.numbering!=none and query(<art-item>).map(m=>m.value).filter(v=>v.kind==f.kind and v.n!=none).len()!=1 {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
      block(above:6pt,below:6pt,[#t([Letakkan], [Insert]) #f.supplement #num #t([di sini], [here])])
    }
    show table:tbl=>{raw-data(tbl,group);pdf.artifact(block(above:6pt,below:6pt,t([Letakkan jadual di sini], [Insert table here])))}
    c
  }
  let replay(kind:none,legend:false,fresh:true,group:none)=context {
    for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>(kind==none or v.kind==kind) and (group==none or v.group==group)).enumerate() {
      if fresh {pagebreak(weak:true)}
      let caption-label=item.supplement
      let title=if item.numbering!=none and item.n!=none {block(width:100%,above:if item.kind==image {5pt}else{0pt},below:5pt,sticky:kind==table or item.kind==table,[#strong[#caption-label#if query(<art-item>).map(m=>m.value).filter(v=>v.kind==item.kind and v.n!=none).len()!=1 {[ #numbering(item.numbering,item.n)]}.] #if item.title!=none {item.title}])} else {item.title}
      if item.kind==table {title}
      if not legend {if item.kind==table {item.body} else {align(center,item.body)}}
      if item.kind==image {title}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
      item.footnotes
    }
  }
  let method-disclosures()={
    pair([Ethical approval:],s(if meta.is_blind{"ethics-blind"}else{"ethics"}))
    pair([Informed consent:],s(if meta.is_blind{"consent-blind"}else{"consent"}))
  }
  if has(s("body")){
    let nodes=s("body").at("children",default:(s("body"),))
    let hpos=nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in ([Methods],[Materials and methods],[Materials and Methods],[Material and methods],[Method]))
    let end=if hpos==none {none}else{range(hpos + 1,nodes.len()).find(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:nodes.at(i).at("level",default:1))==1)}
    let c={
      for (i,e) in nodes.enumerate(){if i==end{method-disclosures()};e}
      if end==none{method-disclosures()}
    }
    capture(c)
  }else{method-disclosures()}
  if named{field([Author contributions],s("author-contributions"));field([Pre-print server/online repository],s("preprint"))}
  field([Declaration of Generative AI and AI-assisted technologies],s("ai-disclosure"))
  field([Data availability statement],s(if meta.is_blind{"data-availability-blind"}else{"data-availability"}))
  if meta.is_blind{field([Conflict of interest],s("competing-interests-blind"))}
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none,t([RUJUKAN],[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:12.7mm)}else{s("bib_manual")}
  }
  if has(s("figures")){capture(s("figures"),group:1)}
  if has(s("tables")){capture(s("tables"),group:1)}
  replay()
  if has(s("appendix")) {
    pagebreak(weak:true)
    set heading(numbering:"A.1",supplement:t([Lampiran],[Appendix]))
    counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,sticky:true,align(left,context [#t([Lampiran],[Appendix]) #counter(heading).display(h.numbering) #h.body]))
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    let nodes=s("appendix").at("children",default:(s("appendix"),))
    for el in nodes {
      if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1 {reset()}
      el
    }
  }
}
