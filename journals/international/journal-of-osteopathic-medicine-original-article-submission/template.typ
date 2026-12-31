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
  set heading(numbering:none)
  show table:set par.line(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<jom-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<jom-source-note>).any(x=>x.value==e.note.location()){e}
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
        #a.name#if has(m("author_degrees").split(";").at(authors.position(x=>x==a),default:"")){[, #m("author_degrees").split(";").at(authors.position(x=>x==a))]}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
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
  let funding-value()=if has(safe("funding")){safe("funding")}else if m("funding_status")=="none"{[None declared.]}else{none}
  let details()={
    title();field([Article type:],[Original Article]);field([Article domain:],m("domain"));signatures();field([Short title:],m("short_title"))
    if named{part("author-footnotes",[Author notes])}
    field([Word count:],m("word_count"));field([Tables:],m("table_count"));field([Figures:],m("figure_count"));field([Supporting materials:],m("supplement_count"))
  }
  let abstract()={
     let fields=(("abstract-context",[Context]), ("abstract-objective",[Objective]), ("abstract-methods",[Methods]), ("abstract-results",[Results]), ("abstract-conclusions",[Conclusion]))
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
     if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
   }
   let statement(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let declarations()={
    let required(label,v)=field(label,if has(v){v}else{[Not supplied.]})
    if named{
      field([Acknowledgments:],s("acknowledgements"))
      required([Research ethics:],s("ethics"));required([Informed consent:],s("consent"))
      required([Author contributions:],s("author-contributions"))
      required([Use of Large Language Models, AI and Machine Learning Tools:],s("ai-disclosure"))
      required([Conflict of interest:],s("conflict-of-interest"));required([Research funding:],funding-value());required([Data availability:],s("data-availability"))
      field([Consent for publication:],s("consent-publication"));field([Clinical trial registration:],s("clinical-registration"));field([Universal trial number:],s("universal-trial-number"))
    }else{
      field([Research ethics:],safe("ethics"));field([Informed consent:],safe("consent"));field([Use of Large Language Models, AI and Machine Learning Tools:],safe("ai-disclosure"));field([Conflict of interest:],safe("conflict-of-interest"));field([Research funding:],funding-value());field([Data availability:],safe("data-availability"));field([Consent for publication:],safe("consent-publication"));field([Clinical trial registration:],safe("clinical-registration"))
    }
  }
  let clean-body()={
    let v=s("body");let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Methods],[Method],[Materials and Methods],[Materials and methods]))
    let before=if method==none{nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Results],[Discussion],[Results and Discussion]))}else{method+1}
    let eth()=if ("ethics","consent","clinical-registration","participant-compensation","ai-method").any(k=>has(safe(k))) or has(funding-value()){
      if method==none{heading(numbering:none,[Methods])}
      field([Ethics approval:],safe("ethics"));field([Funding:],funding-value());field([Clinical trial registration:],safe("clinical-registration"));field([Informed consent:],safe("consent"));field([Participant compensation:],safe("participant-compensation"));field([AI used in research methods:],safe("ai-method"))
    }
    for (i,e) in nodes.enumerate(){if i==before{eth()};e}
    if before==none or before==nodes.len(){eth()}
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jom-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table or mode=="complete"{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jom-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jom-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<jom-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("jom-note").update(0)
      {
        show footnote:f=>{counter("jom-note").step();context{let n=counter("jom-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<jom-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<jom-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(numbering("a",item.value.mark)) #item.value.body])}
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
    if mode=="supplement"{refs()}
  }
  if mode=="author-details"{details()}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(clean-body(),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="cover-letter"{if named{title();signatures();part("cover-letter",[Cover letter])}}
  else if mode=="declarations"{title();if named{heading(numbering:none,[Ethical and Legal Declarations])};declarations()}
  else if mode=="reporting-checklist"{title();statement("reporting-checklist",[Reporting checklist])}

  else{
    if named{details();pagebreak(weak:true)}else{title()}
    abstract()
    pagebreak(weak:true)
    capture(clean-body())
    if mode=="complete"{declarations()}else{if named and has(s("acknowledgements")){part("acknowledgements",[Acknowledgments])};if has(safe("consent-publication")){field([Consent for publication:],safe("consent-publication"))}}
    part("appendix",[Appendix])
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<jom-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image,graphics:mode=="complete");s("figure-legends")}
    context if query(<jom-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    if mode=="complete"{
      if named{part("cover-letter",[Cover letter])};if has(safe("reporting-checklist")){pagebreak(weak:true);statement("reporting-checklist",[Reporting checklist])};if has(s("supplementary")){pagebreak(weak:true);supp()}
    }else{
      
      if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()};if has(safe("reporting-checklist")){[Reporting checklist is supplied separately.];parbreak()}
    }
  }
}
