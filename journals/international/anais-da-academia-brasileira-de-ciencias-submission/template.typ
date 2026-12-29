#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let kind=g("article_kind",d:"article")
  let lead=15.6pt
  let combine(a,b)=if not has(a){b}else if not has(b) or a==b{a}else{a;parbreak();b}
  let safe(k)=if named{combine(s(k),s(k+"-blind"))}else{s(k+"-blind")}
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let statement(k,t)=if has(safe(k)){heading(numbering:none,t);safe(k)}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:20pt,below:12pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"bold",size:11pt)
  show heading.where(level:5):set text(style:"italic",size:11pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  let title-sheet(abstract:true)={
    block(width:100%,above:0pt,below:15pt,sticky:true,align(center,strong(meta.title)))
    if has(g("running_title")){block(width:100%)[#strong[Running title:] #g("running_title")]}
    if named{
      for a in authors{
        block(width:100%,align(center,[#strong(a.name)#if a.at("corresponding",default:false){text("*")}]))
        let units=a.affiliation_list.map(x=>x.name).filter(has)
        if units.len()>0{align(center,units.join("; "))}
        if has(a.at("email",default:"")){align(center,a.email)}
        if has(a.at("orcid",default:"")){align(center,[ORCID: #link("https://orcid.org/"+a.orcid,a.orcid)])}
      }
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()>0{block(width:100%)[#strong[Corresponding author:] #contacts.map(a=>a.name+if has(a.at("email",default:"")){", "+a.email}else{""}).join("; ")]}
    }
    if named and has(g("correspondence_address")){block(width:100%)[#strong[Correspondence address:] #g("correspondence_address")]}
    if abstract and meta.keywords_list.len()>0{block(width:100%)[#strong[Key words:] #meta.keywords_list.join(", ")]}
    if abstract and has(s("abstract")){pagebreak(weak:true);heading(numbering:none)[Abstract];s("abstract")}
  }
  let refs()=if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)
  }
  let marker(x,which:none)=block(width:100%,above:lead,below:lead,align(center,[Insert #x here.#if which==image and mode=="main" and kind!="short"{[ See Figure legends and the Figures export; submit the original image separately.]}]))
  let record(f,external:false,supp:false,keep:false)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=f.counter.at(f.location()).first()
    let name=[#f.supplement #numbering(f.numbering,n)]
    pdf.artifact([#metadata((kind:f.kind,n:n,target:f.at("label",default:none),name:name,external:external,supp:supp,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-entry>])
    if keep{f}
    else if not external and not supp and mode in ("main","complete"){marker(name,which:f.kind)}
  }
  let raw-table(t,external:false,supp:false)=context{
    pdf.artifact([#metadata((kind:table,n:none,target:none,name:[unnumbered table],external:external,supp:supp,body:t,title:none,translated:none,note:none,footnotes:none))<art-entry>#if not external and not supp and mode in ("main","complete"){marker([the unnumbered table])}])
  }
  let structural(c,external:false,supp:false)=if has(c){
    for el in c.at("children",default:(c,)){
      if el.func()==table{raw-table(el,external:external,supp:supp)}else{el}
    }
  }
  let references(c)={
    if c.func()==ref{return(c.target,)}
    if c.has("children"){return c.children.map(references).flatten()}
    if c.has("body"){return references(c.body)}
    if c.has("child"){return references(c.child)}
    ()
  }
  let heading-text(c)={
    if c.has("text"){return c.text}
    if c.has("children"){return c.children.map(heading-text).join("")}
    if c.has("body"){return heading-text(c.body)}
    ""
  }
  let methods(h)=h.func()==heading and lower(heading-text(h.body)) in ("materials and methods","materials & methods","methods","methodology")
  let body-with-markers(c)=context{
    let records=query(<art-entry>).map(x=>x.value).filter(x=>x.external and not x.supp)
    let used=()
    let groups=c.at("children",default:(c,)).fold(([],),(acc,el)=>if el.func()==parbreak{acc+([] ,)}else{acc.slice(0,-1)+(acc.last()+el,)}).filter(has)
    let ethics=has(safe("ethics"))
    let inserted=false
    if ethics and not c.at("children",default:(c,)).any(methods){
      statement("ethics",[Ethics approval])
      inserted=true
    }
    for paragraph in groups{
      if ethics and not inserted and paragraph.at("children",default:(paragraph,)).any(methods){
        for el in paragraph.at("children",default:(paragraph,)){
          el
          if methods(el) and not inserted{
            parbreak()
            strong[Ethics approval:];safe("ethics")
            parbreak()
            inserted=true
          }
        }
      }else{paragraph}
      parbreak()
      if mode in ("main","complete"){
        for target in references(paragraph).dedup(){
          let ids=range(records.len()).filter(i=>records.at(i).target==target)
          if ids.len()==1 and ids.first() not in used{marker(records.at(ids.first()).name,which:records.at(ids.first()).kind);used+=(ids.first(),)}
        }
      }
    }
    if mode in ("main","complete"){
      for i in range(records.len()).filter(i=>i not in used){marker(records.at(i).name,which:records.at(i).kind)}
    }
  }
  let capture(quiet:false)={
    {
      show figure.where(kind:image):f=>record(f,keep:not quiet and kind=="short")
      show figure.where(kind:table):f=>if quiet{record(f)}else{f}
      show table:t=>if quiet{raw-table(t)}else{t}
      if quiet{s("body")}else if has(s("body")){body-with-markers(s("body"))}
    }
    {
      show figure.where(kind:image):f=>record(f,external:true)
      show figure.where(kind:table):f=>record(f,external:true)
      show table:t=>raw-table(t,external:true)
      s("tables")
      s("figures")
    }
  }
  let quiet-capture()={
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):_=>[]
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-note>])}
    capture(quiet:true)
  }
  set footnote.entry(separator:none) if mode in ("figures","tables","legends")
  show footnote.entry:e=>context{if not query(<hidden-note>).any(x=>x.value==e.note.location()){e}}
  let artwork(which,external-only:false,legends:false,images-only:false)=context{
    let entries=query(<art-entry>).map(x=>x.value).filter(x=>x.kind==which and not x.supp and (not external-only or x.external))
    if entries.len()>0 and mode in ("main","complete"){pagebreak(weak:true)}
    if legends and entries.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in entries.enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      let cap=block(width:100%,above:6pt,below:6pt,sticky:which==table)[#strong(x.name) #if has(x.title){[. #x.title]}]
      if which==table{cap;x.body}
      else if legends{cap}
      else if images-only{block(width:100%,sticky:true,strong(x.name));align(center,x.body)}
      else{align(center,x.body);cap}
      if not images-only{
        if has(x.translated){block(x.translated)}
        if has(x.note){block(x.note)}
        if has(x.footnotes){x.footnotes}
      }
    }
  }
  let appendix(transform:x=>x)=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"S1.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{block(width:100%,above:lead,below:lead,sticky:true)[Appendix #numbering(h.numbering,..counter(heading).at(h.location())) — #h.body]}
    transform(s("appendix"))
  }
  let supporting()={
    if named{section("author-information",[Author information]);section("open-science",[Open Science information]);section("cover-letter",[Cover letter])}
    statement("competing-interests",[Conflicts of interest])
    statement("ethics",[Research ethics])
    statement("ai-declaration",[Use of artificial intelligence])
  }
  let support-present=(named and ("author-information","open-science","cover-letter").any(k=>has(s(k)))) or ("competing-interests","ethics","ai-declaration").any(k=>has(safe(k)))
  let supplement(index:false)={
    if has(s("appendix")) or has(s("supplementary")){
      heading(numbering:none)[Supplementary material]
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      show figure.where(kind:image):set figure(numbering:"S1")
      show figure.where(kind:table):set figure(numbering:"SI")
      set math.equation(numbering:"(S1)")
      if index{appendix(transform:x=>structural(x,supp:true));structural(s("supplementary"),supp:true)}
      else{appendix();s("supplementary")}
    }
  }
  let supplement-index()={
    {
      show selector(text).or(math.equation,raw,ref,list,enum,parbreak,quote,line,rect):_=>[]
      show heading:h=>context{pdf.artifact([#metadata((title:h.body,n:counter(heading).at(h.location()).first()))<supp-heading>])}
      show figure.where(kind:image):f=>record(f,supp:true)
      show figure.where(kind:table):f=>record(f,supp:true)
      show table:t=>raw-table(t,supp:true)
      supplement(index:true)
    }
    context{
      for x in query(<art-entry>).map(m=>m.value).filter(x=>x.supp and x.n!=none){block(width:100%)[#strong(x.name). #x.title]}
    }
    block(width:100%,above:lead)[The supplementary material and appendices are available in the Supplementary material export.]
  }
  if mode=="support"{title-sheet(abstract:false);supporting()}
  else if mode=="supplement"{supplement()}
  else if mode in ("figures","tables","legends"){
    quiet-capture()
    if mode=="figures"{artwork(image)}
    else if mode=="tables"{artwork(table)}
    else{artwork(image,legends:true);section("figure-legends",[Additional legends])}
  }else{
    title-sheet()
    if has(s("body")){pagebreak(weak:true)}
    capture()
    section("conclusions",[Conclusions])
    if named{section("author-contributions",[Author contributions])}
    statement("data-availability",[Data availability])
    if named{section("acknowledgements",[Acknowledgments]);section("funding",[Funding])}
    refs()
    artwork(table,external-only:true)
    if kind!="short"{artwork(image,legends:true)}else{artwork(image,external-only:true)}
    section("figure-legends",[Additional legends])
    if mode=="complete" and kind!="short"{artwork(image,images-only:true)}
    if mode=="complete"{supplement();supporting()}
    else{
      if has(s("appendix")) or has(s("supplementary")){supplement-index()}
      if support-present{block(width:100%,above:lead)[The supporting declarations are available in the Supporting declarations export.]}
    }
  }
}
