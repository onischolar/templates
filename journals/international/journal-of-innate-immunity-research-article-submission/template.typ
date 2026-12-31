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
  let lead=8pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:2.5cm,bottom:2cm,x:2.5cm),numbering:if mode=="figures"{none}else{"1"},number-align:bottom+right)
  set text(font:("Calibri",)+latin-sans,size:11pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead+6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(font:("Cambria",)+latin-serif,weight:"bold",size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<jin-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<jin-source-note>).any(x=>x.value==e.note.location()){e}
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){align(center)[#text(font:("Cambria",)+latin-serif,size:14pt,weight:"bold",style:"italic")[Research Article] #parbreak() #text(font:("Cambria",)+latin-serif,size:14pt,weight:"bold",style:"italic",meta.title)]}
  let signatures(details:true)=if named{
    if authors.len()>0{
      authors.map(a=>[
        #a.name#if a.at("corresponding",default:false){super("*")}#if a.at("equal_contribution",default:false){super("†")}#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
       ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){if orgs.len()>1{[#authors.filter(a=>u in units(a)).map(a=>a.name).join([, ])];parbreak()};[#super(numbering("a",i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""));field([Mailing address:],a.at("address",default:""))}
      for a in authors{if has(a.at("present_address",default:"")){field([Present address (#a.name):],a.present_address)}}
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"));part("alternate-correspondence",[Alternate corresponding author])
    }
  }
  let details()={
    title();signatures()
    if named {
      field([Running title:],m("short_title"))
      let equal=authors.filter(a=>a.at("equal_contribution",default:false))
      if has(s("equal-contribution")){footnote(s("equal-contribution"))}else if equal.len()>1{footnote([#equal.map(a=>a.name).join(", ") contributed equally.])}
    }
  }
  let abstract()={
     let fields=(("abstract-background",[Introduction]), ("abstract-methods",[Methods]), ("abstract-results",[Results]), ("abstract-conclusions",[Conclusion]))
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
   }
  let extra-abstract()={
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    part("lay-summary",[Lay summary])
  }
  let declaration(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let declarations()={
    heading(numbering:none,[Statements])
    if named and has(s("acknowledgements")){heading(level:2,numbering:none,[Acknowledgements]);s("acknowledgements");parbreak()}
    heading(level:2,numbering:none,[Statement of Ethics])
    if has(safe("ethics")){safe("ethics");parbreak()}else{[Not supplied.];parbreak()}
    field([Consent to participate:],safe("consent"));field([Consent for publication:],safe("consent-publication"))
    heading(level:2,numbering:none,[Conflict of Interest Statement])
    if has(safe("conflict-of-interest")){safe("conflict-of-interest")}else if m("conflict_status")=="none"{[The authors have no conflicts of interest to declare.]}else{[Not supplied.]};parbreak()
    heading(level:2,numbering:none,[Funding])
    if has(safe("funding")){safe("funding")}else if m("funding_status")=="none"{[None declared.]}else{[Not supplied.]};parbreak()
    if named{heading(level:2,numbering:none,[Author Contributions]);if has(s("author-contributions")){s("author-contributions")}else{[Not supplied.]};parbreak()}
    heading(level:2,numbering:none,[Data Availability Statement])
    if has(safe("data-availability")){safe("data-availability")}else{[Not supplied.]};parbreak()
  }
  let core-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    let after=if methods==none{nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("results","discussion","results and discussion"))}else{let next=nodes.enumerate().find(p=>p.at(0)>methods and p.at(1).func()==heading and p.at(1).depth==1);if next!=none{next.at(0)}}
    let extra()=if has(s("statistical-analyses")) or has(safe("clinical-registration")) or has(safe("ai-disclosure")){
      if methods==none{heading(numbering:none,[Methods])}
      field([Statistical analyses:],s("statistical-analyses"))
      field([Clinical trial registration:],safe("clinical-registration"))
      field([AI disclosure:],safe("ai-disclosure"))
    }
    for (i,e) in nodes.enumerate(){if i==after{extra()};e}
    if after==none{extra()}
    s("tables");s("figures")
  }
  let clean-body()=core-body()
  let cover-letter()=if named{
    field([Date:],m("cover_date"))
    block(width:100%)[Editor-in-Chief, Journal of Innate Immunity]
    title()
    part("cover-letter",[Cover letter])
    part("cover-presentations",[Related work and prior presentation])
    part("cover-conflicts",[Disclosures])
    field([AI disclosure:],safe("ai-disclosure"))
    signatures()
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jin-art>])
      if not only and f.kind==image{f;let vals=image-alt-values(v.body).filter(a=>a not in (none,"") and a!=alt-plain(v.title)).dedup();block(width:100%,[*Alt text:* #if vals.len()>0{vals.join("; ")}else{[Not supplied.]}])}
      else if not only{block(width:100%,[#f.supplement #if n!=none{n} #[appears after References.]])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jin-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jin-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<jin-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0{pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("jin-note").update(0)
      {
        show footnote:f=>{counter("jin-note").step();context{let n=counter("jin-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<jin-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<jin-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(numbering("a",item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
        let values=image-alt-values(p.body).filter(a=>a not in (none,"") and a!=alt-plain(p.title)).dedup()
        block(width:100%,[*Alt text:* #if values.len()>0{values.join("; ")}else{[Not supplied.]}])
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let supp()={
    title();heading(numbering:none,[Supplementary Material])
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
  else if mode=="graphical-abstract"{
    set page(numbering:none)
    show figure:set figure(numbering:none)
    show figure.caption:none
    s("graphical-abstract")
  }
  else if mode=="cover"{cover-letter()}
  else if mode=="reporting-checklist"{title();declaration("reporting-checklist",[Reporting checklist])}
  else{
    details()
    {
      set par.line(numbering:if m("line_numbers",default:true){n=>text(size:8pt,str(n))}else{none},numbering-scope:"document")
      abstract();extra-abstract()
      capture(clean-body())
      declarations()
    }
    part("appendix",[Appendix])
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<jin-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    part("figure-legends",[Figure legends])
    if mode=="complete"{
      if has(s("graphical-abstract")){pagebreak(weak:true);heading(numbering:none,[Graphical abstract]);{show figure:set figure(numbering:none);show figure.caption:none;s("graphical-abstract")}}
      if has(s("supplementary")) or has(s("supplementary-references")){pagebreak(weak:true);supp()}
      if has(safe("reporting-checklist")){pagebreak(weak:true);declaration("reporting-checklist",[Reporting checklist])}
      if named and ("cover-presentations","cover-conflicts","ai-disclosure","cover-letter").any(k=>has(s(k))){pagebreak(weak:true);cover-letter()}
    }else{
      
      if has(s("supplementary")) or has(s("supplementary-references")){[Supplementary material is supplied separately.];parbreak()}
    }
  }
}
