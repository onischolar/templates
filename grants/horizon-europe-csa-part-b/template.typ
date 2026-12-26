#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  let has(x) = x not in (none, "", [], [ ])
  let s(k) = slots.at(k, default: none)
  let val(k) = {
    let a = meta.at(k, default: "")
    if a == none { "" } else { str(a) }
  }
  let title = meta.at("title", default: "")
  let call = (val("call_id"), val("call_name")).filter(has).join(" — ")
  let limit = if val("page_limit") != "" { val("page_limit") } else if val("funding_type") == "lump-sum" { "28" } else { "25" }
  let blind = meta.at("is_blind", default: false)
  let active = has(title) or ("body", "abstract", "participants", "objectives", "methodology", "impact-pathways", "dissemination", "work-plan", "consortium-capacity", "appendix", "bibliography", "bib_manual", "impact-summary-1", "impact-summary-2", "work-packages", "work-package-description", "deliverables", "milestones", "critical-risks", "staff-effort", "subcontracting", "purchase-costs").any(k => has(s(k)))
  show: oni-academic-defaults.with(table-align:left)
  set document(title: if has(title) { title } else { [Coordination and Support Action] })
  let header = if active {
    set text(font:("Calibri",)+latin-sans, size:8pt)
    set par(justify:false,leading:1pt,spacing:0pt)
    if has(call) { align(left,[Call: #call]) }
    align(right,text(fill:rgb("#666666"))[EU Grants: Application form (HE CSA): V5.1 – 22.01.2026])
  }
  let footer = if active {
    block(width:100%,fill:rgb("#d9d9d9"),stroke:.5pt,inset:3pt,align(center,context text(font:("Arial",)+latin-sans,size:9pt,[Part B - Page #counter(page).display("1") of #limit])))
  }
  set page(paper:"a4",margin:15mm,header:header,footer:footer,header-ascent:25%,footer-descent:35%)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:1.8pt,spacing:5pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:13pt,below:5pt)
  show heading:set par(justify:false)
  set table(align:left+top)
  set figure(gap:6pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.where(kind:table):set figure.caption(position:top)
  let section(label,key,level:2)=if has(s(key)){
    heading(level:level,numbering:none,label)
    s(key)
  }
  let form-table(label,key)=if has(s(key)){
    block(width:100%,sticky:true,above:13pt,below:6pt,strong(label))
    {
      set table(stroke:.5pt+black,inset:5pt,align:left+top,fill:(x,y)=>if y==0 {rgb("#eeeeee")}else{none})
      s(key)
    }
  }
  if active {
    v(10pt)
    block(width:100%,below:10pt,sticky:true,align(center,text(size:20pt,weight:"bold")[Proposal template Part B: technical description]))
    if has(title) {
      block(width:100%,stroke:.5pt,inset:4pt,below:10pt,sticky:true,align(center,text(size:14pt,weight:"bold",title)))
    }
  }
  if not blind { form-table([List of participants],"participants") }
  if has(s("abstract")) { s("abstract"); parbreak() }
  if has(s("objectives")) or has(s("methodology")){
    heading(numbering:none,[1\. Excellence])
    section([1.1 Objectives],"objectives")
    section([1.2 Coordination and/or support measures and methodology],"methodology")
  }
  if has(s("body")) { s("body") }
  if has(s("impact-pathways")) or has(s("dissemination")) {
    heading(numbering:none,[2\. Impact])
    section([2.1 Project’s pathways towards impact],"impact-pathways")
    section([2.2 Measures to maximise impact - Dissemination, exploitation and communication],"dissemination")
  }
  let impacts = ("impact-summary-1","impact-summary-2").filter(k=>has(s(k)))
  if impacts.len()>0 {
    pagebreak(weak:true)
    for (i,k) in impacts.enumerate() {
      page(paper:"a4",flipped:true,margin:15mm,header:header,footer:footer,[
        #if i==0 { heading(numbering:none,[2.3 Summary]); text(weight:"bold",fill:rgb("#007aa2"))[KEY ELEMENT OF THE IMPACT SECTION]; parbreak() }
        #set table(stroke:.5pt+rgb("#0099bf"),inset:6pt,align:left+top,fill:(x,y)=>if y==0{rgb("#e1f3f7")}else{none})
        #show table.cell.where(y:0):set text(weight:"bold")
        #s(k)
      ])
    }
  }
  if has(s("work-plan")) or has(s("consortium-capacity")) {
    heading(numbering:none,[3\. Quality and efficiency of the implementation])
    section([3.1 Work plan and resources],"work-plan")
    section([3.2 Capacity of participants and consortium as a whole],"consortium-capacity")
  }
  let tables = (([Table 3.1a: List of work packages],"work-packages"),([Table 3.1b: Work package description],"work-package-description"),([Table 3.1c: List of Deliverables],"deliverables"),([Table 3.1d: List of milestones],"milestones"),([Table 3.1e: Critical risks for implementation],"critical-risks"),([Table 3.1f: Summary of staff effort],"staff-effort"),([Table 3.1g: Subcontracting costs items],"subcontracting"),([Table 3.1h: Purchase costs items (major equipment costs)],"purchase-costs"))
  if tables.any(pair=>has(s(pair.last()))) { heading(numbering:none,[Tables for section 3.1]) }
  for (label,key) in tables { form-table(label,key) }
  if has(s("appendix")) { s("appendix") }
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none,[References])
    if has(s("bibliography")) { s("bibliography") } else { s("bib_manual") }
  }
}
