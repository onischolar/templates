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
  let mode=m("document_mode",default:"complete")
  let lead=5.1pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:.75in,y:1in),numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:10.5pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:10pt,all:true),justify:true)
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
  show footnote.entry:e=>context if not query(<fnr-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<fnr-inline-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<fnr-source-note>).any(x=>x.value==e.note.location()){e}
  show figure.where(kind:image):set figure(supplement:[Fig.])
  let inline-displays(doc)={
    show:oni-figures.with(layout:p=>if p.kind!=table{oni-figure-layout(p)}else{context{
      let loc=here()
      counter("fnr-inline-table").update(0)
      {
        show footnote:f=>{counter("fnr-inline-table").step();context{let n=counter("fnr-inline-table").get().first();[#super(str(n))#metadata((loc:f.location(),table:loc,mark:n,body:f.body))<fnr-inline-table-note>]}}
        oni-figure-layout((..p,body:p.body))
      }
      context for x in query(<fnr-inline-table-note>).filter(x=>x.value.table==loc){block(width:100%,[#super(str(x.value.mark)) #x.value.body])}
    }})
    show footnote:f=>{counter("fnr-body-note").step();context{let n=counter("fnr-body-note").get().first();[#super(str(n)) #f.body#metadata(f.location())<fnr-source-note>]}}
    doc
  }
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let signatures(details:true)=if named{
    if authors.len()>0{
      authors.map(a=>[
        #a.name#if a.at("corresponding",default:false){super("*")}#if a.at("equal_contribution",default:false){super("†")}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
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
      let equal=authors.filter(a=>a.at("equal_contribution",default:false));if equal.len()>1{[† #equal.map(a=>a.name).join(", ") contributed equally.];parbreak()}
    }
  }
  let value(k,status,empty)=if has(safe(k)){safe(k)}else if m(status) in ("none","not-applicable"){empty}else{[Not supplied.]}
  let decls()={
    let mandatory(label,v)={heading(numbering:none,label);if has(v){v}else{[Not supplied.]};parbreak()}
    mandatory([Availability of Data and Materials],safe("data-availability"))
    if named{
      mandatory([Author Contributions],s("author-contributions"))
      part("credit",[CRediT])
    }
    heading(numbering:none,[Ethics Approval and Consent to Participate])
    value("ethics","ethics_status",[Not applicable.]);parbreak()
    if has(safe("consent")){field([Consent to participate:],safe("consent"))}else if m("consent_status")=="not-applicable"{[Consent to participate: Not applicable.];parbreak()}
    if named{mandatory([Acknowledgment],value("acknowledgements","ack_status",[Not applicable.]))}
    mandatory([Funding],value("funding","funding_status",[This research received no external funding.]))
    mandatory([Conflicts of Interest],value("conflict-of-interest","conflict_status",[The authors declare there are no conflicts of interest.]))
    part(if named{"ai-disclosure"}else{"ai-disclosure-blind"},[Declaration of AI and AI-assisted Technologies in the Writing Process])
  }
  let details()={
    {set par(first-line-indent:0pt,justify:false)
      title();signatures()
      field([Running title:],m("running_title"));field([Text word count:],m("word_count"));field([Abstract word count:],m("abstract_word_count"));field([Tables:],m("table_count"));field([Figures:],m("figure_count"))
    }
  }
  let abstract()={
     let fields=(("abstract-background",[Background]), ("abstract-methods",[Methods]), ("abstract-results",[Results]), ("abstract-conclusions",[Conclusions]))
     let v=s("abstract")
     let nodes=if has(v){v.at("children",default:(v,))}else{()}
     let section(k,label,embedded:false)=if has(s(k)){
       let x=s(k);let items=x.at("children",default:(x,))
       let own-heading=items.len()>0 and items.first().func()==heading and items.first().body==label
       if embedded{if own-heading{items.slice(1).join()}else{x};parbreak()}
       else if own-heading{[*#label:* #items.slice(1).join()];parbreak()}
       else{field([#label:],x)}
     }
     if has(v) or fields.any(kv=>has(s(kv.at(0)))){
       if not nodes.any(e=>e.func()==heading and e.body==[Abstract]){heading(numbering:none,[Abstract])}
       for e in nodes{e;if e.func()==heading{for (k,label) in fields{if e.body==label{section(k,label,embedded:true)}}}}
       if nodes.len()>0{parbreak()}
       for (k,label) in fields{if not nodes.any(e=>e.func()==heading and e.body==label){section(k,label)}}
     }
     field([Clinical trial registration:],safe("clinical-registration"))
     if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
   }
   let statement(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let declarations()={decls()}
  let clean-body()={
    let v=s("body");let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Methods],[Method],[Materials and Methods],[Materials and methods]))
    let after=if method==none{nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Results],[Discussion],[Results and Discussion]))}else{let next=nodes.enumerate().find(p=>p.at(0)>method and p.at(1).func()==heading and p.at(1).depth==1);if next!=none{next.at(0)}}
    let eth()=if has(safe("ethics")) or has(safe("consent")){
      if method==none{heading[Materials and Methods]}
      field([Ethics approval:],safe("ethics"));field([Informed consent:],safe("consent"))
    }
    for (i,e) in nodes.enumerate(){if i==after{eth()};e}
    if after==none{eth()}
    s("tables");s("figures")
  }
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References and Notes])
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<fnr-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table or mode=="complete"{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<fnr-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<fnr-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<fnr-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("fnr-note").update(0)
      {
        show footnote:f=>{counter("fnr-note").step();context{let n=counter("fnr-note").get().first();[#super(str(n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<fnr-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<fnr-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(str(item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
        let values=image-alt-values(p.body).filter(a=>a not in (none,"") and a!=alt-plain(p.title)).dedup()
        if values.len()>0{block(width:100%,[*Alt text:* #values.join("; ")])}
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let supp()={
    title();signatures(details:false);heading(numbering:none,[Supplemental Content])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")){s("supplementary");parbreak()}
    part("supplementary-references",[Supplementary references])
  }
  if mode=="author-details"{details()}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(clean-body(),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="cover-letter"{if named{title();signatures();part("cover-letter",[Cover letter])}}
  else if mode=="graphical-abstract"{show figure:set figure(numbering:none);show figure.caption:none;s("graphical-abstract")}
  else if mode=="original-images"{title();statement("original-images",[Original images for checking])}
  else if mode=="reporting-checklist"{title();statement("reporting-checklist",[Reporting checklist])}

  else{
    details()
    {
      set par.line(numbering:if m("line_numbers",default:true){n=>text(size:8pt,str(n))}else{none},numbering-scope:"document")
      abstract()
      inline-displays(clean-body())
      part("limitations",[Limitations])
      part("figure-legends",[Additional figure legends])
      part("abbreviations",[Abbreviations])
      part("supplementary-description",[Supplementary Material])
      part("appendix",[Appendix])
      declarations()
      refs()
    }
    if mode=="complete"{
      if named{part("cover-letter",[Cover letter])}
      if has(safe("reporting-checklist")){pagebreak(weak:true);statement("reporting-checklist",[Reporting checklist])}
      if has(s("graphical-abstract")){pagebreak(weak:true);part("graphical-abstract",[Graphical abstract])}
      if has(safe("original-images")){pagebreak(weak:true);statement("original-images",[Original images for checking])}
      if has(s("supplementary")) or has(s("supplementary-references")){pagebreak(weak:true);supp()}
    }else{
      if has(s("supplementary")) or has(s("supplementary-references")){[Supplementary materials are supplied separately.];parbreak()}
    }
  }
}
