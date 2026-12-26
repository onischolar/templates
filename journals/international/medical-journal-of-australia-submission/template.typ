#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let blind=m("is_blind",default:false)
  let art=m("article_type",default:"research")
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let u=a.at("affiliation_list",default:()).map(i=>i.at("name",default:"")).filter(has)
    if u.len()>0{u}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")).filter(has))
  set page(paper:"a4",margin:1in)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:8.7pt,below:8.7pt)
  show heading.where(level:2):set text(style:"italic")
  set figure(gap:6pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:4pt,spacing:4pt)
  show table.cell:set text(font:("Arial",)+latin-sans,size:8pt)
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)")
  let field(l,v)=if has(v){block(width:100%,[#strong(l) #v])}
  let section(l,k)=if has(s(k)){heading(numbering:none,l);s(k)}
  let abstract=(
    ("abstract-objective",if art=="guideline"{[Introduction:]}else{[Objective:]}),("abstract-design",if art=="systematic"{[Study design:]}else{[Design:]}),("abstract-setting",[Setting:]),("abstract-participants",[Participants:]),("abstract-intervention",[Intervention:]),("abstract-outcomes",[Main outcome measures:]),("abstract-sources",[Data sources:]),("abstract-synthesis",[Data synthesis:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusions:]),("abstract-recommendations",[Main recommendations:]),("abstract-changes",[Changes in clinical management as a result of the guideline/statement:]),("abstract-registration",if art=="systematic"{[Registration:]}else{[Trial registration:]})
  )
  if has(m("title")) {block(width:100%,strong(m("title")))}
  if authors.len()>0 {
    block(width:100%,authors.enumerate().map(((i,a))=>{
      let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
      [#a.at("name",default:"")#if marks.len()>0{super(marks.join(","))}]
    }).join([, ]))
  }
  for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
  for a in authors.filter(x=>x.at("corresponding",default:false)){
    field([Correspondence:],a.at("name",default:""))
    field([Email:],a.at("email",default:""))
  }
  field([Word count:],m("word_count"))
  if has(s("abstract")) or abstract.any(x=>has(s(x.first()))){
    heading(numbering:none,[Abstract])
    if has(s("abstract")){s("abstract")}
    for (k,l) in abstract{if has(s(k)){if art=="other"{s(k)}else{field(l,s(k))}}}
  }
  if has(m("keywords")){field([Keywords:],m("keywords"))}
  if has(s("plain-language-summary")) or ("summary-known","summary-new","summary-implications").any(k=>has(s(k))){
    block(width:100%,stroke:0.5pt+black,inset:6pt,above:10pt,below:10pt,{
      heading(numbering:none,[Plain Language Summary])
      if has(s("plain-language-summary")){s("plain-language-summary")}
      for (k,l) in (("summary-known",[The known:]),("summary-new",[The new:]),("summary-implications",[The implications:])){if has(s(k)){field(l,s(k))}}
    })
  }
  if has(s("body")){
    set par(spacing:14.7pt)
    show heading:set block(above:20.7pt,below:8.7pt,sticky:true)
    s("body")
  }
  if has(s("ethical-statement")){section([Ethics approval],"ethical-statement")}
  if not blind {
    for (k,l) in (("author-contributions",[Author Contributions]),("acknowledgements",[Acknowledgements]),("funding",[Funding]),("ai-disclosure",[Artificial Intelligence statement]),("conflict-of-interest",[Conflicts of Interest])){section(l,k)}
  }
  section([Data Sharing],"data-availability")
  if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)
  }
  if has(s("tables")){pagebreak(weak:true);s("tables")}
  if has(s("figures")){if not has(s("tables")){pagebreak(weak:true)};s("figures")}
  if has(s("appendix")){
    pagebreak(weak:true)
    set par(spacing:14.7pt)
    show heading:set block(above:20.7pt,below:8.7pt,sticky:true)
    s("appendix")
  }
}
