#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let named=not meta.is_blind
  let pt=false
  let L(en,br)=if pt{br}else{en}
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let lead=15.6pt
  let combine(a,b)=if not has(a){b}else if not has(b) or a==b{a}else{a;parbreak();b}
  let safe(k)=if named{combine(s(k),s(k+"-blind"))}else{s(k+"-blind")}
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let statement(k,t)=if has(safe(k)){heading(numbering:none,t);safe(k)}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code.split("-").first(),top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:20pt,below:12pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"bold",size:12pt)
  show heading.where(level:5):set text(style:"italic",size:12pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:L([Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:L([Table],[Tabela]),numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set footnote(numbering:"a")
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  let abstracts()={
    let labels=(("objective",[Objective]),("methods",[Methods]),("results",[Results]),("conclusions",[Conclusions]))
    if has(s("abstract")) or labels.any(x=>has(s("abstract-"+x.first()))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract")}
      for (key,label) in labels{if has(s("abstract-"+key)){block(width:100%)[#strong[#label:] #s("abstract-"+key)]}}
    }
    if has(g("trial_registration")){block(width:100%)[#strong[Clinical trial registration:] #g("trial_registration")]}
    if meta.keywords_list.len()>0{block(width:100%,above:lead)[#strong[Keywords:] #meta.keywords_list.sorted(key:lower).join("; ")]}
  }
  let title-sheet(abstract:true)={
    
    block(width:100%,above:0pt,below:15pt,sticky:true,align(center,strong(meta.title)))
    
    if named{
      let units(a)=a.affiliation_list.map(x=>x.name).filter(has).dedup()
      let all-units=authors.map(units).flatten().dedup()
      for a in authors{
        let marks=units(a).map(u=>str(all-units.position(x=>x==u)+1))
        block(width:100%)[#strong(a.name)#if marks.len()>0{super(marks.join(","))}#if a.at("corresponding",default:false){super("*")}]
        if has(a.at("email",default:"")){block(width:100%,a.email)}
        if has(a.at("orcid",default:"")){block(width:100%)[ORCID: #link("https://orcid.org/"+a.orcid,a.orcid)]}
      }
      for (i,u) in all-units.enumerate(){block(width:100%)[#super(str(i+1)) #u]}
      if has(g("correspondence_address")){block(width:100%)[#strong[Correspondence address:] #g("correspondence_address")]}
      if has(g("correspondence_phone")){block(width:100%)[#strong[Telephone:] #g("correspondence_phone")]}
      if has(g("correspondence_fax")){block(width:100%)[#strong[Fax:] #g("correspondence_fax")]}
      if has(g("study_site")){block(width:100%)[#strong[Study site:] #g("study_site")]}
    }
    if abstract{ abstracts()}
  }
  let refs()=if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none,L([References],[Referências]))
    render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)
  }
  let marker(x,which:none)=block(width:100%,above:lead,below:lead,align(center,if pt{[Inserir #x aqui. As tabelas e as legendas estão no final do manuscrito; envie os arquivos originais das figuras separadamente.]}else{[Insert #x here. Tables and figure captions follow at the end; submit the original figures separately.]}))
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
    pdf.artifact([#metadata((kind:table,n:none,target:none,name:L([unnumbered table],[tabela sem número]),external:external,supp:supp,body:t,title:none,translated:none,note:none,footnotes:none))<art-entry>#if not external and not supp and mode in ("main","complete"){marker(L([the unnumbered table],[a tabela sem número]))}])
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
    let mid=nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in ([Methods],[Materials and methods],[Materials and Methods],[Method]))
    let stop=if mid!=none{range(mid+1,nodes.len()).find(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:nodes.at(i).at("level",default:1))==1)}else{none}
    let ethics()={
      if has(safe("ethics")){parbreak();block(width:100%)[#strong[Ethical approval:] #safe("ethics")];parbreak()}
      if has(safe("ai-methods")){parbreak();block(width:100%)[#strong[Software and AI methods:] #safe("ai-methods")];parbreak()}
    }
    for (i,node) in nodes.enumerate(){if i==stop{ethics()};node}
    if stop==none{ethics()}
  }
  let capture(quiet:false)={
    {
      show figure.where(kind:image):record
      show figure.where(kind:table):record
      show table:t=>raw-table(t)
      if quiet{s("body")}else if has(s("body")) or has(safe("ethics")) or has(safe("ai-methods")){body-with-markers(body-with-ethics())}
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
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:L([Appendix],[Apêndice]))
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong[#L([Appendix],[Apêndice]) #letter — #h.body])
        show figure:set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>"("+numbering("A.1",i+1,n)+")")
        show figure.where(kind:image):record
        show figure.where(kind:table):record
        show table:t=>raw-table(t)
        if cuts.len()==0{heading(L([Additional material],[Material adicional]))}
        parts.slice(start,end).join()
      }
    }
  }
  let quiet-capture()={
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):_=>[]
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-note>])}
    capture(quiet:true)
    appendix()
  }
  set footnote.entry(separator:none) if mode in ("figures","tables","legends")
  show footnote.entry:e=>context{if not query(<hidden-note>).any(x=>x.value==e.note.location()){e}}
  let artwork(which,external-only:false,legends:false,images-only:false)=context{
    let entries=query(<art-entry>).map(x=>x.value).filter(x=>x.kind==which and not x.supp and (not external-only or x.external))
    if entries.len()>0 and mode in ("main","complete"){pagebreak(weak:true)}
    if legends and entries.len()>0{heading(numbering:none,L([Figure legends],[Legendas das figuras]))}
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
    if named{section("author-contributions",[Author contributions]);section("author-information",[Author information]);section("funding",[Funding]);section("acknowledgements",[Acknowledgements])}
    statement("competing-interests",[Conflict of interest])
  }
  let required(k,l,private:false)={
    heading(numbering:none,l)
    if not private or named{if has(safe(k)){safe(k)}}
  }
  let supplement()=if has(s("supplementary")){
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(numbering:"1",supplement:[Supplementary Figure])
    show figure.where(kind:table):set figure(numbering:"1",supplement:[Supplementary Table])
    counter(math.equation).update(0)
    set math.equation(numbering:"(S1)")
    section("supplementary",L([Supplementary material],[Material suplementar]))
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
    block(width:100%,above:lead)[#L([The supplementary material is available in the Supplementary material export.],[O material suplementar está na opção de exportação Material suplementar.])]
  }
  if mode=="title-page"{title-sheet(abstract:false);title-disclosures()}
  else if mode=="supplement"{supplement()}
  else if mode=="figures"{quiet-capture();artwork(image)}
  else if mode=="cover-letter"{if named{section("cover-letter",[Cover letter])}}
  else{
    title-sheet()
    capture()
    s("conclusions")
    if has(safe("acknowledgements")) or has(safe("ai-declaration")) {
      heading(numbering:none)[Acknowledgments]
      safe("acknowledgements")
      if has(safe("ai-declaration")){block(width:100%)[#strong[Use of artificial intelligence tools:] #safe("ai-declaration")]}
    }
    if named{section("author-contributions",[Authors' contributions]);section("author-information",[Author information])}
    statement("competing-interests",[Conflict of interest])
    statement("consent",[Consent to participate])
    statement("data-availability",[Data availability])
    if named{section("funding",[Funding])}
    refs()
    appendix()
    artwork(table)
    artwork(image,legends:true)
    section("figure-legends",[Additional figure legends])
    if mode=="complete"{artwork(image,images-only:true);supplement();if named{section("cover-letter",[Cover letter])}}
    else{
      if has(s("supplementary")){supplement-index()}
      if named and has(s("cover-letter")){block(width:100%,above:lead)[Your cover letter is available in the Cover letter export.]}
    }
  }
}
