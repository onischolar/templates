#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let s(k) = slots.at(k, default: [])
  let has(v) = v != none and v != "" and v != [] and v != [ ]
  let blind = meta.at("is_blind", default: false)
  let authors = if blind { () } else { meta.at("authors", default: ()) }
  let team = meta.at("application_mode", default: "team") == "team"
  set document(title: [Résumé for Research and Innovation], author: if blind {()} else {authors.map(a => a.at("name", default: ""))})
  set page(paper:"a4", margin:(left:65.2pt,right:51.05pt,top:92.15pt,bottom:68.05pt),
    background: {
      place(top+left, dx:60.95pt,dy:46.8pt,image("ukri-mark.svg",width:154.37pt))
      place(top+left, dx:65.2pt,dy:812.97pt,text(font:("Arial",)+latin-sans,size:8pt,top-edge:8pt,bottom-edge:0pt,[#strong[W] ukri.org]))
    })
  set text(font:("Arial",)+latin-sans,size:11pt,lang:"en",top-edge:11pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:0pt,leading:1.72pt,spacing:1.72pt,justify:false)
  set heading(numbering:"1.1")
  show heading: set text(size: 11pt, weight: "bold", style: "normal")
    show heading.where(level: 2): set text(size: 11pt, weight: "bold", style: "italic")
    show heading.where(level: 3): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 5): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 6): set text(size: 11pt, weight: "regular", style: "italic")
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it => context {
    let step = text.size + par.leading
    if it.placement == none { block(above:step,below:step,it) }
    else { set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute())); it }
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let navy=rgb("#1f3864")
  v(29.4pt)
  line(length:404.8pt,stroke:1.5pt+navy)
  v(0pt)
  text(size:28pt,fill:navy,top-edge:28pt,[Résumé for Research and Innovation])
  v(15.8pt)
  let instruction(n, content, gap:13pt) = {
    grid(columns:(18pt,1fr),align:left+top,text(str(n)+".") ,content)
    v(gap)
  }
  instruction(1,[The Résumé for Research and Innovation (R4RI) is a flexible template designed to allow you to showcase relevant skills and experience. The 4 modules provide a framework for inputting these.])
  instruction(2,[You may download and use this template to draft your R4RI before inputting into the Capability to Deliver section on The Funding Service system.])
  instruction(3,[General guidance on filling out your R4RI can be found on the #link("https://www.ukri.org/")[#text(fill:rgb("#0563c1"),weight:"bold",underline[UKRI website])]. However, each application is different and the R4RI template can be used in assessment in multiple ways. Please refer to the #strong[specific funding opportunity guidance] for details on how it will be assessed.],gap:18pt)
  instruction(4,[If opportunity guidance states you are required to fill out an R4RI as a team, you may find the following table of use. Add or delete rows as necessary. The table #underline[does] count towards word limits.],gap:18pt)
  instruction(5,[If applying as an individual, delete this table as it #underline[does] count towards word limits],gap:14.6pt)
  if team {
    text(size:12pt,weight:"bold",[Team composition])
    let row(a) = (a.at("name",default:""),a.at("initials",default:""),a.at("project_task",default:a.at("role",default:"")))
    let values=authors.map(row).flatten()+range(calc.max(0,7-authors.len())*3).map(_=>[])
    table(columns:(99pt,63.9pt,315.5pt),rows:(auto,)+authors.map(_=>auto)+range(calc.max(0,7-authors.len())).map(_=>18.2pt),
      stroke:.48pt,align:left+horizon,inset:(x:5pt,top:1pt,bottom:6pt),table.header([#strong[Team member]],[#strong[Initials]],[#strong[Short role descriptor (max 100 characters)]]),..values)
  }
  pagebreak(weak:true)
  v(10.5pt)
  let frame(content,h,filled) = context {
    let natural = if filled {measure(block(width:479pt,content)).height + 11pt} else {0pt}
    pad(left:-5.4pt,right:-5.4pt,block(width:100%,height:if natural>h {auto} else {h},breakable:natural>h,
      above:0pt,below:0pt,inset:(x:5.4pt,top:4pt,bottom:7pt),stroke:.48pt,content))
  }
  let narrative(x) = {
    set par(spacing: 5.72pt)
    show table.cell: set par(spacing: 1.72pt)
    show figure.caption: set par(spacing: 1.72pt)
    x
  }
  let module(title,k,height,after:10pt,gap:10pt,refs:false) = {
    let content=s(k)
    let bib=s("bibliography")
    block(width:100%,sticky:true,above:0pt,below:gap,text(weight:"bold",title))
    frame({ if has(content) {narrative(content)}; if refs and has(bib) {render-bib(bib)}},height,has(content) or (refs and has(bib)))
    v(after)
  }
  module([Module 1 – Contributions to the generation of new ideas, tools, methodologies or knowledge],"idea-contributions",66pt,gap:14.2pt,after:8.4pt)
  module([Module 2 – The development of others and maintenance of effective working relationships],"researcher-development",53.4pt,gap:16.5pt,after:11.8pt)
  module([Module 3 – Contributions to the wider research and innovation community],"community-contributions",66pt,gap:14.3pt,after:8.3pt)
  module([Module 4 – Contributions to broader research/innovation-users and audiences and towards wider societal benefit],"body",66pt,gap:17.7pt,refs:true)
  pagebreak(weak:true)
  v(13pt)
  block(sticky:true,above:0pt,below:0pt,text(size:12pt,weight:"bold",[Additions]))
  block(sticky:true,above:0pt,below:13.3pt,text(size:10pt,style:"italic",[
    Provide any further details relevant to your application. This heading is separate from the four R4RI modules and has its own word limit within the overall Capability to Deliver section word limit. It must not be used to describe additional skills, experiences or outputs.
  ]))
  frame(narrative(s("additions")),40.6pt,has(s("additions")))
}
