#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let g(k)=meta.at(k,default:"")
  let mode=meta.at("document_mode",default:"main")
  let complete=mode=="complete"
  let named=not meta.is_blind and mode in ("main","complete","title-page","cover","final")
  let authors=if named {meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:0pt,justify:true,leading:lead,spacing:lead)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"page",number-margin:left,number-align:right,number-clearance:10pt) if meta.at("line_numbers",default:true) and mode in ("main","complete","final")
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:20pt,below:lead,sticky:true)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:5).or(heading.where(level:6)):set text(weight:"regular")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:(x:5pt,y:6pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let field(label,value,level:1)=if has(value) {
    heading(level:level,numbering:none,label)
    value
    parbreak()
  }
  let pair(label,value)=if has(value) {
    [*#label:* #value]
    parbreak()
  }
  let title-line(t:meta.title)=if has(t) {block(width:100%,below:12pt,sticky:true,text(size:12pt,weight:"bold",t))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(weak:true)
    heading(numbering:none,[References])
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else {s("bib_manual")}
  }
  let author-page()={
    align(center,title-line())
    if named {
      let family=g("author_surnames").split(";").map(str.trim)
      let family-name(i,a)=if i < family.len() and has(family.at(i)){family.at(i)}else{a.name.split(" ").last()}
      let printed-name(i,a)={
        let surname=family-name(i,a)
        let norm(v)=lower(v.replace("İ","i")).replace("ı","i")
        let chars=a.name.clusters()
        let count=surname.clusters().len()
        if has(surname) and count<=chars.len() and norm(chars.slice(chars.len() - count).join(""))==norm(surname){
          chars.slice(0,chars.len() - count).join("")+upper(surname)
        }else{a.name}
      }
      let names=authors.enumerate().map(((i,a))=>[#printed-name(i,a)#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}])
      align(center,strong(names.join(", ")))
      for (i,u) in orgs.enumerate(){align(center,[#super(str(i+1)) #u]);parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Correspondence],a.name);pair([Email],a.at("email",default:""));pair([Address],a.at("address",default:""))}
      for a in authors.filter(a=>has(a.at("orcid",default:""))){pair([ORCID],[#a.name: #if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid}])}
      if mode!="final"{field([Acknowledgment and/or disclaimers],s("acknowledgements"));field([Author contributions],s("author-contributions"));field([Pre-print server/online repository],s("preprint"));field([Conflict of interest],s("competing-interests"))}
    }
  }
  let abstracts()={
    let parts=(([Background/aim], "abstract-background"),([Materials and methods],"abstract-methods"),([Results],"abstract-results"),([Conclusion],"abstract-conclusion"))
    if has(s("abstract")) or parts.any(x=>has(s(x.last()))) {
      align(center,heading(numbering:none,[Abstract]))
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,key) in parts{pair(label,s(key))}
    }
    if meta.keywords_list.len()>0{
      let words=meta.keywords_list.map(lower)
      let parts=words.first().clusters()
      if parts.len()>0{words.at(0)=upper(parts.first())+parts.slice(1).join("")}
      pair([Key words],words.join(", "))
    }
  }
  let declarations()={
    if mode=="final" and named{field([Acknowledgments],s("acknowledgements"));field([Author contributions],s("author-contributions"));field([Pre-print server/online repository],s("preprint"));field([Conflict of interest],s("competing-interests"))}
    if not named{field([Conflict of interest],s("competing-interests-blind"));field([Pre-print server/online repository],s("preprint-blind"))}
    field([Data availability statement],s(if meta.is_blind{"data-availability-blind"}else{"data-availability"}))
    if has(s("ai-disclosure")){field([Declaration of Generative AI and AI-assisted technologies],s("ai-disclosure"))}
    else if g("ai_status")=="none"{field([Declaration of Generative AI and AI-assisted technologies],[The authors declare that no generative AI was used.])}
    if named{field([Funding],s("funding"))}
    field([Informed consent],s(if meta.is_blind{"consent-blind"}else{"consent"}))
  }
  let method-disclosure()={field([Ethical approval],s(if meta.is_blind{"ethics-blind"}else{"ethics"}),level:2)}
  let narrative()={
    let body=s("body")
    let nodes=if has(body) {body.at("children",default:(body,))}else{()}
    let groups=(([Introduction],"introduction",([Introducción],[Introduction])),([Materials and methods],"methods",([Métodos],[Methods],[Materiales y métodos],[Material y métodos],[Pacientes y métodos],[Materials and Methods],[Materials and methods],[Material and methods],[Patients and Methods])),([Results],"results",([Resultados],[Results])),([Discussion],"discussion",([Discusión],[Discussion])),([Limitations],"limitations",([Limitaciones],[Limitations])),([Conclusions],"conclusions",([Conclusiones],[Conclusions])))
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in d.at(2)))
    let emit(i)={
      if has(s(groups.at(i).at(1))){heading(groups.at(i).first());s(groups.at(i).at(1));parbreak()}
      if i==1 {method-disclosure()}
    }
    for i in range(2) {
      if idx.at(i)==none and has(s(groups.at(i).at(1))) {emit(i)}
    }
    let method-end=if idx.at(1)!=none{
      range(idx.at(1)+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:nodes.at(j).at("level",default:1))==1)
    }else{none}
    for (i,e) in nodes.enumerate() {
      if method-end==i{method-disclosure()}
      e
      if i in idx {
        let n=idx.position(v=>v==i)
        s(groups.at(n).at(1))
        parbreak()
      }
    }
    if (idx.at(1)!=none and method-end==none) or (idx.at(1)==none and not has(s("methods"))) {method-disclosure()}
    for i in range(2,groups.len()) {
      if idx.at(i)==none and has(s(groups.at(i).at(1))) {emit(i)}
    }
  }
  let supplied=("appendix","supplementary","supplementary-references").any(k=>has(s(k)))
  let supplementary()={
    let doc=s("appendix")
    if has(doc) {
      set heading(numbering:"A.1",supplement:[Appendix])
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1) {heading[ #[Appendix]]}
      for e in nodes {
        if e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 {
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(part,1)
          set figure(numbering:n=>numbering("A.1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
          e
        }
      }
    }
    field([Supplementary material],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  let paragraphs(c,art:false)=if not has(c){()}else{c.at("children",default:(c,)).fold(([],),(out,el)=>if el.func()==parbreak {out+([],)} else if art and ((el.has("child") and el.child.func()==(context none).func()) or el.func() in (figure,table)){out.slice(0,-1)+(out.last()+el,[],)} else {out.slice(0,-1)+(out.last()+el,)}).filter(c=>c!=[])}
  let references(c)={
    if not has(c){return ()}
    if c.func()==ref {return (c.target,)}
    let children=c.at("children",default:())
    if c.has("body") {children.push(c.body)}
    if c.has("child") {children.push(c.child)}
    children.map(references).flatten()
  }
  let art-chunk(i,c)={
    show figure:f=>[#if f.has("label"){pdf.artifact([#metadata((i,f.label))<source-art-position>])}#f]
    c
    parbreak()
  }
  let place-art(c)=context {
    let chunks=("tables","figures").map(s).filter(has).map(v=>paragraphs(v,art:true)).flatten().enumerate().map(((i,c))=>art-chunk(i,c))
    let labels=query(<source-art-position>).map(m=>m.value)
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
  let art-data(f,group)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,label:f.at("label",default:none),body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,group:group))<art-item>])
  }
  let raw-data(t,group)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],label:none,body:t,title:none,translated:none,note:none,footnotes:none,group:group))<art-item>])
  show ref:r=>context {
    let data=query(<art-item>).map(m=>m.value).find(v=>v.label==r.target)
    if data!=none and query(<art-item>).map(m=>m.value).filter(v=>v.kind==data.kind and v.n!=none).len()==1{link(r.target,data.supplement)}else{r}
  }
  let capture(c,source-only:false,group:0)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
      art-data(f,group)
      let num=if f.numbering!=none and query(<art-item>).map(m=>m.value).filter(v=>v.kind==f.kind and v.n!=none).len()!=1 {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
      if not source-only {block(above:6pt,below:6pt,[#f.supplement #num #if f.kind==table{[follows the references.]}else{[follows the references.]}])}
    }
    show table:t=>{raw-data(t,group);if not source-only{pdf.artifact(block(above:6pt,below:6pt,[The unnumbered table follows the references.]))}}
    if source-only {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(c)
    }else{c}
  }
  set footnote.entry(separator:none) if mode in ("artwork","tables")
  show footnote.entry:e=>context if mode not in ("artwork","tables") or not query(<source-note>).any(m=>m.value==e.note.location()) {e}
  let replay(kind:none,legend:false,fresh:true,group:none)=context {
    for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>(kind==none or v.kind==kind) and (group==none or v.group==group)).enumerate() {
      if fresh and (i>0 or (not legend and mode not in ("artwork","tables"))) {pagebreak(weak:true)}
      let caption-label=item.supplement
      let title=if item.numbering!=none and item.n!=none {block(width:100%,below:5pt,sticky:kind==table or item.kind==table,[#strong[#caption-label#if query(<art-item>).map(m=>m.value).filter(v=>v.kind==item.kind and v.n!=none).len()!=1 {[ #numbering(item.numbering,item.n)]}.] #if item.title!=none {item.title}])} else {item.title}
      if item.kind==table {title}
      if not legend {if item.kind==table {item.body} else {align(center,item.body)}}
      if item.kind==image {title}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
      item.footnotes
    }
  }
  let figure-legends()=context {
    if query(<art-item>).any(m=>m.value.kind==image) or has(s("figure-legends")) {
      pagebreak(weak:true)
      heading(numbering:none,[Figure legends])
      replay(kind:image,legend:true,fresh:false)
      if has(s("figure-legends")) {s("figure-legends")}
    }
  }
  if mode=="title-page"{set page(margin:25mm,numbering:none);author-page()}
  else if mode=="cover"{title-line();if named{field([Cover letter],s("cover-letter"));field([Author contributions],s("author-contributions"))}}
  else if mode=="supplement"{title-line();supplementary();refs()}
  else if mode in ("artwork","tables"){capture(place-art(narrative()),source-only:true);replay(kind:if mode=="tables"{table}else{image})}
  else{
    if named and mode!="final"{page(margin:25mm,numbering:none,{set par.line(numbering:none);author-page()});counter(page).update(1);align(center,title-line())}else if named{author-page()}else{align(center,title-line())}
    abstracts()
    if has(s("abstract")) or meta.keywords_list.len()>0{parbreak()}
    capture(place-art(narrative()))
    declarations()
    refs()
    replay(kind:table)
    if has(s("figure-legends")){field([Figure legends],s("figure-legends"))}
    replay(kind:image)
    if supplied{if complete{pagebreak(weak:true);supplementary()}else{block(width:100%,above:6pt,below:6pt,[Supplementary material is supplied separately. Choose Supplementary material.])}}
    if named and has(s("cover-letter")){if complete{field([Cover letter],s("cover-letter"))}else{block(width:100%,above:6pt,below:6pt,[Choose Cover letter to export the letter.])}}
  }
}
