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
  let val(v)=if v in (none,""){""}else{v}
  let title=val(meta.at("title",default:""))
  let blind=meta.at("is_blind",default:false)
  let authors=if blind{()}else{meta.at("authors",default:())}
  let af(a,k)=val(a.at(k,default:""))
  let units(a)=a.at("affiliation_list",default:()).map(u=>{
    let en=af(u,"name_en")
    if en==""{af(u,"name")}else{en}
  }).filter(v=>v!="").dedup()
  set document(title:title,author:authors.map(a=>af(a,"name")).filter(v=>v!=""))
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  let head(h)=block(width:100%,above:8pt,below:4pt,sticky:true,strong(h))
  let section(k,h)={
    head(h)
    if has(k){raw(k);parbreak()}
  }
  let separate(k,h)=if has(k){pagebreak(weak:true);section(k,h)}
  let participants()={
    for a in authors {
      let n=af(a,"name")
      let role=af(a,"title")
      let aff=units(a)
      if n!=""{
        block(width:100%,above:0pt,below:0pt,breakable:false,{
          strong(n)
          if role!=""{[; #role]}
          if aff.len()>0{[; #aff.join("; ")]}
        })
      }
    }
  }
  let sections=(
    ("goals",[Project Goals and Rationale]),
    ("alignment",[Alignment with Sustainability and MCSI Research Themes]),
    ("body",[Work Plan]),
    ("innovation",[Differentiation from Previous Approaches]),
    ("validation",[Validation of Sustainability Claims]),
    ("impact",[External Funding Potential and Broader Impact]),
    ("milestones",[Success Metrics and Project Milestones]),
  )
  if title!=""{head(title)}else{head([MCSI Research Seed Grant Proposal])}
  if authors.len()>0{head([Investigators]);participants()}
  for (k,h) in sections{
    if k=="goals" and has("abstract"){
      head(h);raw("abstract");parbreak()
      if has(k){raw(k);parbreak()}
    }else if k!="validation" or has(k){
      section(k,h)
    }
  }
  if refs{
    pagebreak(weak:true)
    head([References])
    render-bib(raw("bibliography"),size:12pt,leading:2pt,entry-spacing:6pt)
  }
  if has("budget") or has("budget-justification") or has("match"){
    pagebreak(weak:true)
    head([Budget and Justification])
    if has("budget"){raw("budget");parbreak()}
    if has("budget-justification"){raw("budget-justification");parbreak()}
    if has("match"){section("match",[Matching Funds])}
  }
  if not blind{
    separate("cv",[Biographical Sketches])
    separate("current-support",[Related Current Support])
    separate("support-letter",[Matching Funds Support Letter])
    separate("reviewers",[Suggested External Reviewers])
  }
}
