#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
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
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us.first()}else{a.at("affiliation",default:"")}
  })
  let orgs=units.filter(has).dedup()
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")).filter(has))
  set page(paper:"a4",margin:1in)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  set figure(gap:6pt)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:4pt,spacing:4pt)
  show table.cell:set par(leading:4pt,spacing:4pt,justify:false,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let field(l,v)=if has(v){block(width:100%,[#strong(l) #v])}
  let section(l,k)=if has(s(k)){heading(numbering:none,l);s(k)}
  let title=m("title")
  let cover=has(title) or authors.len()>0
  if cover{
    if has(title){block(width:100%,strong(title))}
    if authors.len()>0 {
      block(width:100%,authors.enumerate().map(((i,a))=>{
        let unit=units.at(i)
        let mark=if has(unit){numbering("a",orgs.position(x=>x==unit)+1)}else{""}
        [#a.at("name",default:"")#if has(mark){super(mark)}]
      }).join([, ]))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
      for a in authors{
        if has(a.at("orcid",default:"")){field([ORCID:], [#a.at("name",default:"") #a.orcid])}
      }
      for a in authors.filter(x=>x.at("corresponding",default:false)){
        field([Correspondence to:],a.at("name",default:""))
        field([Email:],a.at("email",default:""))
      }
      field([Postal address:],m("corresponding_address"))
    }
    else if not blind { field([Postal address:],m("corresponding_address")) }
  }
  let rs=(("abstract-objective",[Objective]),("abstract-methods",[Methods]),("abstract-findings",[Findings]),("abstract-conclusion",[Conclusion]))
  let lf=(("abstract-problem",[Problem]),("abstract-approach",[Approach]),("abstract-setting",[Local setting]),("abstract-changes",[Relevant changes]),("abstract-lessons",[Lessons learnt]))
  let chosen=if art=="lessons"{lf+rs}else{rs+lf}
  let abs=has(s("abstract")) or chosen.any(x=>has(s(x.first())))
  if cover and (abs or has(s("body"))){pagebreak(weak:true)}
  if abs{
    if art!="perspective"{heading(numbering:none,[Abstract])}
    if has(s("abstract")){s("abstract")}
    for (k,l) in chosen{if has(s(k)){if art=="policy" or art=="perspective"{s(k)}else{field(l,s(k))}}}
  }
  if art!="perspective"{field([Trial registration:],m("trial_registration"))}
  if has(m("keywords")){field([Keywords:],m("keywords"))}
  if has(s("what-known")) or has(s("what-new")){
    heading(numbering:none,[What this paper adds to the literature])
    if has(s("what-known")){field([What was already known:],s("what-known"))}
    if has(s("what-new")){field([What this study adds:],s("what-new"))}
  }
  if has(s("body")){
    set par(spacing:23.4pt)
    show heading:set block(above:29.4pt,below:15.6pt,sticky:true)
    s("body")
  }
  if has(s("ethical-statement")){section([Ethical considerations],"ethical-statement")}
  if has(s("lessons-learnt")){
    block(width:100%,stroke:0.5pt+black,inset:6pt,above:6pt,below:6pt,{
      heading(numbering:none,[Box 1. Lessons learnt])
      s("lessons-learnt")
    })
  }
  if not blind{
    section([Acknowledgements],"acknowledgements")
    section([Funding],"funding")
    section([Competing interests],"conflict-of-interest")
    section([Artificial intelligence disclosure],"ai-disclosure")
  }
  if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
  }
  if has(s("tables")){s("tables")}
  if has(s("figures")){s("figures")}
  if has(s("appendix")){
    pagebreak(weak:true)
    set par(spacing:23.4pt)
    show heading:set block(above:29.4pt,below:15.6pt,sticky:true)
    s("appendix")
  }
}
