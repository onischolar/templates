#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  let has(x) = x not in (none, "", [], [ ])
  let s(k) = slots.at(k, default: none)
  let m(k, default: "") = {
    let x = meta.at(k, default: default)
    if x == none { default } else { x }
  }
  let stage = m("proposal_stage", default: "full")
  let first = stage == "stage-one"
  let blind = m("is_blind", default: false)
  let limit = if has(m("page_limit")) { m("page_limit") } else if first { "10" } else if stage == "lump-sum" { "45" } else { "40" }
  let call = (m("call_id"),m("call_name")).filter(has).join(" — ")
  let title = m("title")
  let visible = has(title) or ("abstract","body","participants","objectives-ambition","methodology","impact-pathways","dissemination","impact-summary-1","impact-summary-2","work-plan","consortium-capacity","work-packages","work-package-description","deliverables","milestones","critical-risks","staff-effort","subcontracting","purchase-costs","appendix","bibliography").any(k=>has(s(k)))
  let head = if visible {
    {set text(font: ("Calibri",) + latin-sans,size:8pt)
      set par(leading:1pt,spacing:0pt)
      if has(call){align(left,[Call: #call])}
      align(right, text(fill:rgb("#808080"),if first {[EU Grants: Application form (HE 1st stage RIA and IA): V 5.0 – 05.11.2025]}else{[EU Grants: Application form (HE RIA and IA): V5.1 – 22.01.2026]}))
    }
  }
  let foot = if visible {block(width:100%,fill:rgb("#d9d9d9"),stroke:0.5pt+black,inset:(x:2pt,y:3pt),align(center,context text(font: ("Calibri",) + latin-sans,size:9pt,[Part B - Page #counter(page).display("1") of #limit])))}
  set document(title: title, author: ())
  set page(paper:"a4",margin:15mm,header:head,footer:foot,header-ascent:18%,footer-descent:35%)
  set text(font: ("Times New Roman",) + latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:1.65pt,spacing:1.65pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:12.65pt,below:4pt)
  show heading.where(level:2):set text(weight:"bold")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:1.65pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,justify:false)
  set math.equation(numbering:"(1)")
  let prose(x)={
    set par(first-line-indent:1.2em)
    show heading:set par(first-line-indent:0pt)
    x
  }
  let section(label,key,level:2)=if has(s(key)){heading(level:level,numbering:none,label);prose(s(key))}
  let bounded-table(label,key)=if has(s(key)){
    block(width:100%,above:12.65pt,below:6pt,sticky:true,text(weight:"bold",label))
    {set table(stroke:0.5pt+black,inset:5pt,fill:(x,y)=>if y==0 and key!="participants"{rgb("#eeeeee")}else{none});s(key)}
  }
  if visible {
    v(if first{8pt}else{20pt})
    block(width:100%,below:8pt,sticky:true,align(center,text(size:20pt,weight:"bold",[Proposal template Part B: technical description])))
    if has(title){block(width:100%,below:10pt,sticky:true,stroke:0.5pt+black,inset:3pt,align(center,text(size:14pt,weight:"bold",title)))}
  }
  if not first and not blind{bounded-table([List of participants],"participants")}
  if has(s("abstract")){prose(s("abstract"));parbreak()}
  if has(s("objectives-ambition")) or has(s("methodology")) {
    heading(numbering:none,[1\. Excellence])
    section([1.1 Objectives and ambition],"objectives-ambition")
    section([1.2 Methodology],"methodology")
  }
  if has(s("body")){prose(s("body"))}
  if has(s("impact-pathways")) or (not first and has(s("dissemination"))) {
    heading(numbering:none,[2\. Impact])
    section([2.1 Project’s pathways towards impact],"impact-pathways")
    if not first{section([2.2 Measures to maximise impact - Dissemination, exploitation and communication],"dissemination")}
  }
  if not first{
    if has(s("impact-summary-1")) or has(s("impact-summary-2")){
      pagebreak(weak:true)
      if has(s("impact-summary-1")){
        page(paper:"a4",flipped:true,margin:15mm,header:head,footer:foot,[
          #heading(numbering:none,[2.3 Summary])
          #align(left,text(fill:rgb("#00aee8"),weight:"bold",[KEY ELEMENT OF THE IMPACT SECTION]))
          #v(6pt)
          #set table(stroke:0.5pt+rgb("#00aee8"),inset:6pt,fill:(x,y)=>if y==0{rgb("#00aee8")}else{none})
          #show table.cell.where(y:0):set text(fill:white,weight:"bold")
          #show table.cell.where(y:0):set align(center)
          #s("impact-summary-1")
        ])
      }
      if has(s("impact-summary-2")){
        page(paper:"a4",flipped:true,margin:15mm,header:head,footer:foot,[
          #set table(stroke:0.5pt+rgb("#00aee8"),inset:6pt,fill:(x,y)=>if y==0{rgb("#00aee8")}else{none})
          #show table.cell.where(y:0):set text(fill:white,weight:"bold")
          #show table.cell.where(y:0):set align(center)
          #s("impact-summary-2")
        ])
      }
    }
    if has(s("work-plan")) or has(s("consortium-capacity")){
      heading(numbering:none,[3\. Quality and efficiency of the implementation])
      section([3.1 Work plan and resources],"work-plan")
      section([3.2 Capacity of participants and consortium as a whole],"consortium-capacity")
    }
    let tbls=(( [Table 3.1a: List of work packages],"work-packages"),([Table 3.1b: Work package description],"work-package-description"),([Table 3.1c: List of Deliverables],"deliverables"),([Table 3.1d: List of milestones],"milestones"),([Table 3.1e: Critical risks for implementation],"critical-risks"),([Table 3.1f: Summary of staff effort],"staff-effort"),([Table 3.1g: ‘Subcontracting costs’ items],"subcontracting"),([Table 3.1h: ‘Purchase costs’ items (major equipment costs)],"purchase-costs"))
    if tbls.any(e=>has(s(e.last()))){heading(numbering:none,[Tables for section 3.1])}
    for (label,key) in tbls{bounded-table(label,key)}
  }
  if has(s("appendix")){prose(s("appendix"))}
  if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:1.65pt)
  }
}
