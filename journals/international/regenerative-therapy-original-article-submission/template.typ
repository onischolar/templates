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
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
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
  show footnote.entry:e=>context if not query(<reth-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<reth-source-note>).any(x=>x.value==e.note.location()){e}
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
        #a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if details and has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
       ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in authors{field([Email (#a.name):],a.at("email",default:""))}
      for a in c{field([Corresponding author:],a.name);field([Postal address:],a.at("address",default:""))}

      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"))
    }
  }
  let value(k,status,empty)=if has(safe(k)){safe(k)}else if m(status) in ("none","not-applicable"){empty}else{[Not supplied.]}
  let decls()={
    if named{part("author-contributions",[Author Contributions]);part("credit",[CRediT]);part("acknowledgements",[Acknowledgments])}
    if has(safe("funding")) or m("funding_status")=="none"{heading(numbering:none,[Funding]);value("funding","funding_status",[No funding declared.]);parbreak()}
    heading(numbering:none,[Declaration of interest]);value("conflict-of-interest","conflict_status",[Declarations of interest: none]);parbreak()
    if has(safe("data-availability")){heading(numbering:none,[Data availability statement]);safe("data-availability");parbreak()}
    if has(safe("ai-disclosure")){heading(numbering:none,[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process]);safe("ai-disclosure");parbreak()}
  }
  let details()={title();signatures();if has(s("abbreviations")){[*Abbreviations*#footnote(s("abbreviations"))];parbreak()}}
  let highlights()={heading(numbering:none,[Highlights]);if has(s("highlights")){s("highlights")}else{[Not supplied.]};parbreak()}
  let abstract()={
     let fields=(("abstract-introduction",[Introduction]), ("abstract-methods",[Methods]), ("abstract-results",[Results]), ("abstract-conclusions",[Conclusions]))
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
     highlights();if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
   }
   let statement(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}

  let clean-body()={
    let v=s("body");let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Methods],[Method],[Materials and Methods],[Materials and methods]))
    let after=if method==none{nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Results],[Discussion],[Results and Discussion]))}else{let next=nodes.enumerate().find(p=>p.at(0)>method and p.at(1).func()==heading and p.at(1).depth==1);if next!=none{next.at(0)}}
    let eth()=if has(safe("ethics")) or has(safe("consent")){
      if method==none{heading[Methods]}
      field([Ethics approval:],safe("ethics"));field([Informed consent:],safe("consent"))
    }
    for (i,e) in nodes.enumerate(){if i==after{eth()};e}
    if after==none{eth()}
    s("tables");s("figures")
  }
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<reth-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<reth-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<reth-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<reth-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("reth-note").update(0)
      {
        show footnote:f=>{counter("reth-note").step();context{let n=counter("reth-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<reth-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<reth-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(numbering("a",item.value.mark)) #item.value.body])}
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
    part("supplementary-caption",[Supplementary file captions]);part("supplementary-references",[Supplementary references])
  }
  if mode=="author-details"{details()}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(clean-body(),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="cover-letter"{if named{title();signatures();part("cover-letter",[Cover letter])}}
  else if mode=="highlights"{highlights()}
  else if mode=="graphical-abstract"{heading(numbering:none,[Graphical abstract]);{show figure:set figure(numbering:none);s("graphical-abstract")}}
  else if mode=="conflict-disclosure-form"{if named{title();part("conflict-disclosure-form",[Declaration of Interest])}}
  else if mode=="reporting-checklist"{title();statement("reporting-checklist",[Reporting checklist])}

  else{
    details()
    pagebreak(weak:true)
    abstract()
    if has(s("body")) or has(s("tables")) or has(s("figures")){pagebreak(weak:true);capture(clean-body())}else{clean-body()}
    part("appendix",[Appendix])
    decls()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<reth-art>).any(x=>x.value.kind==table){pagebreak(weak:true);replay(table)}
    if mode=="complete"{context if query(<reth-art>).any(x=>x.value.kind==image){pagebreak(weak:true);replay(image,graphics:true,art-only:true)}}
    context if query(<reth-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image);s("figure-legends")}
    if mode=="complete"{
      if has(s("graphical-abstract")){pagebreak(weak:true);heading(numbering:none,[Graphical Abstract]);{show figure:set figure(numbering:none);s("graphical-abstract")}}
      if named{part("cover-letter",[Cover Letter]);part("conflict-disclosure-form",[Declaration of Interest Form])}
      if has(safe("reporting-checklist")){pagebreak(weak:true);statement("reporting-checklist",[Reporting Checklist])}
      if ("supplementary","supplementary-caption","supplementary-references").any(k=>has(s(k))){pagebreak(weak:true);supp()}
    }else{
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
      if ("supplementary","supplementary-caption","supplementary-references").any(k=>has(s(k))){[Supplementary material is supplied separately.];parbreak()}
      if has(safe("reporting-checklist")){[Reporting checklist is supplied separately.];parbreak()}
    }
  }
}
