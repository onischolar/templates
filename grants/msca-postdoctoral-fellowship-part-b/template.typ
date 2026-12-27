#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  let has(x) = x not in (none, "", [], [ ])
  // Earlier and alternate draft section names share one official destination.
  let aliases = ("methodology": ("methods",), "supervision-training": ("supervision",), "experience-skills": ("experience",), "career-perspectives": ("careers",), "dissemination-exploitation": ("dissemination",), "expected-impacts": ("impact",), "host-capacity": ("capacity",), "researcher-cv": ("cv",), "organisation-overview": ("overview",), "organisation-capacity": ("organisations",), "additional-ethics": ("ethics",), "security-screening": ("security",), "green-charter": ("environment",), "commitment-letter": ("commitment",),)
  let s(k) = {
    let values = ((k,) + aliases.at(k, default: ())).map(key => slots.at(key, default: none))
    let unique = ()
    for value in values {
      if value not in (none, "", [], [ ]) and not unique.contains(value) {
        unique.push(value)
      }
    }
    if unique.len() == 0 { none } else { unique.join(parbreak()) }
  }
  let m(k, default: "") = {
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let legacy-part=m("document_part")
  let part=if legacy-part=="part-b1"{"b1"}else if legacy-part=="part-b2"{"b2"}else if legacy-part=="draft"{"draft"}else{m("part",default:"b1")}
  let draft=part=="draft"
  let global=m("fellowship",default:"european")=="global" or (legacy-part != "" and has(s("commitment-letter")))
  let title=m("title")
  let call=(m("call_id"),m("call_name")).filter(has).join(": ")
  let render(b2) = {
  let a1=("abstract","objectives","methodology","supervision-training","experience-skills","career-perspectives","dissemination-exploitation","expected-impacts","work-plan","host-capacity","body","appendix","bibliography")
  let a2=("researcher-cv","body","organisation-overview","organisation-capacity","additional-ethics","security-screening","green-charter","commitment-letter","bibliography")
  let content=(if b2{a2}else{a1}).any(k=>has(s(k)))
  let visible=has(title) or content

  let head=if visible{
    {set text(font:("Calibri",)+latin-sans,size:8pt)
      set par(leading:1pt,spacing:0pt)
      if has(call){align(left,[Call: #call])}
      align(right,text(fill:rgb("#808080"),[EU Grants: Application form (HE MSCA PF): V5.0 – 27.03.2026]))
    }
  }
  let foot=if visible{
    context {
      if not draft and not b2 and content and counter(page).get().first()==counter(page).final().first(){
        block(width:100%,below:4pt,align(center,text(font:("Times New Roman",)+latin-serif,size:9pt,[— End of page count (max 10 pages) —])))
      }
    block(width:90%,fill:rgb("#d9d9d9"),stroke:0.5pt+black,inset:(x:2pt,y:3pt),align(center,context text(font:("Calibri",)+latin-sans,size:9pt,[Part B#if draft { if b2 {"-2"} else {"-1"} } - Page #counter(page).display("1") of #if b2{counter(page).final().first()}else{[10]}])))
    }
  }
  set page(paper:"a4",margin:15mm,header:head,footer:foot,header-ascent:15%,footer-descent:20%)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:1.65pt,spacing:1.65pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:14pt)
  show heading:set block(sticky:true,above:12.65pt,below:4pt)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,style:"italic")
  show heading.where(level:4):set text(size:11pt,style:"normal")
  show heading.where(level:5):set text(size:11pt,style:"normal")
  show heading.where(level:6):set text(size:11pt,style:"normal")
  set figure(gap:6pt)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:1.65pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,justify:false)
  set math.equation(numbering:"(1)")
  let rule(label)=block(width:100%,above:6pt,below:8pt,grid(columns:(1fr,auto,1fr),column-gutter:4pt,align:center+horizon,line(length:100%,stroke:(dash:"dashed",paint:black,thickness:0.5pt)),text(size:11pt,label),line(length:100%,stroke:(dash:"dashed",paint:black,thickness:0.5pt))))
  let prose(x)={
    show heading: set text(size: 11pt, weight: "bold", style: "normal")
    show heading.where(level: 2): set text(size: 11pt, weight: "bold", style: "italic")
    show heading.where(level: 3): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 5): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 6): set text(size: 11pt, weight: "regular", style: "italic")
    set par(first-line-indent:1.2em)
    show heading:set par(first-line-indent:0pt)
    x
  }
  let section(label,key,level:2)=if has(s(key)){heading(level:level,numbering:none,label);prose(s(key))}
  let print-refs()=if has(s("bibliography")) or slots.at("bib_manual", default: none) != none or slots.at("bib_entries", default: ()).len() > 0{heading(level:2,numbering:none,[References]);render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:1.65pt)}
  if visible{
    v(18pt)
    if not b2{
      align(center,text(size:12pt,weight:"bold",[PART B TEMPLATE]))
      rule([Start of page count (max 10 pages)])
    }
    block(width:100%,below:10pt,sticky:true,align(center,text(size:14pt,weight:"bold",underline(if b2{[Part B-2]}else{[Part B-1]}))))
    if b2{align(center,emph(strong([(No overall page limit applied)])))}
    // A title is kept in PDF metadata. On an otherwise empty draft display the actual user title.
    if not content and has(title){block(width:100%,align(center,strong(title)))}
  }
  if not b2{
    if has(s("abstract")){prose(s("abstract"));parbreak()}
    if ("objectives","methodology","supervision-training","experience-skills").any(k=>has(s(k))){
      heading(numbering:none,[1\. Excellence])
      section([1.1 Quality and pertinence of the project’s research and innovation objectives (and the extent to which they are ambitious, and go beyond the state of the art)],"objectives")
      section([1.2 Soundness of the proposed methodology (including interdisciplinary approaches, consideration of the gender dimension and other diversity aspects if relevant for the research project, and the quality of open science practices).],"methodology")
      section([1.3 Quality of the supervision, training and of the two-way transfer of knowledge between the researcher and the host],"supervision-training")
      section([1.4 Quality and appropriateness of the researcher’s professional experience, competences and skills],"experience-skills")
    }
    if has(s("body")){prose(s("body"))}
    if ("career-perspectives","dissemination-exploitation","expected-impacts").any(k=>has(s(k))){
      heading(numbering:none,[2\. Impact])
      section([2.1 Credibility of the measures to enhance the career perspectives and employability of the researcher and contribution to his/her skills development],"career-perspectives")
      section([2.2 Suitability and quality of the measures to maximise expected outcomes and impacts, as set out in the dissemination and exploitation plan, including communication activities],"dissemination-exploitation")
      section([2.3 The magnitude and importance of the project’s contribution to the expected scientific, societal and economic impacts],"expected-impacts")
    }
    if has(s("work-plan")) or has(s("host-capacity")){
      heading(numbering:none,[3\. Quality and Efficiency of the Implementation])
      section([3.1 Quality and effectiveness of the work plan, assessment of risks and appropriateness of the effort assigned to work packages],"work-plan")
      section([3.2 Quality and capacity of the host institutions and participating organisations, including hosting arrangements],"host-capacity")
    }
    if has(s("appendix")){prose(s("appendix"))}
    print-refs()
  }else{
    if has(s("researcher-cv")) or (not draft and has(s("body"))){
      heading(numbering:none,[4\. CV of the researcher])
      if has(s("researcher-cv")){prose(s("researcher-cv"))}
      if not draft and has(s("body")){prose(s("body"))}
    }
    if not draft { print-refs() }
    if has(s("organisation-overview")) or has(s("organisation-capacity")){
      heading(numbering:none,[5\. Capacity of the Participating Organisation(s)])
      if has(s("organisation-overview")){
        block(width:100%,above:12.65pt,below:6pt,sticky:true,strong([5.1 Template table: #emph([Overview of Participating Organisations])]))
        {set table(stroke:0.5pt+black,inset:5pt,fill:(x,y)=>if y==0{rgb("#d9d9d9")}else{none});prose(s("organisation-overview"))}
      }
      if has(s("organisation-capacity")){
        block(width:100%,above:12.65pt,below:6pt,sticky:true,strong([5.2 Template table: #emph([Capacity of the Participating Organisations])]))
        {set table(stroke:0.5pt+black,inset:5pt);prose(s("organisation-capacity"))}
      }
    }
    section([6\. Additional ethics information],"additional-ethics",level:1)
    section([7\. Additional information on security screening],"security-screening",level:1)
    section([8\. Environmental considerations in light of the MSCA Green Charter],"green-charter",level:1)
    if global{section([9\. Required for Global Fellowships only: Letter of commitment from the associated partner hosting the outgoing phase],"commitment-letter",level:1)}
  }
  }
  set document(title: if title in (none, "") { "Research proposal" } else { title }, author: ())
  if draft { render(false); pagebreak(weak: true); counter(page).update(1); render(true) } else { render(part == "b2") }
}
