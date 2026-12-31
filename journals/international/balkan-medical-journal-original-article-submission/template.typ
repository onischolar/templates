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
  let named=not meta.is_blind and mode in ("main","complete","title-page","cover","text-only","abstract")
  let authors=if named {meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=14.3pt
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:20pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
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
  show footnote.entry:set text(size:11pt)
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
  let title-line(t:meta.title)=if has(t) {block(width:100%,below:12pt,sticky:true,text(size:11pt,weight:"bold",t))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(weak:true)
    heading(numbering:none,[References])
    if has(s("bibliography")) {render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead)}
    else {s("bib_manual")}
  }
  let author-page()={
    title-line()
    if named{
      for a in authors{
        [#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("1",orgs.position(v=>v==u)+1)).join(","))}]
        parbreak()
        pair([Email],a.at("email",default:""))
        pair([ORCID],a.at("orcid",default:""))
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("1",i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Corresponding author],a.name);pair([Email],a.at("email",default:""))}
      for (label,key) in (([Postal address],"correspondence_address"),([Telephone],"correspondence_phone"),([Fax],"correspondence_fax"),([Running head],"short_title"),([Word count],"word_count"),([Figures],"figure_count"),([Tables],"table_count"),([Abstract word count],"abstract_word_count"),([References],"reference_count"),([Presentation history],"presentation")){pair(label,g(key))}
      if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
      field([Acknowledgements],s("acknowledgements"));field([Funding],s("funding"));field([Competing interests],s("competing-interests"))
    }
  }
  let abstracts()={
    let conclusion=("abstract-conclusion","abstract-conclusions").map(s).filter(has).join([ ])
    let groups=(([Background],"abstract-background"),([Aims],"abstract-objective"),([Study Design],"abstract-design"),([Methods],"abstract-methods"),([Results],"abstract-results"),([Conclusion],"abstract-conclusion"))
    if has(s("abstract")) or groups.any(v=>has(s(v.last()))) or has(conclusion){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,key) in groups{pair(label,if key=="abstract-conclusion"{conclusion}else{s(key)})}
    }
    pair([Trial registration],g("trial_registration"));if named{pair([Funding],s("abstract-trial-funding"))}
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
  }
  let declarations()={
    if not named{
      field([Competing interests],s("competing-interests-blind"))
      field([Data sharing],s("data-availability-blind"))
    }else{field([Author contributions],s("author-contributions"));field([Data sharing],s("data-availability"))}
    if has(s("ai-disclosure")){field([AI disclosure],s("ai-disclosure"))}
    else if g("ai_status")=="none"{field([AI disclosure],[No generative AI was used.])}
  }
  let method-disclosure()={
    field([AI used in the research],s("ai-methods"),level:2)
    field([Ethical approval],s(if meta.is_blind{"ethics-blind"}else{"ethics"}),level:2)
    field([Informed consent],s(if meta.is_blind{"consent-blind"}else{"consent"}),level:2)
    field([Consent for publication],s(if meta.is_blind{"consent-publication-blind"}else{"consent-publication"}),level:2)
  }
  let narrative()={
    let body=s("body")
    let nodes=if has(body) {body.at("children",default:(body,))}else{()}
    let groups=(([Introduction],"introduction",([Introducción],[Introduction])),([Methods],"methods",([Métodos],[Methods],[Materiales y métodos],[Material y métodos],[Pacientes y métodos],[Materials and Methods],[Patients and Methods])),([Results],"results",([Resultados],[Results])),([Discussion],"discussion",([Discusión],[Discussion])),([Limitations],"limitations",([Limitaciones],[Limitations])),([Conclusions],"conclusions",([Conclusiones],[Conclusions])))
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in d.at(2)))
    let emit(i)={
      field(groups.at(i).first(),s(groups.at(i).at(1)))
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
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,group:group))<art-item>])
  }
  let raw-data(t,group)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none,group:group))<art-item>])
  let capture(c,source-only:false,group:0)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
      art-data(f,group)
      let num=if f.numbering!=none {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
      if not source-only {block(above:6pt,below:6pt,[Insert #f.supplement #num here. #if f.kind==table{[The table follows the references.]}else{if complete{[The figure follows the references.]}else{[The image is supplied in Separate artwork.]}}])}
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
      let title=if item.numbering!=none and item.n!=none {block(width:100%,below:5pt,sticky:kind==table or item.kind==table,[#strong[#caption-label #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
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
  let cover-body()={
      field([Cover letter],s("cover-letter"))
      field([Novelty and scientific value],s("novelty"))
      field([Originality declaration],s("originality"))
      field([Ethics and consent],s("ethical-disclosure"))
      if mode=="cover"{field([Ethical approval],s("ethics"));field([Informed consent],s("consent"));field([Data availability],s("data-availability"))}
      field([Additional declarations],s("cover-declaration"))
      if mode=="cover"{field([Author contributions],s("author-contributions"))}
  }
  if mode=="title-page"{author-page()}
  else if mode=="cover"{
    author-page()
    if named{
      cover-body()
    }
  }
  else if mode=="supplement"{title-line();supplementary();refs()}
  else if mode=="abstract"{title-line();abstracts()}
  else if mode=="graphical-abstract"{title-line();s("graphical-abstract")}
  else if mode in ("artwork","tables"){capture(place-art(narrative()),source-only:true);replay(kind:if mode=="tables"{table}else{image})}
  else{
    if named{author-page();pagebreak(weak:true)}
    title-line()
    if complete {abstracts()}else if ("abstract","abstract-background","abstract-objective","abstract-design","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions").any(k=>has(s(k))) or meta.keywords_list.len()>0{block(width:100%,above:6pt,below:6pt,[The abstract and keywords are entered in the submission system.])}
    capture(place-art(narrative()))
    declarations()
    refs()
    replay(kind:table)
    if not complete{figure-legends()}else{field([Figure legends],s("figure-legends"))}
    if complete{replay(kind:image)}
    if has(s("graphical-abstract")){if complete{pagebreak(weak:true);field([Graphical abstract],s("graphical-abstract"))}else{block([The graphical abstract is submitted separately.])}}
    if supplied{if complete{pagebreak(weak:true);supplementary()}else{block(width:100%,above:6pt,below:6pt,[Supplementary material is supplied separately.])}}
    if named and ("cover-letter","novelty","originality","ethical-disclosure","cover-declaration").any(k=>has(s(k))){if complete{cover-body()}else{block(width:100%,above:6pt,below:6pt,[The cover letter is supplied separately.])}}
  }
}
