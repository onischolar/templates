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
  set page(paper:"us-letter",margin:2.5cm,numbering:"1",number-align:bottom+center)
  set text(font:("Cambria",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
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
  show footnote.entry:e=>context if not query(<rmmj-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<rmmj-source-note>).any(x=>x.value==e.note.location()){e}
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,text(font:("Calibri",)+latin-sans,size:20pt,fill:rgb("#17365D"),meta.title)))}
  let signatures(details:true)=if named{
    if authors.len()>0{
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      if corresponding.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));corresponding=e.slice(0,calc.min(1,e.len()))}
      field([Authors:],authors.map(a=>[
        #a.name#if has(m("author_degrees").split(";").at(authors.position(x=>x==a),default:"")){[, #m("author_degrees").split(";").at(authors.position(x=>x==a))]}#if orgs.len()>1 and units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
        #if a in corresponding{[#str("*")]}
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
       ]).join([, ]))
    }
    if details{
      if orgs.len()>0{field([Affiliations:],orgs.enumerate().map(p=>[#if orgs.len()>1{super(str(p.at(0)+1))} #p.at(1)]).join([; ]))}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""));field([ORCID:],a.at("orcid",default:""))}
      for a in authors{if has(a.at("present_address",default:"")){field([Present address (#a.name):],a.present_address)}}
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"))
    }
  }
  let details()={
    heading(numbering:none,[Title Page]);title();field([Running Head:],m("short_title"));field([Category:],[Original Research]);signatures()
    if named{field([Fax:],m("correspondence_fax"));field([Conflict of Interest:],s("conflict-of-interest"));field([Role of study sponsor:],s("sponsor-role"))}
    field([Abbreviations:],s("abbreviations"))
  }
  let cover()={
    title();signatures()
    if has(safe("cover-letter")){safe("cover-letter");parbreak()}
    if named{part("reviewer-suggestions",[Suggested reviewers]);part("conflict-of-interest",[Conflict of interest]);part("sponsor-role",[Role of study sponsor]);part("author-contributions",[Author contributions])}
    if has(safe("ai-disclosure")){field([Artificial Intelligence use:],safe("ai-disclosure"))}
  }
  let abstract()={
    let fields=(("abstract-objective",[Objectives]), ("abstract-methods",[Methods]), ("abstract-results",[Results]), ("abstract-conclusions",[Conclusions]))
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
    if meta.keywords_list.len()>0{heading(numbering:none,[Keywords]);meta.keywords_list.join("; ");parbreak()}
  }
  let statement(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let declarations()={
    if named and (has(s("acknowledgements")) or has(s("funding"))){pagebreak(weak:true);heading(numbering:none,[Acknowledgments]);if has(s("acknowledgements")){s("acknowledgements");parbreak()};if has(s("funding")){s("funding");parbreak()}}
    if not named{statement("conflict-of-interest",[Conflict of interest])}
    statement("data-availability",[Data availability]);statement("ai-disclosure",[AI disclosure])
  }
  let method-extra()={
    if has(safe("ethics")){field([Ethics approval:],safe("ethics"))}
    if has(safe("consent")){field([Consent:],safe("consent"))}
    if has(safe("clinical-registration")){field([Clinical trial registration:],safe("clinical-registration"))}
  }
  let body()={
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<rmmj-source-note>]);[(#f.body)]}
    let v=s("body")
    let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let target=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Methods],[Method],[Materials and Methods],[Materials and methods]))
    let extras=("ethics","consent","clinical-registration").any(k=>has(safe(k)))
    if extras{
      let after=if target==none{nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Results],[Results and Discussion],[Discussion]))}else{let next=nodes.enumerate().find(p=>p.at(0)>target and p.at(1).func()==heading and p.at(1).depth==1);if next!=none{next.at(0)}}
      for (i,e) in nodes.enumerate(){if i==after{if target==none{heading(numbering:none,[Methods])};method-extra()};e}
      if after==none{if target==none{heading(numbering:none,[Methods])};method-extra()}
    }else{v}
  }
  let clean-body()={body();s("tables");s("figures")}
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<rmmj-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table or mode=="complete"{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<rmmj-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<rmmj-source-note>])}
      doc
    }else{doc}
  }
  let note-mark(n)=("*","†","‡","§","¶","#","**","††","‡‡","§§","¶¶","##").at(calc.min(n - 1,11))
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<rmmj-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("rmmj-note").update(0)
      {
        show footnote:f=>{counter("rmmj-note").step();context{let n=counter("rmmj-note").get().first();[#super(note-mark(n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<rmmj-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<rmmj-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(note-mark(item.value.mark)) #item.value.body])}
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
    part("appendix",[Appendix]);if has(s("supplementary")){s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  if mode=="cover-letter"{cover()}
  else if mode=="author-details"{details()}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(clean-body(),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else{
    details()
    if has(meta.title) or authors.len()>0{pagebreak(weak:true)}
    abstract()
    pagebreak(weak:true)
    capture(clean-body())
    declarations()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<rmmj-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<rmmj-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image,graphics:mode=="complete");s("figure-legends")}
    if mode=="complete"{
      if has(safe("cover-letter")) or (named and has(s("author-contributions"))){pagebreak(weak:true);cover()}
      if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);supp()}
    }else{
      
      if has(s("appendix")) or has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
    }
  }
}
