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
  set page(paper:"us-letter",margin:1in,numbering:"1",header:context{set text(size:12pt);grid(columns:(1fr,auto),if has(m("short_title")){upper(m("short_title"))}else{[]},str(counter(page).get().first()))},footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show table:set par.line(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<vio-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<vio-source-note>).any(x=>x.value==e.note.location()){e}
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
  let value(k,status,empty)=if has(safe(k)){safe(k)}else if m(status) in ("none","not-applicable"){empty}else{[Not supplied.]}
  let decls()={
    part("author-note",[Author Note]);part("acknowledgements",[Acknowledgments]);part("author-contributions",[Author Contributions])
    part("conflict-of-interest",[Conflict of interest]);part("funding",[Funding]);part("ethics",[Ethics approval])
    part("consent",[Consent to participate]);part("consent-publication",[Consent for publication]);part("data-availability",[Data availability])
    field([AI disclosure:],s("ai-disclosure"));field([Writing assistance:],s("writing-assistance"))
  }
  let details()={title();field([Submission date:],m("submission_date"));signatures();if named{decls()}}
  let abstract()={
     let fields=(("abstract-objective",[Objective]), ("abstract-methods",[Method]), ("abstract-results",[Results]), ("abstract-conclusions",[Conclusions]))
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
     if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))};part("public-significance",[Public Significance Statement])
   }
   let statement(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let declarations()={field([Consent for publication:],safe("consent-publication"));if not named{field([AI disclosure:],safe("ai-disclosure"));field([Writing assistance:],safe("writing-assistance"))}}
  let clean-body()={
    let v=s("body");let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let top=e=>e.func()==heading and e.depth==1
    let pos(names)=nodes.position(e=>top(e) and e.body in names)
    let end(pos)=if pos==none{none}else{let n=nodes.enumerate().find(p=>p.at(0)>pos and top(p.at(1)));if n!=none{n.at(0)}}
    let intro=pos(([Introduction],[INTRODUCTION]));let method=pos(([Method],[Methods],[Materials and Methods],[Materials and methods]));let discuss=pos(([Discussion],[DISCUSSION]))
    let iend=if intro==none{method}else{end(intro)}
    let mend=if method==none{pos(([Results],[Discussion]))}else{end(method)}
    let dend=end(discuss)
    let hlabel=([Hypotheses],[Research questions],[Hypotheses and research questions])
    let ilabel=(prevention-clinical-policy:[Prevention, Clinical, and Policy Implications],prevention:[Prevention Implications],clinical:[Clinical Implications],policy:[Policy Implications],prevention-clinical:[Prevention and Clinical Implications],prevention-policy:[Prevention and Policy Implications],clinical-policy:[Clinical and Policy Implications]).at(m("implications_heading",default:"prevention-clinical-policy"))
    let specs=(("limitations",([Limitations],[Study limitations]),[Limitations]),("future-research-directions",([Future Research Directions],[Future research directions],[Future research]),[Future Research Directions]),("implications",([Implications],[Clinical implications],[Clinical Implications],[Policy implications],[Policy Implications],[Prevention implications],[Prevention Implications],ilabel),ilabel))
    let existing(labels)=nodes.any(e=>e.func()==heading and e.body in labels)
    let hyp()=if has(s("hypotheses-research-questions")) and not existing(hlabel){
      if intro==none{heading(numbering:none,[Introduction])};heading(level:2,numbering:none,[Hypotheses and research questions]);s("hypotheses-research-questions");parbreak()
    }
    let ethics()=if has(safe("ethics")) or has(safe("consent")){
      if method==none{heading(numbering:none,[Method])};field([Ethics approval:],safe("ethics"));field([Informed consent:],safe("consent"))
    }
    let finish-discussion()={
      let todo=specs.filter(x=>has(s(x.at(0))) and not existing(x.at(1)))
      if todo.len()>0{if discuss==none{heading(numbering:none,[Discussion])};for (k,labels,label) in todo{heading(level:2,numbering:none,label);s(k);parbreak()}}
    }
    for (i,e) in nodes.enumerate(){
      if i==iend{hyp()};if i==mend{ethics()};if i==dend{finish-discussion()};e
      if e.func()==heading{if e.body in hlabel and has(s("hypotheses-research-questions")){s("hypotheses-research-questions");parbreak()};for (k,labels,label) in specs{if e.body in labels and has(s(k)){s(k);parbreak()}}}
    }
    if iend==none{hyp()};if mend==none{ethics()};if dend==none{finish-discussion()}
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<vio-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #[appears after References.]])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<vio-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<vio-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<vio-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("vio-note").update(0)
      {
        show footnote:f=>{counter("vio-note").step();context{let n=counter("vio-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<vio-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<vio-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(numbering("a",item.value.mark)) #item.value.body])}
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
  else if mode=="cover-letter"{if named{title();signatures();part("cover-letter",[Cover letter]);field([Writing assistance:],s("writing-assistance"));part("sample-overlap",[Related publications and dataset overlap])}}
  else if mode=="reporting-checklist"{title();statement("reporting-checklist",[Reporting checklist])}

  else{
    if named{details();pagebreak(weak:true)}else{title();field([Submission date:],m("submission_date"))}
    pagebreak(weak:true);abstract()
    pagebreak(weak:true)
    capture(clean-body());part("figure-legends",[Additional figure legends])
    declarations();field([Data availability:],safe("data-availability"))
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<vio-art>).any(x=>x.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<vio-art>).any(x=>x.value.kind==image){pagebreak(weak:true);replay(image,graphics:true)}
    part("appendix",[Appendix])
    if mode=="complete"{
      if named{part("cover-letter",[Cover letter])};if has(safe("reporting-checklist")){pagebreak(weak:true);statement("reporting-checklist",[Reporting checklist])};if has(s("supplementary")){pagebreak(weak:true);supp()}
    }else{
      
      if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()};if has(safe("reporting-checklist")){[Reporting checklist is supplied separately.];parbreak()}
    }
  }
}
