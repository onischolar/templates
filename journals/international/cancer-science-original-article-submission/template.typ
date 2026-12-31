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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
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
  show footnote.entry:e=>context if not query(<cas-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<cas-source-note>).any(x=>x.value==e.note.location()){e}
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
        #a.name#if details and has(a.at("present_address",default:"")){footnote(a.present_address)}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
       ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){if orgs.len()>1{[#authors.filter(a=>u in units(a)).map(a=>a.name).join([, ])];parbreak()};[#(i+1) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      field([Fax:],m("correspondence_fax"));field([Lead contact:],m("lead_contact"))
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"))
    }
  }
  let value(k,status,empty)=if has(safe(k)){safe(k)}else if m(status) in ("none","not-applicable"){empty}else{[Not supplied.]}
  let declared(k,status,empty:[N/A])=if has(safe(k)){safe(k)}else if m(status)=="not-applicable"{empty}else{[Not supplied.]}
  let decls()={
    if named{part("acknowledgements",[Acknowledgments]);part("author-contributions",[Author Contributions]);field([Writing assistance:],s("writing-assistance"))}
    if has(safe("funding")){heading(numbering:none,[Funding Information]);safe("funding");parbreak()}
    heading(numbering:none,[Conflict of Interest]);value("conflict-of-interest","conflict_status",[The authors have no conflict of interest.]);parbreak()
    heading(numbering:none,[Ethics Statement])
    for (label,v) in (([Approval of the research protocol by an Institutional Review Board:],declared("ethics","ethics_status")),([Informed Consent:],declared("consent","consent_status")),([Registry and the Registration No. of the study/trial:],declared("clinical-registration","registration_status")),([Animal Studies:],declared("animal-studies","animal_status"))){field(label,v)}
    field([Declaration of Helsinki:],safe("helsinki-compliance"));field([Consent for publication:],safe("consent-publication"));field([Data availability:],safe("data-availability"))
  }
  let details()={title();signatures();field([Word count:],m("word_count"));field([Tables and figures:],m("display_count"));field([Supporting information:],m("supporting_count"))}
  let abstract()={
     let fields=(("abstract-objective",[Introduction]), ("abstract-methods",[Methods]), ("abstract-results",[Results]), ("abstract-conclusions",[Conclusion]))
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
     if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))};part("abbreviations",[Abbreviations]);part("practitioner-points",[Practitioner Points])
   }
   let statement(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let declarations()={decls()}
  let clean-body()={
    let v=s("body");let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Methods],[Method],[Materials and Methods],[Materials and methods]))
    let after=if method==none{nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Results],[Discussion],[Results and Discussion]))}else{let next=nodes.enumerate().find(p=>p.at(0)>method and p.at(1).func()==heading and p.at(1).depth==1);if next!=none{next.at(0)}}
    let eth()=if has(safe("ai-disclosure")){
      if method==none{heading(numbering:none,[Methods])}
      field([AI disclosure:],safe("ai-disclosure"))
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<cas-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if mode=="revision"{[is supplied separately.]}else{[appears after References.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<cas-art> #if not only{if mode=="revision"{[Unnumbered table is supplied separately.]}else{[Unnumbered table appears after References.]}}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<cas-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<cas-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("cas-note").update(0)
      {
        show footnote:f=>{counter("cas-note").step();context{let n=counter("cas-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<cas-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<cas-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(numbering("a",item.value.mark)) #item.value.body])}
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
  else if mode=="review-response"{title();statement("review-response",[Response to reviewers])}
  else if mode=="cover-letter"{if named{title();signatures();part("cover-letter",[Cover letter]);if m("subject_category")!="unspecified"{field([Subject category:],m("subject_category"))}
    for (k,label) in (("cover-originality",[Originality and exclusive submission]),("cover-authorship-confirmation",[Author agreement and authorship criteria]),("cover-corresponding-rationale",[Corresponding author rationale]),("cover-permissions",[Permissions]),("cover-novelty",[Novel findings]),("cover-length-justification",[Length justification])){part(k,label)}
    field([Writing assistance:],s("writing-assistance"))}}
  else if mode=="reporting-checklist"{title();statement("reporting-checklist",[Reporting checklist])}

  else{
    if named{details();pagebreak(weak:true)}else{title()}
    abstract()
    pagebreak(weak:true)
    {
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<cas-source-note>]);[(#f.body)]}
      capture(clean-body())
    }
    part("figure-legends",[Additional figure legends])
    declarations()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    if has(s("appendix")){
      pagebreak(weak:true);context{
        let old=counter(heading).get();counter(heading).update(0)
        set heading(numbering:"I",supplement:[Appendix])
        show heading.where(level:1):e=>context{block(width:100%,sticky:true,strong([Appendix #numbering("I",counter(heading).at(e.location()).first()). #e.body]))}
        let v=s("appendix");let nodes=v.at("children",default:(v,))
        if not nodes.any(e=>e.func()==heading and e.depth==1){heading[Additional material]}
        v
        counter(heading).update(old)
      }
    }
    context if query(<cas-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image)}
    if has(s("supporting-information-list")){part("supporting-information-list",[Supporting information])}
    else if has(s("supplementary")){heading(numbering:none,[Supporting information]);[Supporting material is supplied separately.];parbreak()}
    if mode!="revision"{
      context if query(<cas-art>).any(x=>x.value.kind==table){pagebreak(weak:true);replay(table)}
      context if query(<cas-art>).any(x=>x.value.kind==image){pagebreak(weak:true);replay(image,graphics:true,art-only:true)}
    }
    if mode=="complete"{
      if has(safe("review-response")){pagebreak(weak:true);statement("review-response",[Response to reviewers])}
      if named{part("cover-letter",[Cover letter]);if m("subject_category")!="unspecified"{field([Subject category:],m("subject_category"))};for (k,label) in (("cover-originality",[Originality and exclusive submission]),("cover-authorship-confirmation",[Author agreement and authorship criteria]),("cover-corresponding-rationale",[Corresponding author rationale]),("cover-permissions",[Permissions]),("cover-novelty",[Novel findings]),("cover-length-justification",[Length justification])){part(k,label)}};if has(safe("reporting-checklist")){pagebreak(weak:true);statement("reporting-checklist",[Reporting checklist])};if has(s("supplementary")){pagebreak(weak:true);supp()}
    }else{
      
      if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()};if has(safe("reporting-checklist")){[Reporting checklist is supplied separately.];parbreak()}
    }
  }
}
