#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=8pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show table:set par.line(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let signatures(details:true)=if named{
    if authors.len()>0{
      authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
       ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){if orgs.len()>1{[#authors.filter(a=>u in units(a)).map(a=>a.name).join([, ])];parbreak()};[#(i+1) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      for a in authors{if has(a.at("present_address",default:"")){field([Present address (#a.name):],a.present_address)}}
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"))
    }
  }
  let value(k,status,empty)=if has(safe(k)){safe(k)}else if named and m(status) in ("none","not-applicable"){empty}else{[]}
  let decls()={
    if named{part("acknowledgements",[Acknowledgements])}
    field([Writing assistance:],safe("writing-assistance"))
    if has(safe("author-contributions")){heading(numbering:none,[Author Contributions]);safe("author-contributions");parbreak()}
    heading(level:1,[Ethics and Integrity statements])
    for (label,v) in (([Data Availability],safe("data-availability")),([Ethics and Permit Approvals],value("ethics","ethics_status",[No ethics or permit approvals were required.])),([Use of Artificial Intelligence],value("ai-disclosure","ai_status",[No artificial intelligence tools were used.])),([Funding],value("funding","funding_status",[No financial support was received for this research.])),([Conflict of Interest Disclosure],value("conflict-of-interest","conflict_status",[The authors declare no conflicts of interest.])),([Permission to Reproduce Material from Other Sources],safe("permissions"))){
      heading(level:2,numbering:none,label);v;parbreak()
    }
  }
  let details()={title();signatures();if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}}
  let abstract()={
    if has(s("abstract")){heading(numbering:none,[Abstract]);s("abstract");parbreak()}
    if has(s("translated-abstract")){heading(numbering:none,[Translated abstract]);s("translated-abstract");parbreak()}
  }
  let main-body()={
    let v=s("body")
    let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Methods],[Method],[Materials and Methods],[Materials and methods]))
    let after=if method==none{nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Results],[Discussion],[Results and Discussion]))}else{let next=nodes.enumerate().find(p=>p.at(0)>method and p.at(1).func()==heading and p.at(1).depth==1);if next!=none{next.at(0)}}
    let eth()=if has(safe("consent")) or has(safe("ai-research")){
      if method==none{heading(numbering:none,[Methods])}
      field([Informed consent:],safe("consent"))
      field([AI-assisted research:],safe("ai-research"))
    }
    for (i,e) in nodes.enumerate(){if i==after{eth()};e}
    if after==none{eth()}
    s("tables");s("figures")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:12pt)}else{s("bib_manual")}
  }
  let appendix()={
    if has(s("appendix")){
      let pieces=s("appendix").at("children",default:(s("appendix"),))
      let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,starts.len())){
        let letter=numbering("A",i+1)
        counter(heading).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:lead,below:lead,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          set figure(numbering:n=>letter+"."+str(n))
          set math.equation(numbering:n=>[(#letter.#n)])
          if starts.len()==0{heading(level:1,[Appendix])}
          pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
        }
      }
    }
  }
  if mode=="author-details"{details();return}
  if mode=="cover-letter"{if named{title();part("cover-letter",[Cover letter]);part("cover-relevance",[Relevance to aquatic conservation]);part("cover-related-work",[Related manuscripts]);part("cover-editor-discussion",[Prior editorial discussions]);field([Writing assistance:],safe("writing-assistance"));signatures()};return}
  if mode=="reporting-checklist"{part("reporting-checklist",[Reporting checklist]);return}
  if mode=="supplement"{part("supplementary",[Supplementary material]);refs();return}
  if mode=="response"{if named{part("reviewer-response",[Response to reviewers])};return}
  let source-art(doc)={
    show figure.where(kind:image):f=>context {
      let p=oni-parts(f)
      if p!=none{let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))};pdf.artifact([#metadata((n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<aqc-art>])}
    }
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect).or(table):none
    show footnote:_=>none
    pdf.artifact(doc)
  }
  if mode in ("figures","captions"){
    set page(numbering:none)
    show footnote.entry:_=>none
    source-art(s("body"));source-art(s("figures"));source-art(appendix())
    context for (i,x) in query(<aqc-art>).map(m=>m.value).enumerate(){
      if i>0 and mode=="figures"{pagebreak(weak:true)}
      if mode=="figures"{align(center,x.body)}
      if x.title!=none or x.n!=none{block(width:100%,[Figure #x.n. #x.title])}
      if x.note!=none{block(x.note)}
      if x.translated!=none{block(x.translated)}
      if mode=="figures"{x.footnotes}
    }
    if mode=="captions"{part("figure-legends",[Figure legends])}
    return
  }
  details();abstract()
  let final=mode=="main" and m("submission_stage",default:"initial")=="final"
  {
    show figure.where(kind:image): f=>context{
      if final{let p=oni-parts(f);block(width:100%,{if p!=none{p.captions;if p.note!=none{p.note};p.footnotes}else if f.caption!=none{f.caption};[This figure is supplied as separate artwork.]})}else{f}
    }
    main-body();decls();refs();appendix()
  }
  part("figure-legends",[Figure legends])
  if mode=="complete"{
    part("supplementary",[Supplementary material])
    if named{part("cover-letter",[Cover letter]);part("reviewer-response",[Response to reviewers]);part("reporting-checklist",[Reporting checklist])}
  }else{
    if has(s("supplementary")){block([Supplementary material is supplied separately.])}
    if has(s("reporting-checklist")){block([The reporting checklist is supplied separately.])}
  }
}
