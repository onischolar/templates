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
  let kind=m("article_type",default:"research")
  let stage()=if kind=="registered-first"{block(width:100%,align(center,strong([Registered Report — Stage 1])))}else if kind=="registered-second"{block(width:100%,align(center,strong([Registered Report — Stage 2])))}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show table:set par.line(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(position:top,separator:[. ])
  show figure.caption:c=>if c.kind in (image,table){block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))}else{c}
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<hpq-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<hpq-source-note>).any(x=>x.value==e.note.location()){e}
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
  let signatures(details:true)=if named{
    if authors.len()>0{
      authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
       ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){[#(i+1) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      for a in authors{if has(a.at("present_address",default:"")){field([Present address (#a.name):],a.present_address)}}
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"));part("contact-details",[Contact details])
    }
  }
  let value(k,status,empty)=if has(safe(k)){safe(k)}else if m(status) in ("none","not-applicable"){empty}else{[Not applicable]}
  let decls()={
    part("acknowledgements",[Acknowledgements]);if not has(s("acknowledgements")) and has(s("preregistration-acknowledgment")){heading(numbering:none,[Acknowledgements])};field([Study preregistration:],s("preregistration-acknowledgment"));field([Writing assistance:],s("writing-assistance"))
    part("author-contributions",[Author Contributions])
    heading(numbering:none,[Statements and Declarations])
    for (label,v) in (([Ethical considerations],value("ethics","ethics_status",[Not applicable])),([Consent to participate],value("consent","consent_status",[Not applicable])),([Consent for publication],value("consent-publication","publication_consent_status",[Not applicable])),([Declaration of conflicting interest],value("conflict-of-interest","conflict_status",[The authors declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.])),([Funding statement],value("funding","funding_status",[No financial support was received for this research.])),([Data availability],value("data-availability","data_availability_status",[Not applicable]))){heading(level:2,numbering:none,label);v;parbreak()}
    field([AI disclosure:],safe("ai-disclosure"))
  }
  let details()={title();stage();signatures();if named{decls()}}
  let abstract()={
    part("abstract",[Abstract])
    field([Clinical trial registration:],safe("clinical-registration"))
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    field([JEL classifications:],m("jel_codes"))
  }
   let statement(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let declarations()={field([Consent for publication:],safe("consent-publication"));if not named{if has(safe("preregistration-acknowledgment")){heading(numbering:none,[Acknowledgements]);field([Study preregistration:],safe("preregistration-acknowledgment"))};field([AI disclosure:],safe("ai-disclosure"));field([Writing assistance:],safe("writing-assistance"))}}
  let clean-body()={
    let v=s("body");let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Methods],[Method],[Materials and Methods],[Materials and methods]))
    let after=if method==none{nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Results],[Discussion],[Results and Discussion]))}else{let next=nodes.enumerate().find(p=>p.at(0)>method and p.at(1).func()==heading and p.at(1).depth==1);if next!=none{next.at(0)}}
    let eth()=if has(safe("ethics")) or has(safe("consent")) or has(safe("preregistration-in-text")){
      if method==none and not has(s("registered-methods")){heading(numbering:none,[Methods])}
      field([Ethics approval:],safe("ethics"));field([Informed consent:],safe("consent"))
      field([Preregistration and analysis plan:],safe("preregistration-in-text"))
    }
    part("registered-introduction",[Introduction]);part("registered-methods",[Methods])
    oni-run-in-headings({for (i,e) in nodes.enumerate(){if i==after{eth()};e};if after==none{eth()}},levels:(4,5))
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<hpq-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table or mode=="complete"{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<hpq-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<hpq-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<hpq-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("hpq-note").update(0)
      {
        show footnote:f=>{counter("hpq-note").step();context{let n=counter("hpq-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<hpq-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<hpq-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(numbering("a",item.value.mark)) #item.value.body])}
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
    title();heading(numbering:none,[Supplementary Material]);part("supplement-description",[Description])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")){s("supplementary");parbreak()}
    if has(safe("preregistration-changes")){heading(numbering:none,[Changes to the preregistered analysis plan]);safe("preregistration-changes");parbreak()}
    if mode=="supplement"{refs()}
  }
  if mode=="author-details"{details()}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(clean-body(),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="visual-abstract"{title();part("visual-abstract",[Visual abstract])}
  else if mode=="video-abstract"{title();part("video-abstract",[Video abstract text])}
  else if mode=="cover-letter"{if named{title();signatures();part("cover-letter",[Cover letter]);field([Writing assistance:],s("writing-assistance"))}}
  else if mode=="reporting-checklist"{title();statement("reporting-checklist",[Reporting checklist])}

  else{
    if named{details();pagebreak(weak:true)}else{title();stage()}
    abstract()
    pagebreak(weak:true)
    clean-body();part("figure-legends",[Additional figure legends])
    declarations()
    if not named and has(safe("data-availability")){field([Data availability:],safe("data-availability"))}
    part("sustainable-development-goals",[Sustainable development goals])
    part("notes",[Notes])
    if has(s("appendix")){
      pagebreak(weak:true)
      let a=s("appendix")
      counter(heading).update(0)
      set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
      set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      if not a.at("children",default:(a,)).any(h=>h.func()==heading and h.depth==1){heading[Appendix]}
      a
    }
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    if mode=="complete"{
      part("visual-abstract",[Visual abstract]);part("video-abstract",[Video abstract text]);if named{part("cover-letter",[Cover letter])};if has(safe("reporting-checklist")){pagebreak(weak:true);statement("reporting-checklist",[Reporting checklist])};if has(s("supplementary")) or has(s("supplement-description")) or has(safe("preregistration-changes")){pagebreak(weak:true);supp()}
    }else{
      
      if has(s("visual-abstract")){[Visual abstract is supplied separately.];parbreak()};if has(s("video-abstract")){[Video abstract text is supplied separately.];parbreak()}
      if has(s("supplementary")) or has(s("supplement-description")) or has(safe("preregistration-changes")){[Supplementary material is supplied separately.];parbreak()};if has(safe("reporting-checklist")){[Reporting checklist is supplied separately.];parbreak()}
    }
  }
}
