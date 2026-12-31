#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let p(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=m("document_part",default:"main")
  let kind=m("article_type",default:"research")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  show link:set text(fill:rgb("#0645AD"))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set figure.caption(position:top,separator:[. ])
  show figure.caption:c=>if c.kind in (image,table){block(width:100%,sticky:true,align(left,{
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))}else{c}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let ch=c.at("children",default:())
    if c.has("body"){ch.push(c.body)}
    ch.map(graphic-alt).flatten()
  }
  let usable-alt(body,title)=graphic-alt(body).filter(v=>has(v) and v!=number-text(title))
  show footnote.entry:e=>context{if not query(<collabra-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(v)=context{
    let start=here()
    counter("collabra-table-note").update(0)
    {
      show footnote:f=>{counter("collabra-table-note").step();context{let n=counter("collabra-table-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),n:n,body:f.body))<collabra-table-note>]}}
      v
    }
    context for x in query(selector(<collabra-table-note>).after(start).before(here())){block(width:100%,above:4pt,align(left,[#super(numbering("a",x.value.n)) #x.value.body]))}
  }
  show:oni-figures.with(layout:q=>{
    if q.kind==image{
      q.words;q.captions
      let descriptions=usable-alt(q.body,q.title)
      block(width:100%,sticky:true,above:4pt,below:4pt,align(left,[#strong[Alt text:] #if descriptions.len()>0{descriptions.join("; ")}else{[A meaningful image description is required.]}]))
      q.body
      if q.note!=none{block(q.note)}
      q.footnotes
    }else if q.kind==table{
      q.words;q.captions
      let descriptions=usable-alt(q.body,q.title)
      if descriptions.len()>0{block(width:100%,[Alt text: #descriptions.join("; ")])}
      table-body(q.body)
      if q.note!=none{block(q.note)}
      q.footnotes
    }else{oni-figure-layout(q)}
  })
  let safe(k)=s(if named{k}else{k+"-blind"})
  let field(label,v)=if has(v){block(width:100%,[#strong(label) #v])}
  let section(k,label,mandatory:false,value:none)=if p(k) or mandatory or has(value){
    heading(numbering:none,label)
    if p(k){s(k)}else if has(value){value}
    parbreak()
  }
  let safe-section(k,label,mandatory:false,default:none)=section(if named{k}else{k+"-blind"},label,mandatory:mandatory,value:default)
  let title()=if has(meta.title){block(width:100%,sticky:true,below:lead,align(center,strong(meta.title)))}
  let article()=if kind in ("rr1","rr2"){block(width:100%,align(center,if kind=="rr1"{[Registered Report — Stage 1]}else{[Registered Report — Stage 2]}))}
  let identity()=if named{
    set par(first-line-indent:0pt)
    let cs=people.filter(a=>a.at("corresponding",default:false))
    if cs.len()==0{let es=people.filter(a=>has(a.at("email",default:"")));cs=es.slice(0,calc.min(1,es.len()))}
    for a in people{
      block(width:100%,align(center,[#a.name#if a in cs{super("*")}]))
      let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      if units.len()>0{block(width:100%,align(center,units.join("; ")))}
      for (k,label) in (("department",[Department:]),("location",[Location:]),("orcid",[ORCID:]),("present_address",[Present address:])){field(label,a.at(k,default:""))}
    }
    for a in cs{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
    field([Address:],m("correspondence_address"));section("contact-details",[Contact details])
  }
  let abstract()={
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let refs()=if p("bibliography") or p("bib_manual"){
    heading(numbering:none,[References])
    if p("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let methods=(("sampling-plan",[Sampling plan]),("study-procedures",[Study procedures]),("analysis-plan",[Analysis plan]),("interpretative-plan",[Interpretative plan]),("outcome-neutral-criteria",[Outcome-neutral criteria]),("study-timeline",[Study timeline]))
  let body()={
    let v=s("body")
    let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Method],[Methods],[Materials and Methods]))
    let result=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Results],[Results and Discussion]))
    let next(index)=if index==none{none}else{let n=nodes.enumerate().find(z=>z.at(0)>index and z.at(1).func()==heading and z.at(1).depth==1);if n!=none{n.at(0)}}
    let method-end=if method==none{result}else{next(method)}
    let result-end=next(result)
    let method-extras()=if methods.any(t=>p(t.at(0))) or p("protocol-deviations"){
      if method==none{heading(numbering:none)[Methods]}
      for (k,t) in methods{if p(k){heading(level:2,numbering:none,t);s(k);parbreak()}}
      if p("protocol-deviations"){heading(level:2,numbering:none)[Protocol deviations];s("protocol-deviations");parbreak()}
    }
    let posthoc()=if p("post-hoc-analyses"){
      if result==none{heading(numbering:none)[Results]}
      heading(level:2,numbering:none)[Post hoc analyses];s("post-hoc-analyses");parbreak()
    }
    oni-run-in-headings({for (i,e) in nodes.enumerate(){if i==method-end{method-extras()};if i==result-end{posthoc()};e};if method-end==none{method-extras()};if result-end==none{posthoc()}},levels:(4,5))
    section("pilot-data",[Pilot data])
    s("figures");s("tables")
  }
  let declarations()={
    safe-section("contributions",[Contributions],mandatory:named)
    if named{section("acknowledgements",[Acknowledgements]);section("funding",[Funding information])}
    safe-section("ethics",[Ethics statement],mandatory:true,default:if m("no_human",default:false){[This study did not involve testing of human participants.]})
    safe-section("competing-interests",[Competing interests],mandatory:true,default:if m("no_conflicts",default:false){[The authors declare no competing interests.]})
    if p("supplement-description") or p("supplementary") or p("appendix") or p("audio-transcript") or p("video-transcript"){
      heading(numbering:none)[Supplemental material]
      if p("supplement-description"){s("supplement-description");parbreak()}
      if mode!="complete"{block([Supplemental material, including appendices and media transcripts, is supplied separately.])}
    }
    heading(numbering:none)[Data accessibility statement]
    if has(safe("data-accessibility")){safe("data-accessibility");parbreak()}
    field([Registered protocol:],safe("registered-protocol"))
    safe-section("ai-declaration",[Declaration of AI use])
    section("figure-legends",[Figure titles and legends])
  }
  let cover-keys=("cover-letter","rr-scientific-case","rr-support-approvals","rr-timeline","rr-data-sharing","rr-registration","rr-withdrawal","rr-reviewer-suggestions","rr-archive-confirmation","rr-protocol-confirmation","rr-no-prior-data")
  let has-cover()=cover-keys.any(p) or kind in ("rr1","rr2")
  let cover()=if named{
    title();article();identity()
    section("cover-letter",[Cover letter],mandatory:kind in ("rr1","rr2"))
    let stage1=(("rr-scientific-case",[Scientific case]),("rr-support-approvals",[Support and approvals]),("rr-timeline",[Anticipated timeline]),("rr-data-sharing",[Data sharing commitment]),("rr-registration",[Protocol registration commitment]),("rr-withdrawal",[Withdrawal notice commitment]),("rr-reviewer-suggestions",[Suggested or opposed reviewers]))
    let stage2=(("rr-archive-confirmation",[Public archive confirmation]),("rr-protocol-confirmation",[Protocol link confirmation]),("rr-no-prior-data",[Data collection and analysis timing confirmation]))
    for (k,label) in stage1{section(k,label,mandatory:kind=="rr1" and k!="rr-reviewer-suggestions")}
    for (k,label) in stage2{section(k,label,mandatory:kind=="rr2")}
  }
  let supplemental()={
    title();heading(numbering:none)[Supplemental material]
    field([File type:],m("supplement_file_type"))
    if p("supplement-description"){s("supplement-description");parbreak()}
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if p("appendix"){
      counter(heading).update(0)
      set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
      let a=s("appendix")
      if not a.at("children",default:(a,)).any(h=>h.func()==heading and h.depth==1){heading[Additional material]}
      a
    }
    s("supplementary")
    section("audio-transcript",[Audio transcript])
    section("video-transcript",[Video transcript])
    if mode=="supplement"{refs()}
  }
  if mode=="title"{title();article();identity()}
  else if mode=="cover"{cover()}
  else if mode=="supplement"{supplemental()}
  else{
    if named{title();article();identity();pagebreak(weak:true)}
    title();article();abstract()
    body()
    section("notes",[Notes])
    refs();declarations()
    if mode=="complete"{if p("supplementary") or p("appendix") or p("audio-transcript") or p("video-transcript") or p("supplement-description"){pagebreak(weak:true);supplemental()};if named and has-cover(){pagebreak(weak:true);cover()}}
    else if named and has-cover(){block([The cover letter is supplied separately.])}
  }
}
