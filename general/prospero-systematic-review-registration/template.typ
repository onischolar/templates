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
  set text(font:latin-sans,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:7pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:5pt)
  show heading.where(level:2):set text(size:11pt,weight:"bold")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:6):set text(size:11pt,weight:"regular",style:"italic")
  set table(align:left+top)
  show table.cell:set par(leading:3pt,spacing:7pt,justify:false)
  set figure(gap:8pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  let ans(c)={
    show heading:set text(size:11pt,weight:"regular",style:"italic")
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
    render-bib(s("bibliography"),size:11pt,leading:3pt,entry-spacing:7pt,hanging-indent:8mm)
  }
  block(text(size:16pt,weight:"bold",[PROSPERO Systematic Review Registration Draft]))
  heading("REVIEW TITLE AND BASIC DETAILS")
  heading(level:2,"Review title")
  if has(title){title}
  if authors.len()>0{block(above:6pt,authors.join(", "))}

  if ("condition","rationale","objective","keywords","country",).any(k=>has(s(k))){
    sec("condition","Condition or domain being studied",level:2)
    sec("rationale","Rationale for the review",level:2)
    sec("objective","Review objective",level:2)
    sec("keywords","Keywords",level:2)
    sec("country","Country",level:2)
  }
  if ("timeline",).any(k=>has(s(k))){
    heading(level:1,"TIMELINE OF THE REVIEW")
    sec("timeline","Review timeline",level:2)
  }
  if ("population","intervention","comparator","study-design","context",).any(k=>has(s(k))){
    heading(level:1,"ELIGIBILITY CRITERIA")
    sec("population","Population",level:2)
    sec("intervention","Intervention or exposure",level:2)
    sec("comparator","Comparator or control",level:2)
    sec("study-design","Study design",level:2)
    sec("context","Context",level:2)
  }
  if ("protocol",).any(k=>has(s(k))){
    heading(level:1,"AVAILABILITY OF FULL PROTOCOL")
    sec("protocol","Availability of full protocol",level:2)
  }
  if ("databases","search-other","search-dates","search-language","search-strategy","screening",).any(k=>has(s(k))){
    heading(level:1,"SEARCHING AND SCREENING")
    sec("databases","Main bibliographic databases",level:2)
    sec("search-other","Other methods of identifying studies",level:2)
    sec("search-dates","Search date restrictions",level:2)
    sec("search-language","Search language restrictions",level:2)
    sec("search-strategy","Search strategy",level:2)
    sec("screening","Selection process",level:2)
  }
  if ("extraction","risk-of-bias","reporting-bias","certainty",).any(k=>has(s(k))){
    heading(level:1,"DATA COLLECTION PROCESS")
    sec("extraction","Data extraction",level:2)
    sec("risk-of-bias","Study risk of bias or quality assessment",level:2)
    sec("reporting-bias","Reporting bias assessment",level:2)
    sec("certainty","Certainty assessment",level:2)
  }
  if ("outcomes-main","outcomes-additional",).any(k=>has(s(k))){
    heading(level:1,"OUTCOMES TO BE ANALYSED")
    sec("outcomes-main","Main outcomes",level:2)
    sec("outcomes-additional","Additional outcomes",level:2)
  }
  if ("synthesis",).any(k=>has(s(k))){
    heading(level:1,"PLANNED DATA SYNTHESIS")
    sec("synthesis","Strategy for data synthesis",level:2)
  }
  if ("team","affiliation","funding","conflicts","peer-review","contact",).any(k=>has(s(k))){
    heading(level:1,"REVIEW AFFILIATION, FUNDING AND PEER REVIEW")
    sec("team","Review team",level:2)
    sec("affiliation","Review affiliation",level:2)
    sec("funding","Funding source",level:2)
    sec("conflicts","Conflicts of interest",level:2)
    sec("peer-review","Peer review",level:2)
    sec("contact","Named contact",level:2)
  }
  if ("stage","dissemination",).any(k=>has(s(k))){
    heading(level:1,"REVIEW STATUS")
    sec("stage","Review status",level:2)
    sec("dissemination","Dissemination plans",level:2)
  }
  sec("abstract","Summary")
  if has(s("body")){ans(s("body"))}
  sec("acknowledgements","Acknowledgments")
  bib("References")
  sec("appendix","Appendix")
}
