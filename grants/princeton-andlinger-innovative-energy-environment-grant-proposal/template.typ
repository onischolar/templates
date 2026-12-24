#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  set page(paper:"us-letter",margin:1in,header:none,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2pt,spacing:6pt,justify:false)
  set table(align:left+top)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:2pt,below:2pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:468pt,it)).height<=180pt {block(breakable:false,it)} else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let raw(k)=slots.at(k,default:[])
  let has(k)=raw(k) not in (none,[],[ ],"") and measure(block(width:468pt,raw(k))).height>.1pt
  let clear(v)=if v in (none,""){""}else{v}
  let p(k)=clear(meta.at(k,default:""))
  let blind=meta.at("is_blind",default:false)
  let seed=p("grant_type")=="seed"
  let listed=if blind{()}else{meta.at("authors",default:())}
  let people=if seed{listed.slice(0,calc.min(listed.len(),2))}else{listed}
  let field(a,k)=clear(a.at(k,default:""))
  let units(a)=a.at("affiliation_list",default:()).map(u=>{
    let en=field(u,"name_en")
    if en==""{field(u,"name")}else{en}
  }).filter(v=>v!="").dedup()
  let title=p("title")
  set document(title:title,author:people.map(a=>field(a,"name")).filter(v=>v!=""))
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  let head(h)=block(width:100%,above:7pt,below:4pt,sticky:true,strong(h))
  let field-block(k,h)={
    head(h)
    if has(k){raw(k);parbreak()}
  }
  let sections=(("background",[Background]),("body",[Objectives and Approach])) + (if seed { (("outcomes",[Expected Outcomes and Future Plans]),) } else { (("team",[Team Members’ Expertise and Roles]),("outcomes",[Expected Outcomes]),("future",[Future Plans])) })
  let cover=title!="" or people.len()>0 or has("abstract") or ("budget_request","start_date","duration","initiatives").any(k=>p(k)!="")
  let narrative=sections.any(x=>has(x.first()))
  let budgets=has("budget-justification")
  if title!=""{
    block(width:100%,above:0pt,below:11pt,sticky:true,strong(title))
  } else {
    block(width:100%,above:0pt,below:11pt,sticky:true,strong[Grant for Innovative Research in Energy and the Environment])
  }
  if people.len()>0{
    head([Principal Investigators])
    for (i,a) in people.enumerate(){
      let name=field(a,"name")
      if name!=""{
        let job=field(a,"title")
        let affs=units(a)
        block(above:0pt,below:0pt,breakable:false,{
          strong(name)
          if job!=""{[; #job]}
          if affs.len()>0{[; #affs.join("; ")]}
        })
      }
    }
  }
  for (k,label) in (("budget_request",[Requested Budget]),("start_date",[Anticipated Start Date]),("duration",[Project Duration]),("initiatives",[Andlinger Research Initiatives])) {
    if p(k)!=""{block(above:1pt,below:1pt,[#strong(label): #p(k)])}
  }
  field-block("abstract",[Abstract])
  if narrative or (not cover and not refs and not budgets){
    if cover{pagebreak(weak:true)}
    head([Project Description])
    for (k,h) in sections{
      if k!="team" or not blind {field-block(k,h)}
    }
  }
  if refs{
    pagebreak(weak:true)
    head([References Cited])
    render-bib(raw("bibliography"),size:12pt,leading:2pt,entry-spacing:6pt)
  }
  if budgets{
    pagebreak(weak:true)
    field-block("budget-justification",[Budget Rationale])
  }
  for (k,h) in (("cv",[NSF-Style Biographical Sketches]),("current-support",[Current and Pending Research Funding])){
    if not blind and has(k){pagebreak(weak:true);field-block(k,h)}
  }
}
