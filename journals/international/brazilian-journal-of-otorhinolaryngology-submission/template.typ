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
  let lead=15.6pt
  let combine(a,b)=if not has(a){b}else if not has(b) or a==b{a}else{a;parbreak();b}
  let safe(k)=if named{combine(s(k),s(k+"-blind"))}else{s(k+"-blind")}
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let statement(k,t)=if has(safe(k)){heading(numbering:none,t);safe(k)}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:20pt,below:12pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"bold",size:12pt)
  show heading.where(level:5):set text(style:"italic",size:12pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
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
  let inline-slot(c)=if has(c){c.at("children",default:(c,)).map(x=>if x.func()==parbreak{[ ]}else{x}).join()}
  let abstracts()={
    let labels=(("objective",[Objective]),("methods",[Methods]),("results",[Results]),("conclusion",[Conclusion]))
    if has(s("abstract")) or labels.any(x=>has(s("abstract-"+x.first()))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (key,label) in labels{if has(s("abstract-"+key)){[#strong[#label:] #inline-slot(s("abstract-"+key)) ]}}
      parbreak()
    }
    if meta.keywords_list.len()>0{block(width:100%,above:lead)[#strong[Keywords:] #meta.keywords_list.sorted(key:lower).join("; ")]}
    if has(g("evidence_level")){block(width:100%)[#strong[Level of evidence:] #g("evidence_level")]}
  }
  let title-sheet(abstract:true)={
    block(width:100%,above:0pt,below:15pt,sticky:true,align(center,strong(meta.title)))
    if named{
      let units(a)=a.affiliation_list.map(x=>x.name).filter(has).dedup()
      let all-units=authors.map(units).flatten().dedup()
      let mark(i)=numbering("a",i+1)
      for a in authors{
        let marks=units(a).map(u=>mark(all-units.position(x=>x==u)))
        block(width:100%)[#strong(a.name)#if marks.len()>0{super(marks.join(","))}#if a.at("corresponding",default:false){super("*")}]
        if has(a.at("email",default:"")){block(width:100%,a.email)}
        if has(a.at("orcid",default:"")){block(width:100%)[ORCID: #link("https://orcid.org/"+a.orcid,a.orcid)]}
      }
      for (i,u) in all-units.enumerate(){block(width:100%)[#super(mark(i)) #u]}
      if has(g("running_title")){block(width:100%)[#strong[Running title:] #g("running_title")]}
      if has(g("correspondence_address")){block(width:100%)[#strong[Correspondence address:] #g("correspondence_address")]}
      if has(g("correspondence_phone")){block(width:100%)[#strong[Telephone:] #g("correspondence_phone")]}
      if has(g("meeting_information")){block(width:100%)[#strong[Meeting information:] #g("meeting_information")]}
      if has(g("author_degrees")){block(width:100%)[#strong[Academic degrees:] #g("author_degrees")]}
    }
    if abstract{abstracts()}
  }
  let refs()=if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)
  }
  let marker(x,which:none)=block(width:100%,above:lead,below:lead,align(center,[Insert #x here. See the end of this manuscript.]))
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
  let references(c)={
    if c.func()==ref{return(c.target,)}
    if c.has("children"){return c.children.map(references).flatten()}
    if c.has("body"){return references(c.body)}
    if c.has("child"){return references(c.child)}
    ()
  }
  let body-with-markers(c)=context{
    let records=query(<art-entry>).map(x=>x.value).filter(x=>x.external and not x.supp)
    let used=()
    let groups=c.at("children",default:(c,)).fold(([],),(acc,el)=>if el.func()==parbreak{acc+([] ,)}else{acc.slice(0,-1)+(acc.last()+el,)}).filter(has)
    for paragraph in groups{
      paragraph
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
  let body-with-ethics()={
    let c=s("body")
    let nodes=if has(c){c.at("children",default:(c,))}else{()}
    let mid=nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in ([Methods],[Materials and methods],[Materials and Methods],[Method],[Métodos],[Material e métodos],[Materiais e Métodos]))
    let stop=if mid!=none{range(mid+1,nodes.len()).find(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:nodes.at(i).at("level",default:1))==1)}else{none}
    let ethics()=if has(safe("ethics")){parbreak();block(width:100%)[#strong([Ethical approval:]) #safe("ethics")];parbreak()}
    for (i,node) in nodes.enumerate(){if i==stop{ethics()};node}
    if stop==none{ethics()}
  }
  let capture()={
    {
      show figure.where(kind:image):record
      show figure.where(kind:table):record
      show table:t=>raw-table(t)
      if has(s("body")) or has(safe("ethics")){body-with-markers(body-with-ethics())}
    }
    {
      show figure.where(kind:image):f=>record(f,external:true)
      show figure.where(kind:table):f=>record(f,external:true)
      show table:t=>raw-table(t,external:true)
      s("tables")
      s("figures")
    }
  }
  let appendix()=if has(s("appendix")){
    let c=s("appendix")
    let parts=c.at("children",default:(c,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).depth==1)
    for i in range(calc.max(cuts.len(),1)){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong[Appendix #letter — #h.body])
        show figure:set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>"("+numbering("A.1",i+1,n)+")")
        show figure.where(kind:image):record
        show figure.where(kind:table):record
        show table:t=>raw-table(t)
        if cuts.len()==0{heading[Additional material]}
        parts.slice(start,end).join()
      }
    }
  }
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
  let title-disclosures()={
    if named{section("author-contributions",[Author contributions]);section("author-information",[Author information]);section("funding",[Funding])}
    statement("competing-interests",[Declaration of interest])
    if mode=="title-page"{statement("acknowledgements",[Acknowledgements])}
  }
  let supplement()=if has(s("supplementary")){
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    counter(math.equation).update(0)
    set math.equation(numbering:"(S1)")
    section("supplementary",[Supplementary material])
  }
  let supplement-index()={
    {
      show selector(text).or(math.equation,raw,ref,list,enum,parbreak,quote,line,rect,heading):_=>[]
      show figure.where(kind:image):f=>record(f,supp:true)
      show figure.where(kind:table):f=>record(f,supp:true)
      show table:t=>raw-table(t,supp:true)
      supplement()
    }
    context for x in query(<art-entry>).map(m=>m.value).filter(x=>x.supp and x.n!=none){block(width:100%)[#strong(x.name). #x.title]}
    block(width:100%,above:lead)[The supplementary material is available in the Supplementary material export.]
  }
  if mode=="title-page"{title-sheet(abstract:false);title-disclosures()}
  else if mode=="supplement"{supplement()}
  else if mode=="highlights"{section("highlights",[Highlights])}
  else{
    title-sheet()
    capture()
    section("conclusions",[Conclusion])
    statement("acknowledgements",[Acknowledgements])
    title-disclosures()
    statement("data-availability",[Data availability])
    statement("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process])
    refs()
    appendix()
    artwork(table)
    artwork(image,legends:true)
    section("figure-legends",[Additional figure legends])
    artwork(image,images-only:true)
    if mode=="complete"{section("highlights",[Highlights]); supplement()}
    else{
      if has(s("highlights")){block(width:100%,above:lead)[Your highlights are available in the Highlights export.]}
      if has(s("supplementary")){supplement-index()}
    }
  }
}
