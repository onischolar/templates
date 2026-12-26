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
  let part=m("document_part",default:"Complete manuscript")
  let blind=m("is_blind",default:false) or part=="Anonymous manuscript"
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let art=m("article_type",default:"Original Article")
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:(x:1.25in,y:1in),numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:13pt,spacing:13pt,first-line-indent:0pt,justify:true)
  set par.line(numbering:"1",numbering-scope:"document",number-clearance:8pt)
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
  let title-page=part in ("Complete manuscript","Title page") and not blind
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
    field("Running title:",m("running_title"))
    field("Disclaimers:",m("disclaimers"))
    field("Word Count:",m("total_word_count"))
    field("Number of figures, videos and tables:",m("figure_table_count"))
    if has(s("author-contributions")){
      block(sticky:true,strong([Contributions:]))
      s("author-contributions")
    }
    if part=="Title page"{
      let confidential=(("acknowledgements","Acknowledgments:"),("funding","Funding:"),("conflict-of-interest","Conflicts of Interest:"),("ethical-statement","Ethical Statement:"),("ai-disclosure","AI Disclosure:"))
      for (k,label) in confidential{field(label,s(k))}
    }
  }
  if part!="Title page"{
    let keys=if art in ("Case Report","Case Series","Case Report: iMDT Corner"){("abstract-background","abstract-case-description","abstract-conclusions")}
      else if art=="Narrative Review"{("abstract-background-objective","abstract-methods","abstract-key-content","abstract-conclusions")}
      else if art=="Study Protocol"{("abstract-background","abstract-methods","abstract-discussion","abstract-registration")}
      else{("abstract-background","abstract-methods","abstract-results","abstract-conclusions")}
    let labels=if art in ("Case Report","Case Series","Case Report: iMDT Corner"){("Background:","Case Description:","Conclusions:")}
      else if art=="Narrative Review"{("Background and Objective:","Methods:","Key Content and Findings:","Conclusions:")}
      else if art=="Study Protocol"{("Background:","Methods:","Discussion:","Registration:")}
      else{("Background:","Methods:","Results:","Conclusions:")}
    let abs=has(s("abstract")) or keys.any(k=>has(s(k)))
    let kw=m("keywords_list",default:())
    let hi=has(s("highlights"))
    if title-page and (has(m("title")) or authors.len()>0) and (abs or kw.len()>0 or hi or has(s("body"))){pagebreak(weak:true)}
    if not title-page and has(m("title")){block(sticky:true,strong(m("title")))}
    if abs{
      block(sticky:true,strong([Abstract]))
      if has(s("abstract")){s("abstract")}
      for (i,k) in keys.enumerate(){if has(s(k)){field(labels.at(i),s(k))}}
    }
    if kw.len()>0{field("Keywords:",kw.join("; "))}
    if hi or has(s("body")){
      if abs or kw.len()>0{pagebreak(weak:true)}
      if hi{
        block(sticky:true,strong([Highlight box]))
        line(length:100%,stroke:0.5pt)
        s("highlights")
        line(length:100%,stroke:0.5pt)
      }
      {
        set par(spacing:13pt+10pt*0.5)
        show heading:set block(above:13pt+10pt)
        s("body")
      }
    }
    if not blind and has(s("acknowledgements")){
      heading(numbering:none,[Acknowledgments])
      s("acknowledgements")
    }
    let notes=(("reporting-guidelines","Reporting Checklist:"),("data-availability","Data Sharing Statement:"),("peer-review-file","Peer Review File:"),("funding","Funding:"),("conflict-of-interest","Conflicts of Interest:"),("ethical-statement","Ethical Statement:"),("ai-disclosure","AI Disclosure:"))
    let shown=notes.filter(((k,label))=>has(s(k)) and (not blind or k in ("reporting-guidelines","data-availability","peer-review-file")))
    if shown.len()>0{
      heading(numbering:none,[Footnote])
      for (k,label) in shown{field(label,s(k))}
    }
    if has(s("bibliography")){
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:10pt,leading:13pt,entry-spacing:13pt)
    }
    if has(s("tables")){
      heading(numbering:none,[Tables])
      s("tables")
    }
    if has(s("figures")){
      heading(numbering:none,[Figures])
      s("figures")
    }
    if has(s("videos")){
      heading(numbering:none,[Videos])
      s("videos")
    }
    if has(s("figure-legends")){
      heading(numbering:none,[Legends])
      s("figure-legends")
    }
    if has(s("appendix")){
      heading(numbering:none,[Supplementary Appendix])
      counter(heading).update(0)
      set heading(numbering:"A.1")
      {
        set par(spacing:13pt+10pt*0.5)
        show heading:set block(above:13pt+10pt)
        s("appendix")
      }
    }
    if has(s("supplementary")){
      heading(numbering:none,[Supplementary Material])
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      show figure.where(kind:image):set figure(numbering:n=>[S#n])
      show figure.where(kind:table):set figure(numbering:n=>[S#n])
      s("supplementary")
    }
  }
}
