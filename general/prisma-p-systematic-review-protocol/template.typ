#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let authors=if m("is_blind",d:false){()}else{meta.at("authors",default:()).map(a=>a.at("name",default:"")).filter(x=>has(x))}
  let title=m("title")
  set document(title:if has(title){title}else{none},author:authors)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:8pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:5pt)
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:6):set text(size:12pt,weight:"regular",style:"italic")
  set table(align:left+top)
  show table.cell:set par(leading:4pt,spacing:8pt,justify:false)
  set figure(gap:8pt)
  show figure.caption:set par(leading:4pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  let ans(c)={
    show heading:set text(size:12pt,weight:"regular",style:"italic")
    show heading:set block(above:12pt,below:5pt,sticky:true)
    c
  }
  let sec(k,l,level:1)=if has(s(k)){
    heading(level:level,l)
    ans(s(k))
    parbreak()
  }
  let bib(l)=if has(s("bibliography")){
    heading(level:1,l)
    render-bib(s("bibliography"),size:12pt,leading:4pt,entry-spacing:8pt,hanging-indent:8mm)
  }
  block(text(size:15pt,weight:"bold",[Systematic Review Protocol]))
  if has(title){block(above:6pt,below:8pt,text(weight:"bold",title))}
  if authors.len()>0{block(authors.join(", "))}
  sec("abstract","Summary")
  if ("update","registration","author-contact","author-contributions","amendments","funding","sponsor","role-of-sponsor",).any(k=>has(s(k))){
    heading(level:1,"Administrative information")
    sec("update","Update of previous review (1b)",level:2)
    sec("registration","Registration (2)",level:2)
    sec("author-contact","Author contact (3a)",level:2)
    sec("author-contributions","Author contributions (3b)",level:2)
    sec("amendments","Amendments (4)",level:2)
    sec("funding","Sources of support (5a)",level:2)
    sec("sponsor","Sponsor (5b)",level:2)
    sec("role-of-sponsor","Sponsor or funder role (5c)",level:2)
  }
  if ("rationale","objectives",).any(k=>has(s(k))){
    heading(level:1,"Introduction")
    sec("rationale","Rationale (6)",level:2)
    sec("objectives","Objectives (7)",level:2)
  }
  if ("eligibility","information-sources","search-strategy","record-management","selection","collection","data-items","outcomes","bias","synthesis-criteria","synthesis-methods","additional-analyses","narrative-synthesis","meta-bias","confidence",).any(k=>has(s(k))){
    heading(level:1,"Methods")
    sec("eligibility","Eligibility criteria (8)",level:2)
    sec("information-sources","Information sources (9)",level:2)
    sec("search-strategy","Search strategy (10)",level:2)
    sec("record-management","Data management (11a)",level:2)
    sec("selection","Selection process (11b)",level:2)
    sec("collection","Data collection (11c)",level:2)
    sec("data-items","Data items (12)",level:2)
    sec("outcomes","Outcomes and prioritization (13)",level:2)
    sec("bias","Risk of bias (14)",level:2)
    sec("synthesis-criteria","Criteria for synthesis (15a)",level:2)
    sec("synthesis-methods","Summary measures and synthesis (15b)",level:2)
    sec("additional-analyses","Additional analyses (15c)",level:2)
    sec("narrative-synthesis","Non-quantitative synthesis (15d)",level:2)
    sec("meta-bias","Meta-bias (16)",level:2)
    sec("confidence","Confidence in cumulative evidence (17)",level:2)
  }
  if has(s("body")){ans(s("body"))}
  sec("acknowledgements","Acknowledgments")
  bib("References")
  sec("appendix","Appendix")
}
