#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let part=if m("document_part",default:"auto")=="auto"{if m("journal_profile",default:"shared")=="abs"{"Anonymous manuscript"}else{"Complete manuscript"}}else{m("document_part")}
  let blind=meta.is_blind
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let art=m("article_type",default:"Original Article")
  let tgh=m("journal_profile",default:"shared")=="tgh" or (m("journal_profile",default:"shared")=="abs" and part=="Complete manuscript")
  let tp=tgh or m("journal_profile",default:"shared") in ("tp","abs")
  let tp-value(k)=s(if blind{k+"-blind"}else{k})
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:(x:1.25in,y:1in),numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:13pt,spacing:13pt,first-line-indent:0pt,justify:true)
  let main=part=="Anonymous manuscript"
  let separate=part in ("Tables file","Figures file","Supplementary appendix","Cover letter")
  set par.line(numbering:if m("line_numbers",default:true) and not separate{"1"}else{none},numbering-scope:"document",number-clearance:8pt)
  set heading(numbering:(..ns)=>{
    let nums=ns.pos()
    if nums.len()==1{[#nums.first().]}else{nums.map(str).join(".")}
  })
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:2):set text(weight:"regular")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(sticky:true,above:13pt,below:13pt)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[ ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set text(size:10pt,weight:"bold")
  show figure.caption:set par(leading:13pt,first-line-indent:0pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:13pt)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set math.equation(numbering:"(1)")
  let field(label,value)=if has(value){block(width:100%,[#strong(label) #value])}
  let title-page=not blind and not separate
  if title-page and (has(m("title")) or authors.len()>0 or (m("correspondence_degree"),m("correspondence_address"),m("correspondence_phone")).any(has)){
    block(sticky:true,strong([TITLE PAGE]))
    field("Title:",m("title"))
    if authors.len()>0{
      field("Authors:",authors.enumerate().map(((i,a))=>{
        let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
        [#a.at("name",default:"")#if marks.len()>0{super(marks.join(","))}#if has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}]
      }).join([, ]))
    }
    if orgs.len()>0{
      block(sticky:true,strong([Affiliation:]))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1))#u])}
    }
    for a in contacts{
      let i=authors.position(x=>x==a)
      let addr=m("correspondence_address")
      let bits=(a.at("name",default:""),m("correspondence_degree"),if has(addr){addr}else{units.at(i).join(", ")}).filter(has)
      field("Correspondence to:",[#bits.join(", ")#if has(m("correspondence_phone")){[. Tel: #m("correspondence_phone")]}#if has(a.at("email",default:"")){[. Email: #a.email]}])
    }
    if contacts.len()==0{
      let bits=(m("correspondence_degree"),m("correspondence_address"),if has(m("correspondence_phone")){[Tel: #m("correspondence_phone")]}else{none}).filter(has)
      if bits.len()>0 {field("Correspondence to:",bits.join([; ]))}
    }
    for (label,k) in (("Running title:","running_title"),("Disclaimers:","disclaimers"),("Word Count:","total_word_count"),("Number of figures, videos and tables:","figure_table_count")){field(label,m(k))}
    if has(s("author-contributions")){block(sticky:true,strong([Contributions:]));s("author-contributions")}
    if part=="Title page"{
      let confidential=(("acknowledgements","Acknowledgments:"),("funding","Funding:"),("conflict-of-interest","Conflicts of Interest:"),("ethical-statement","Ethical Statement:"),("ai-disclosure","AI Disclosure:"))
      for (k,label) in confidential{field(label,s(k))}
    }
  }
  let research-ai=tp-value("ai-research-methods")
  let writing-ai=tp-value("ai-writing-acknowledgments")
  let tp-body(doc)=if (not tp or art!="Original Article") and not has(research-ai){doc}else{
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let rs=if tp and art=="Original Article"{tp-value("reporting-guidelines")}
    let es=if tp and art=="Original Article"{tp-value("ethical-statement")}
    let method-tail()={if has(es){es;parbreak()};if has(research-ai){heading(level:2,numbering:none)[Use of AI in research];research-ai;parbreak()}}
    let method-note=has(es) or has(research-ai)
    let intro=nodes.position(e=>e.func()==heading and e.depth==1 and e.body==[Introduction])
    let meth=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Methods],[Materials and Methods],[Materials and methods]))
    let ri=if intro!=none{nodes.enumerate().find(p=>p.at(0)>intro and p.at(1).func()==heading and p.at(1).depth==1)}
    let ei=if meth!=none{nodes.enumerate().find(p=>p.at(0)>meth and p.at(1).func()==heading and p.at(1).depth==1)}
    if intro==none and has(rs){heading([Introduction]);rs;parbreak()}
    if meth==none and method-note and intro==none{heading([Methods]);method-tail()}
    for (i,e) in nodes.enumerate(){
      if ri!=none and i==ri.at(0) and has(rs){rs;parbreak()}
      if ei!=none and i==ei.at(0) and method-note{method-tail()}
      if meth==none and intro!=none and ri!=none and i==ri.at(0) and method-note{heading([Methods]);method-tail()}
      e
    }
    if intro!=none and ri==none and has(rs){rs;parbreak()}
    if meth!=none and ei==none and method-note{method-tail()}
    if meth==none and intro!=none and ri==none and method-note{heading([Methods]);method-tail()}
  }
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<ame-art>])
      if not only and not (tgh and not main){block(width:100%,[#f.supplement #if n!=none{n} is supplied separately.])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<ame-art> #if not only and not (tgh and not main){[Unnumbered table is supplied separately.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<ame-hidden-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  let notes-of(c)=if c==none{()}else if c.func()==footnote{(c.body,)}else{c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  let mark(n)=("†","‡","§","¶").at(calc.rem(n - 1,4))* (calc.floor((n - 1)/4)+1)
  let replay(kind,legends:false,art-only:false)=context for (i,p) in query(<ame-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and not legends{pagebreak(weak:true)}
    let label=if p.n!=none{[#p.supplement #p.n. #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("ame-note").update(0)
      {
        show footnote:f=>{counter("ame-note").step();context [#super(mark(counter("ame-note").get().first()))#metadata(f.location())<ame-hidden-note>]}
        p.body
      }
      if p.note!=none{block(p.note)}
      for (j,n) in notes-of(p.body).enumerate(){block(width:100%,[#super(mark(j+1)) #n])}
    }else{
      if not legends{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[#p.supplement #p.n])}}else if label!=none{block(width:100%,label)}
    }
    if not art-only and p.translated!=none{block(p.translated)}
    if not art-only and kind!=table and p.note!=none{block(p.note)}
    if not art-only{p.footnotes}
  }
  show footnote.entry:e=>context if not query(<ame-hidden-note>).any(m=>m.value==e.note.location()){e}
  let cover-letter()=if not blind{
    field("Title:",m("title"))
    for (k,label) in (("cover-letter",[Cover letter]),("ai-cover-letter",[Disclosure of AI use])){if has(s(k)){heading(numbering:none,label);s(k)}}
  }
  if separate{
    if part=="Cover letter"{cover-letter()}
    else if part=="Supplementary appendix"{
      for (k,label) in (("appendix",[Supplementary Appendix]),("supplementary",[Supplementary Material])){if has(s(k)){heading(numbering:none,label);s(k)}}
    }else{
      set footnote.entry(separator:none)
      capture([#s("body")#s("tables")#s("figures")],only:true)
      if part=="Tables file"{heading(numbering:none,[Tables]);replay(table)}
      else{heading(numbering:none,[Figures]);replay(image);s("figure-legends")}
    }
  }else if part!="Title page"{
    let keys=if art in ("Case Report","Case Series","Case Report: iMDT Corner"){("abstract-background","abstract-case-description","abstract-conclusions")}
      else if art=="Narrative Review"{("abstract-background-objective","abstract-methods","abstract-key-content","abstract-conclusions")}
      else if art=="Study Protocol"{("abstract-background","abstract-methods","abstract-discussion","abstract-registration")}
      else{("abstract-background","abstract-methods","abstract-results","abstract-conclusions")}
    let labels=if art in ("Case Report","Case Series","Case Report: iMDT Corner"){("Background:","Case Description:","Conclusions:")}
      else if art=="Narrative Review"{("Background and Objective:","Methods:","Key Content and Findings:","Conclusions:")}
      else if art=="Study Protocol"{("Background:","Methods:","Discussion:","Registration:")}
      else{("Background:","Methods:","Results:","Conclusions:")}
    let abs=has(s("abstract")) or keys.any(k=>has(s(k))) or has(s("abstract-registration"))
    let kw=m("keywords_list",default:())
    let hi-fields=(("highlight-key-findings",[Key findings]),("highlight-known-and-new",[What is known and what is new?]),("highlight-implication",[What is the implication, and what should change now?]))
    let hi=has(s("highlights")) or hi-fields.any(p=>has(s(p.first())))
    if title-page and (has(m("title")) or authors.len()>0) and (abs or kw.len()>0 or hi or has(s("body"))){pagebreak(weak:true)}
    if not title-page and has(m("title")){block(sticky:true,strong(m("title")))}
    if abs{
      block(sticky:true,strong([Abstract]))
      if has(s("abstract")){s("abstract")}
      for (i,k) in keys.enumerate(){if has(s(k)){field(labels.at(i),s(k))}}
      if "abstract-registration" not in keys and has(s("abstract-registration")){field("Registration:",s("abstract-registration"))}
    }
    if kw.len()>0{field("Keywords:",kw.join("; "))}
    if hi or has(s("body")) or (tp and (has(tp-value("reporting-guidelines")) or has(tp-value("ethical-statement")))) or has(research-ai) or (main and (has(s("tables")) or has(s("figures")))){
      if abs or kw.len()>0{pagebreak(weak:true)}
      if hi{
        block(sticky:true,strong([Highlight box]))
        line(length:100%,stroke:0.5pt)
        s("highlights")
        for (k,label) in hi-fields{if has(s(k)){field(label,s(k))}}
        line(length:100%,stroke:0.5pt)
      }
      {
        set par(spacing:13pt+10pt*0.5)
        show heading:set block(above:13pt+10pt)
        if main or tgh{capture([#tp-body(s("body"))#s("tables")#s("figures")])}else{tp-body(s("body"))}
      }
    }
    if (not blind and has(s("acknowledgements"))) or has(writing-ai){
      heading(numbering:none,[Acknowledgments])
      if not blind and has(s("acknowledgements")){s("acknowledgements")}
      if has(writing-ai){if not blind and has(s("acknowledgements")){parbreak()};writing-ai}
    }
    let notes=(("reporting-guidelines","Reporting Checklist:"),("data-availability","Data Sharing Statement:"),("peer-review-file","Peer Review File:"),("funding","Funding:"),("conflict-of-interest","Conflicts of Interest:"),("ethical-statement","Ethical Statement:"),("ai-disclosure","AI Disclosure:"))
    let blind-safe-notes=("reporting-guidelines","data-availability","peer-review-file")
    let note-value(k)=if not blind{s(k)}else if k in blind-safe-notes or (tp and k in ("ethical-statement","ai-disclosure")){s(k+"-blind")}else{none}
    let shown=notes.filter(((k,label))=>has(note-value(k)))
    if shown.len()>0{
      heading(numbering:none,[Footnote])
      for (k,label) in shown{field(label,note-value(k))}
    }
    if has(s("bibliography")){
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:10pt,leading:13pt,entry-spacing:13pt)
    }else if tp and has(s("bib_manual")){heading(numbering:none,[References]);s("bib_manual")}
    if tgh and not main{
      context if query(<ame-art>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
      context if query(<ame-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image,art-only:true)}
    }
    if main and not tgh{
      context if query(<ame-art>).any(x=>x.value.kind==image){heading(numbering:none,[Figure legends]);replay(image,legends:true)}
    }
    if not main and not tgh{
      for (k,label) in (("tables",[Tables]),("figures",[Figures])){if has(s(k)){heading(numbering:none,label);s(k)}}
    }
    if has(s("videos")){
      heading(numbering:none,[Videos])
      s("videos")
    }
    if tgh{
      context if query(<ame-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
        heading(numbering:none,[Figure legends]);replay(image,legends:true);s("figure-legends")
      }
    }else if has(s("figure-legends")){
      heading(numbering:none,[Legends])
      s("figure-legends")
    }
    if main and (has(s("appendix")) or has(s("supplementary"))){[Supplementary material is supplied separately.]}
    if not main and has(s("appendix")){
      heading(numbering:none,[Supplementary Appendix])
      counter(heading).update(0)
      set heading(numbering:"A.1")
      {
        set par(spacing:13pt+10pt*0.5)
        show heading:set block(above:13pt+10pt)
        s("appendix")
      }
    }
    if not main and has(s("supplementary")){
      heading(numbering:none,[Supplementary Material])
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      show figure.where(kind:image):set figure(numbering:n=>[S#n])
      show figure.where(kind:table):set figure(numbering:n=>[S#n])
      s("supplementary")
    }
    if not blind and (has(s("cover-letter")) or has(s("ai-cover-letter"))){
      if not main{pagebreak(weak:true);cover-letter()}else{block([The cover letter is supplied separately.])}
    }
  }
}
