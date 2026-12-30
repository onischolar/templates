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
  let journal=m("journal",default:"Journal of Clinical Oncology")
  let blind=m("is_blind",default:false)
  let degrees=m("author_degrees").split(";").map(str.trim)
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading:set block(sticky:true,above:15.6pt,below:15.6pt)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set math.equation(numbering:"(1)")
  let field(label,value)=if has(value){block(width:100%,[#strong(label) #value])}
  if m("document_mode",default:"main")=="cover-letter"{
    block(width:100%,below:15.6pt,strong(m("title")))
    field("Journal:",journal)
    if not blind and has(s("cover-letter")){s("cover-letter")}
  }else{
  if has(m("title")) or authors.len()>0{
    if has(m("title")){block(width:100%,below:15.6pt,strong(m("title")))}
    if not blind{
      if authors.len()>0{
        block(width:100%,below:15.6pt,authors.enumerate().map(((i,a))=>{
          let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
          [#a.at("name",default:"")#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}#if marks.len()>0{super(marks.join(","))}]
        }).join([, ]))
      }
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1))#u])}
      field("Running title:",m("running_title"))
      if has(s("equal-contribution")){s("equal-contribution")}
      for a in contacts{
        let i=authors.position(x=>x==a)
        let addr=m("correspondence_address")
        let bits=(a.at("name",default:""),if has(addr){addr}else{units.at(i).join(", ")}).filter(has)
        field("Corresponding author:",[#bits.join(", ")#if has(a.at("email",default:"")){[. Email: #a.email]}])
      }
      if contacts.len()==0{field("Corresponding author:",m("correspondence_address"))}
      field("Research support:",s("funding"))
      field("Corresponding author social handle:",m("correspondence_social"))
      field("Correspondence phone:",m("correspondence_phone"))
      field("Correspondence fax:",m("correspondence_fax"))
      field("Previous presentation:",m("presentation"))
      field("Word count:",m("total_word_count"))
      field("Number of figures and tables:",m("figure_table_count"))
      field("Other notes:",m("disclaimers"))
      field("Originality statement:",s("originality-statement"))
    }
  }
  let keys=("abstract-background","abstract-methods","abstract-results","abstract-conclusions")
  let labels=(if journal in ("JCO Oncology Practice","JCO Global Oncology"){"INTRODUCTION:"}else{"PURPOSE:"},if journal=="JCO Oncology Practice"{"METHODS AND MATERIALS:"}else if m("article_type")=="Review Article"{"DESIGN:"}else{"PATIENTS AND METHODS:"},"RESULTS:","CONCLUSION:")
  let abs=has(s("abstract")) or keys.any(k=>has(s(k)))
  let kw=m("keywords_list",default:())
  if (has(m("title")) or authors.len()>0) and (abs or kw.len()>0 or has(s("body"))){pagebreak(weak:true)}
  if has(s("context-objective")) or has(s("context-knowledge")) or has(s("context-relevance")){
    block(sticky:true,strong([Context Summary]))
    field("Key Objective:",s("context-objective"))
    field("Knowledge Generated:",s("context-knowledge"))
    if journal in ("JCO Oncology Practice","JCO Global Oncology","JCO Precision Oncology"){field("Relevance:",s("context-relevance"))}
    else if has(s("context-relevance")){field("Relevance (editor supplied, if applicable):",s("context-relevance"))}
  }
  if abs{
    block(sticky:true,strong([Abstract]))
    if has(s("abstract")){s("abstract")}
    for (i,k) in keys.enumerate(){if has(s(k)){field(labels.at(i),s(k))}}
  }
  if kw.len()>0{field("Keywords:",kw.join(", "))}
  let ai=s(if blind{"ai-disclosure-blind"}else{"ai-disclosure"})
  let ai-content=if has(ai){ai}else if m("no_ai_use",default:false){[The authors did not use AI or large language model tools in manuscript preparation or research.]}else{none}
  if has(s("body")) or has(ai-content){
    set par(spacing:24.6pt)
    show heading:set block(above:31pt,below:15.6pt)
    let body=s("body")
    let items=if has(body){body.at("children",default:(body,))}else{()}
    let is-methods(h)=h.func()==heading and h.depth==1 and lower(number-text(h.body)) in ("methods","materials and methods","methods and materials","patients and methods","methodology","study methods")
    let has-methods=items.any(is-methods)
    let emitted=false
    let in-methods=false
    for n in items{
      if n.func()==heading and n.depth==1{
        if in-methods and has(ai-content) and not emitted{field("AI disclosure:",ai-content);emitted=true}
        in-methods=is-methods(n)
        if not has-methods and not emitted and has(ai-content) and lower(number-text(n.body)) in ("results","results and discussion","discussion","conclusion","conclusions"){
          heading(numbering:none,[Methods]);field("AI disclosure:",ai-content);emitted=true
        }
      }
      n
    }
    if not emitted and has(ai-content){
      if not in-methods{heading(numbering:none,[Methods])}
      field("AI disclosure:",ai-content)
    }
  }
  if has(s("data-availability")){heading(numbering:none,[Data Sharing Statement]);s("data-availability")}
  if has(s("code-availability")){heading(numbering:none,[Code Availability]);s("code-availability")}
  if not blind{
    if has(s("author-contributions")){heading(numbering:none,[Authors' Contributions]);s("author-contributions")}
    if has(s("acknowledgements")){heading(numbering:none,[Acknowledgments]);s("acknowledgements")}
    if has(s("conflict-of-interest")){heading(numbering:none,[Disclosures]);s("conflict-of-interest")}
    if has(s("ethical-statement")){heading(numbering:none,[Ethical Statement]);s("ethical-statement")}
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  if has(s("tables")){heading(numbering:none,[Tables]);s("tables")}
  if has(s("figure-legends")){heading(numbering:none,[Figure Legends]);s("figure-legends")}
  if has(s("figures")){heading(numbering:none,[Figures]);s("figures")}
  if has(s("graphical-abstract")){
    heading(numbering:none,[Graphical Abstract])
    {show figure.where(kind:image):set figure(numbering:none);s("graphical-abstract")}
  }
  if has(s("appendix")){
    heading(numbering:none,[Appendix])
    counter(heading).update(0)
    set heading(numbering:"A.1")
    s("appendix")
  }
  if has(s("supplementary")){
    pagebreak(weak:true)
    heading(numbering:none,[Supplementary Material])
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(supplement:[Supplementary Fig.],numbering:n=>[S#n])
    show figure.where(kind:table):set figure(supplement:[Supplementary Table],numbering:n=>[S#n])
    s("supplementary")
  }
  if not blind and has(s("cover-letter")){block(above:12pt)[Cover letter is supplied separately.]}
  }
}
