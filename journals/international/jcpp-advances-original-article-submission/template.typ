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
  set page(paper:"a4",margin:1in,header:context{set text(size:10pt);m("short_title");h(1fr);counter(page).display("1")})
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  set table(inset:(x:5pt,y:7.8pt),align:left+top)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  show footnote.entry:e=>context if not query(<jcppa-table-note>).any(m=>m.value.loc==e.note.location()) and (mode!="figures" or not query(<jcppa-source-note>).any(m=>m.value==e.note.location())){e}
  set footnote.entry(separator:none) if mode=="figures"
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
    set footnote(numbering:"*")
    if authors.len()>0{
      authors.map(a=>[#a.name#if details and units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if details and has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ]);parbreak()
    }
    if details{for (i,u) in orgs.enumerate(){[#(i+1) #u];parbreak()}
      for a in authors{if has(a.at("orcid",default:"")){field([ORCID (#a.name):],a.orcid)};if has(a.at("email",default:"")){field([Email (#a.name):],a.email)}}
    }
  }
  let correspondence()=if named{
    let c=authors.filter(a=>a.at("corresponding",default:false))
    if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    if c.len()>0 or ("correspondence_address","correspondence_phone","correspondence_fax").any(k=>has(m(k))){
      heading(numbering:none,[Correspondence to])
      for a in c{field([Name:],a.name);field([Email:],a.at("email",default:""))}
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"));field([Fax:],m("correspondence_fax"))
    }
  }
  let declaration(k,l)={
    heading(numbering:none,l)
    if has(safe(k)){safe(k);parbreak()}
    else if k=="conflict-of-interest" and named and m("no_conflict",default:false){[None declared.];parbreak()}
  }
  let details()={
    title();signatures();field([Running title:],m("short_title"));field([Total word count:],m("word_count"))
    correspondence()
    heading(numbering:none,[Acknowledgements])
    if named and has(s("acknowledgements")){s("acknowledgements");parbreak()}
    declaration("funding",[Funding])
    declaration("data-availability",[Data availability statement])
    declaration("conflict-of-interest",[Conflict of interest disclosure])
    declaration("ethics",[Ethics approval statement])
    declaration("consent",[Patient consent statement])
    declaration("permission-to-reproduce",[Permission to reproduce material])
    declaration("trial-registration",[Clinical trial registration])
  }
  let abstract()={
    let parts=(("abstract-background",[Background:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusions:]))
    if has(s("abstract")) or parts.any(p=>has(s(p.first()))) or has(safe("trial-registration")){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in parts{
        field(label,s(k))
        if k=="abstract-methods"{field([Trial registration:],safe("trial-registration"))}
      }
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    field([Abbreviations:],s("abbreviations"))
  }
  let declarations()={
    heading(numbering:none,[AI statement])
    if has(safe("ai-statement")){safe("ai-statement");parbreak()}
    if named{part("author-contributions",[Author contributions (CRediT)])}
    if has(safe("data-integrity")){heading(numbering:none,[Data access and integrity]);safe("data-integrity");parbreak()}
  }
  let method-disclosures()={
    field([Preregistration:],safe("preregistration"))
    field([Trial registration:],safe("trial-registration"))
    field([Ethics approval:],safe("ethics"))
    field([Informed consent:],safe("consent"))
  }
  let clean-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let found=false
    for e in nodes{
      e
      if not found and e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"){method-disclosures();found=true}
    }
    if not found and (has(doc) or ("preregistration","trial-registration","ethics","consent").any(k=>has(safe(k)))){method-disclosures()}
  }
  let key-box()={
    heading(numbering:none,[Key points and relevance])
    let parts=(("key-points-known",[What is known?]),("key-points-new",[What is new?]),("key-points-relevance",[What is relevant?]))
    if has(s("key-points")) or parts.any(p=>has(s(p.first()))){
      block(width:100%,stroke:0.5pt,inset:8pt,breakable:true,{
        if has(s("key-points")){s("key-points");parbreak()}
        for (k,l) in parts{if has(s(k)){strong(l);parbreak();s(k);parbreak()}}
      })
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jcppa-art>])
      if not only and markers{block(width:100%,[Insert #f.supplement #if n!=none{n} here.])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jcppa-art> #if not only and markers{[Unnumbered table appears after References.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jcppa-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<jcppa-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("jcppa-note").update(0)
      {
        show footnote:f=>{counter("jcppa-note").step();context{let n=numbering("a",counter("jcppa-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<jcppa-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<jcppa-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}

      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let supp()={
    title();signatures(details:false)
    heading(numbering:none,[Supporting Information])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    part("appendix",[Appendix S1]);s("supplementary")
    if mode=="supplement"{refs()}
  }
  let graphic-toc()={
    title()
    if named{authors.map(a=>[#a.name#if a.at("corresponding",default:false){[\*]}]).join([, ]);parbreak()}
    heading(numbering:none,[Graphical table of contents])
    s("graphical-abstract-text")
    if has(s("graphical-abstract")){
      show figure:set figure(numbering:none)
      show image:set image(width:50mm,height:60mm,fit:"contain")
      align(center,s("graphical-abstract"))
    }
  }
  if mode=="title-page"{details()}
  else if mode=="graphical-abstract"{graphic-toc()}
  else if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);replay(image,graphics:true)}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{title();if named{part("cover-letter",[Cover Letter])}}
  else{
    details()
    if has(meta.title) or authors.len()>0{pagebreak(weak:true)}
    counter(footnote).update(0)
    abstract()
    capture(clean-body())
    declarations()
    capture({s("tables");s("figures")},markers:false)
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<jcppa-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<jcppa-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image,graphics:mode=="complete");s("figure-legends")}
    if mode!="complete" and (has(s("graphical-abstract")) or has(s("graphical-abstract-text"))){[Graphical table of contents is supplied separately.];parbreak()}
    if mode!="complete" and (has(s("appendix")) or has(s("supplementary"))){[Supporting information is supplied separately.];parbreak()}
    key-box()
    if mode=="complete"{
      if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);supp()}
      if has(s("graphical-abstract")) or has(s("graphical-abstract-text")){pagebreak(weak:true);graphic-toc()}
      if named{part("cover-letter",[Cover Letter])}
    }
  }
}
