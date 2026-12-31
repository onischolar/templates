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
  let lead=1.8pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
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
  show footnote.entry:e=>context if not query(<samj-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<samj-source-note>).any(x=>x.value==e.note.location()){e}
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
  let details()={
    title();signatures()
    if named{
      part("conflict-of-interest",[Competing interests])
      part("funding",[Funding])
      part("reviewer-suggestions",[Suggested reviewers])
      part("responsibility-statement",[Responsibility statement])
    }
  }
  let cover()={
    title()
    signatures();if named{part("reviewer-suggestions",[Suggested reviewers])}
    if has(safe("cover-letter")){safe("cover-letter");parbreak()}
    if named{part("responsibility-statement",[Responsibility statement])}
  }

  let abs-fields=(("abstract-background",[Background]), ("abstract-objective",[Objectives]), ("abstract-methods",[Methods]), ("abstract-results",[Results]), ("abstract-conclusions",[Conclusion]))
  let structured-abs()=abs-fields.any(kv=>has(s(kv.at(0))))
  let render-structured-abs()={
    let legacy=s("abstract")
    let nodes=if has(legacy){legacy.at("children",default:(legacy,))}else{()}
    let begins-abstract=nodes.any(e=>e.func()==heading and e.body==[Abstract])
    if not begins-abstract{heading(numbering:none,[Abstract])}
    let render-part(k,label,embedded:false)={
      let v=s(k)
      if has(v){
        let items=v.at("children",default:(v,))
        let own-heading=items.len()>0 and items.first().func()==heading and items.first().body==label
        if embedded{if own-heading{items.slice(1).join()}else{v};parbreak()}
        else if own-heading{[*#label:* #items.slice(1).join()];parbreak()}
        else{field([#label:],v)}
      }
      if k=="abstract-methods" and has(safe("ethics-approval-number")){field([Research ethics approval number:],safe("ethics-approval-number"))}
    }
    for e in nodes{e;if e.func()==heading{for (k,label) in abs-fields{if e.body==label{render-part(k,label,embedded:true)}}}}
    if nodes.len()>0{parbreak()}
    for (k,label) in abs-fields{
      if not nodes.any(e=>e.func()==heading and e.body==label){render-part(k,label)}
    }
  }
  let abstract()={
    if structured-abs(){render-structured-abs()}else{
    let v=s("abstract")
    if has(v){
      heading(numbering:none,[Abstract])
      let nodes=v.at("children",default:(v,))
      let target=nodes.position(e=>e.func()==heading and e.body in ([Methods],[Method]))
      for (i,e) in nodes.enumerate(){e;if i==target and has(safe("ethics-approval-number")){field([Research ethics approval number:],safe("ethics-approval-number"))}}
      if target==none and has(safe("ethics-approval-number")){field([Research ethics approval number:],safe("ethics-approval-number"))}
    }
    }
    if has(safe("clinical-registration")){field([Trial registration:],safe("clinical-registration"))}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let statement(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let declarations()={
    heading(numbering:none,[Competing interests])
    if has(safe("conflict-of-interest")){safe("conflict-of-interest");parbreak()}
    if named{part("acknowledgements",[Acknowledgements]);part("author-contributions",[Author contributions]);part("funding",[Funding])}
    heading(numbering:none,[Data Availability Statement])
    if has(safe("data-availability")){safe("data-availability");parbreak()}
    heading(numbering:none,[AI disclosure])
    if has(safe("ai-disclosure")){safe("ai-disclosure");parbreak()}
  }
  let method-extra()={
    if has(safe("ethics")){[*Ethics approval:* #safe("ethics")];parbreak()}
    if has(safe("consent")){[*Consent:* #safe("consent")];parbreak()}
  }
  let body()={
    let v=s("body")
    let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let target=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Methods],[Method],[Materials and Methods],[Materials and methods]))
    let extras=("ethics","consent").any(k=>has(safe(k)))
    if extras and target==none{
      let before=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Results],[Results and Discussion],[Discussion]))
      for (i,e) in nodes.enumerate(){if i==before{heading(numbering:none,[Methods]);method-extra()};e}
      if before==none{heading(numbering:none,[Methods]);method-extra()}
    }else{for (i,e) in nodes.enumerate(){e;if i==target{method-extra()}}}
  }
  let clean-body()={body();part("appendix",[Appendix]);s("tables");s("figures")}
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let note-mark(n)=("*","†","‡","§","¶","||","**","††","‡‡").at(calc.min(n - 1,8))
  let inline-art(parts)=context{
    if parts.kind==table{
      let loc=here()
      parts.captions
      counter("samj-note").update(0)
      {
        show footnote:f=>{counter("samj-note").step();context{let n=counter("samj-note").get().first();[#super(note-mark(n))#metadata((loc:f.location(),table:loc,mark:n,body:f.body))<samj-table-note>]}}
        parts.body
      }
      if parts.note!=none{block(parts.note)}
      context for item in query(<samj-table-note>).filter(x=>x.value.table==loc){block(width:100%,[#super(note-mark(item.value.mark)) #item.value.body])}
      parts.footnotes
    }else if parts.kind==image{
      parts.body;parts.captions
      let values=image-alt-values(parts.body).filter(a=>a not in (none,"") and a!=alt-plain(parts.title)).dedup()
      block(width:100%,[*Alt text:* #if values.len()==0{[Not supplied.]}else{values.join("; ")}])
      if parts.note!=none{block(parts.note)}
      parts.footnotes
    }else{oni-figure-layout(parts)}
  }
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<samj-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table or mode=="complete"{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<samj-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<samj-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<samj-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("samj-note").update(0)
      {
        show footnote:f=>{counter("samj-note").step();context{let n=counter("samj-note").get().first();[#super(note-mark(n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<samj-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<samj-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(note-mark(item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
        let values=image-alt-values(p.body).filter(a=>a not in (none,"") and a!=alt-plain(p.title)).dedup()
        block(width:100%,[*Alt text:* #if values.len()==0{[Not supplied.]}else{values.join("; ")}])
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
  if mode=="cover-letter"{cover()}
  else if mode=="author-details"{details()}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(clean-body(),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else{
    if named and mode=="complete"{details();if has(meta.title){pagebreak(weak:true)}}
    title()
    field([Article type:],[Original Research])
    if mode!="complete"{signatures()}
    abstract()
    {show:oni-figures.with(layout:inline-art);clean-body()}
    declarations()
    refs()
    part("figure-legends",[Additional figure legends])
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
    }else{
      if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
    }
  }
}
