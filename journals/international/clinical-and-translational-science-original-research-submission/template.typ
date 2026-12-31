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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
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
  show footnote.entry:e=>context if not query(<cts-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<cts-source-note>).any(x=>x.value==e.note.location()){e}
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
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""));field([Mailing address:],a.at("address",default:""))}
      for a in authors{if has(a.at("present_address",default:"")){field([Present address (#a.name):],a.present_address)}}
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"))
    }
  }
  let value(k,status,empty)=if has(safe(k)){safe(k)}else if m(status) in ("none","not-applicable"){empty}else{[Not supplied.]}
  let details()={
    title();signatures()
    heading(numbering:none,[Conflict of Interest]);value("conflict-of-interest","conflict_status",[The authors declare no conflicts of interest.]);parbreak()
    heading(numbering:none,[Funding]);value("funding","funding_status",[No funding was received.]);parbreak()
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    field([Text word count:],m("word_count"));field([Abstract word count:],m("abstract_word_count"));field([Reference count:],m("reference_count"));field([Figure and table count:],m("display_count"))
    if named{part("prior-presentation",[Prior presentation])}
  }
  let abstract()=part("abstract",[Abstract])
  let statement(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let highlights()={
    heading(numbering:none,[Study Highlights])
    if has(s("study-highlights")){s("study-highlights");parbreak()}
    let qs=(("what-is-the-current-knowledge-on-the-topic",[What is the current knowledge on the topic?]),("what-question-did-this-study-address",[What question did this study address?]),("what-does-this-study-add-to-our-knowledge",[What does this study add to our knowledge?]),("how-might-this-change-clinical-pharmacology-or-translational-science",[How might this change clinical pharmacology or translational science?]))
    for (k,q) in qs{if has(s(k)){field(q,s(k))}else if not has(s("study-highlights")){field(q,[Not supplied.])}}
  }
  let declarations()={
    statement("data-availability",[Data availability])
    if named{
      part("acknowledgements",[Acknowledgements])
      heading(numbering:none,[Author Contributions])
      if has(s("author-contributions")){s("author-contributions");parbreak()}
      let entries=(("contribution-writing",[Wrote the manuscript:]),("contribution-design",[Designed the research:]),("contribution-performing",[Performed the research:]),("contribution-analysis",[Analyzed the data:]),("contribution-reagents",[Contributed new reagents/analytical tools:]))
      for (k,label) in entries{if has(s(k)){field(label,s(k))}else if k!="contribution-reagents" and not has(s("author-contributions")){field(label,[Not supplied.])}}
    }
  }
  let clean-body()={
    let v=s("body");let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Methods],[Method],[Materials and Methods],[Materials and methods]))
    let after=if method==none{nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Results],[Discussion],[Results and Discussion]))}else{let next=nodes.enumerate().find(p=>p.at(0)>method and p.at(1).func()==heading and p.at(1).depth==1);if next!=none{next.at(0)}}
    let eth()=if has(safe("ethics")) or has(safe("consent")) or has(safe("clinical-registration")) or has(s("statistical-analyses")) or has(safe("ai-disclosure")){
      if method==none{heading(numbering:none,[Methods])}
      field([IRB / IACUC approval:],safe("ethics"));field([Informed consent:],safe("consent"));field([Clinical trial registration:],safe("clinical-registration"));field([Statistical Analysis:],s("statistical-analyses"));field([AI disclosure:],safe("ai-disclosure"))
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<cts-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table or mode=="complete"{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<cts-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<cts-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<cts-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("cts-note").update(0)
      {
        show footnote:f=>{counter("cts-note").step();context{let n=counter("cts-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<cts-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<cts-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(numbering("a",item.value.mark)) #item.value.body])}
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
  else if mode=="graphical-abstract"{set page(numbering:none);show figure:set figure(numbering:none);show figure.caption:none;s("graphical-abstract")}
  else if mode=="revision-response"{title();statement("revision-response",[Response to reviewers])}
  else if mode=="irb-documentation"{title();statement("irb-documentation",[Ethics approval documentation])}
  else if mode=="reporting-checklist"{title();statement("reporting-checklist",[Reporting checklist])}

  else{
    details()
    pagebreak(weak:true)
    {
      set par.line(numbering:if m("line_numbers",default:true){n=>text(size:8pt,str(n))}else{none},numbering-scope:"document")
      abstract()
      pagebreak(weak:true)
      capture(clean-body())
      part("limitations",[Limitations])
      highlights()
      declarations()
      part("appendix",[Appendix])
      refs()
    }
    context if query(<cts-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none,[Figure Legends]);replay(image)}
    part("figure-legends",[Additional figure legends])
    context if query(<cts-art>).any(x=>x.value.kind==table){pagebreak(weak:true);replay(table)}
    part("supplementary-description",[Supplementary Material titles])
    if mode=="complete"{
      context if query(<cts-art>).any(x=>x.value.kind==image){pagebreak(weak:true);replay(image,graphics:true,art-only:true)}
      if named{part("cover-letter",[Cover letter])}
      if has(s("graphical-abstract")){pagebreak(weak:true);part("graphical-abstract",[Graphical abstract])}
      if has(safe("irb-documentation")){pagebreak(weak:true);statement("irb-documentation",[Ethics approval documentation])}
      if has(safe("reporting-checklist")){pagebreak(weak:true);statement("reporting-checklist",[Reporting checklist])}
      if has(safe("revision-response")){pagebreak(weak:true);statement("revision-response",[Response to reviewers])}
      if has(s("supplementary")) or has(s("supplementary-references")){pagebreak(weak:true);supp()}
    }else{
      if has(s("supplementary")) or has(s("supplementary-references")){[Supplementary material is supplied separately.];parbreak()}
    }
  }
}
