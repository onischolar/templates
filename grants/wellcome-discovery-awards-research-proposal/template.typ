#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"vision")
  set document(title:if has(m("title")){m("title")}else{[Wellcome Research Proposal]})
  set page(paper:"a4",margin:20mm,numbering:if mode in ("references","summary","outputs"){none}else{"1"},number-align:center+bottom)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:4.5pt)
  set figure(gap:9pt)
  show figure:set par(spacing:6pt)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set text(size:11pt)
  show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
  show footnote.entry:set text(size:11pt)
  let title()=if m("include_title",d:"yes")=="yes" and has(m("title")){
    block(width:100%,sticky:true,below:6pt,text(weight:"bold",m("title")))
  }
  let narrative(b)={
    set par(spacing:10pt)
    b
  }
  if mode=="vision"{
    title()
    for (key,label) in (("aims",[Aims and research questions]),("outcomes",[Expected outcomes]),("background",[Background]),("approach",[Approach and challenges]),("workplan",[Workplan and milestones])){
      if has(s(key)){heading(label);narrative(s(key))}
    }
    if has(s("body")){narrative(s("body"))}
  }else if mode=="additional"{
    title()
    if has(s("additional-information")){narrative(s("additional-information"))}else if has(s("body")){narrative(s("body"))}
  }else if mode=="references"{
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:3pt,entry-spacing:3pt,hanging-indent:10mm)}else{title()}
  }else if mode=="outputs"{
    title()
    if ("output-types","output-metadata","output-timing","output-repository","output-access","output-limits",).any(k=>has(s(k))){
      heading("Data and software outputs")
      if has(s("output-types")){heading(level:2,"Data and software outputs");narrative(s("output-types"))}
      if has(s("output-metadata")){heading(level:2,"Metadata and documentation");narrative(s("output-metadata"))}
      if has(s("output-timing")){heading(level:2,"When to share data or software");narrative(s("output-timing"))}
      if has(s("output-repository")){heading(level:2,"Repository and location");narrative(s("output-repository"))}
      if has(s("output-access")){heading(level:2,"Discovery, access and reuse");narrative(s("output-access"))}
      if has(s("output-limits")){heading(level:2,"Limits to sharing");narrative(s("output-limits"))}
    }
    if ("output-materials",).any(k=>has(s(k))){
      heading("Research materials")
      if has(s("output-materials")){heading(level:2,"Research materials and availability");narrative(s("output-materials"))}
    }
    if ("output-people","output-storage","output-costs","output-preservation",).any(k=>has(s(k))){
      heading("Resources and costs required")
      if has(s("output-people")){heading(level:2,"People and skills");narrative(s("output-people"))}
      if has(s("output-storage")){heading(level:2,"Storage and computation");narrative(s("output-storage"))}
      if has(s("output-costs")){heading(level:2,"Access costs");narrative(s("output-costs"))}
      if has(s("output-preservation")){heading(level:2,"Deposition and preservation");narrative(s("output-preservation"))}
    }
    if ("output-ip","output-protection","output-health",).any(k=>has(s(k))){
      heading("Intellectual property")
      if has(s("output-ip")){heading(level:2,"IP expected");narrative(s("output-ip"))}
      if has(s("output-protection")){heading(level:2,"Protection of IP");narrative(s("output-protection"))}
      if has(s("output-health")){heading(level:2,"Health benefits and use of IP");narrative(s("output-health"))}
    }
    if has(s("body")){narrative(s("body"))}
    if has(s("bibliography")){heading("Draft references");render-bib(s("bibliography"),size:11pt,leading:3pt,entry-spacing:3pt,hanging-indent:8mm)}
  }else if mode=="summary"{
    if has(s("abstract")){narrative(s("abstract"))}else if has(s("body")){narrative(s("body"))}else{title()}
  }
}
