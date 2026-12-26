#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  set page(paper:"us-letter",margin:2cm,header:none,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2pt,spacing:8pt,justify:false)
  set table(align:left+top)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:8pt,below:2pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:498.6pt,it)).height<=180pt {block(breakable:false,it)} else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let raw(k)=slots.at(k,default:[])
  let has(k)=raw(k) not in (none,[],[ ],"") and measure(block(width:498.6pt,raw(k))).height>.1pt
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
  let head(h)=block(width:100%,above:8pt,below:2pt,sticky:true,strong(h))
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
  let kind=val(meta.at("grant_type",default:""))
  let fit=(
    fallis:[Relevance to the B.W. Fallis Research Grant],
    graduate:[Relevance to the Goals of the Grant],
    research:[Relevance to the Goals of the Grant],
    poppy:[Relevance to the Care of Veterans, Their Families, or Older Adults in Manitoba],
    foundation:[Relevance to Professional Foundations],
  ).at(kind,default:[Relevance to the Goals of the Grant])
  let show-default=not ("abstract","background","objectives","literature","framework","body","risks","mobilization","feasibility","significance","relevance").any(k=>has(k))
  let groups=(
    ("background",[Rationale and Background for the Study]),
    ("objectives",[Purpose and Objectives]),
    ("literature",[Literature Review]),
    ("framework",[Conceptual Framework]),
    ("body",[Methods]),
    ("risks",[Challenges and Mitigation Strategies]),
    ("mobilization",[Knowledge Translation and Mobilization Plan]),
    ("feasibility",[Timeframe and Feasibility]),
    ("significance",[Significance of the Project]),
    ("relevance",fit),
  )
  if title!=""{head(title)}else{head([MCNHR Research Proposal])}
  if authors.len()>0{participants()}
  for (k,h) in groups{
    if k=="background" and has("abstract"){
      head(h)
      raw("abstract");parbreak()
      if has(k){raw(k);parbreak()}
    }else if has(k) or (show-default and k!="framework"){
      section(k,h)
    }
  }
  if kind!="graduate"{
    if has("program-fit"){section("program-fit",[Fit with the Applicant’s Program of Research])}
    if has("future-funding"){section("future-funding",[Plans for Future Funding])}
    if not blind and has("team"){section("team",[Team Experience and Contributions])}
  }
  if refs{
    pagebreak(weak:true)
    head([References])
    render-bib(raw("bibliography"),size:12pt,leading:2pt,entry-spacing:2pt)
  }
  separate("budget-justification",[Budget Justification and Explanation])
  separate("edi",[Equity, Diversity and Inclusion and Sex- and Gender-Based Analysis])
  separate("appendix",[Appendices])
}
