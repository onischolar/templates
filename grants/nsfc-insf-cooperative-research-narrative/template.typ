#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:[])
  let has(v)=v!=none and v!="" and v!=[] and v!=[ ]
  set document(title:meta.title,author:())
  let page-id(land:false)=context place(top+left,dy:if land {506.07pt} else {752.67pt},
    block(width:100%,above:0pt,below:0pt,
      pad(left:if land {13.2pt} else {0pt},align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1"))))))
  set page(paper:"a4",flipped:false,margin:(x:85.2pt,top:72.3pt,bottom:103pt),foreground:pdf.artifact(page-id()))
  set text(font:latin-sans,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let step=text.size+par.leading
    if it.placement==none {block(above:step,below:step,it)}
    else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let title(t,after:10.9pt)=block(width:100%,above:0pt,below:after,sticky:true,
    text(t,size:13pt,weight:"bold",top-edge:13pt,fill:rgb("#254061")))
  let frame(c,key,gap:14.7pt,head-gap:12.9pt,width:100%,box-height:27.6pt)={
    let raw=if key=="period" {meta.at("duration_months",default:none)} else {s(key)}
    let u=if key=="period" and raw!=none {[#raw]} else {raw}
    let active=has(u)
    block(width:100%,above:0pt,below:head-gap,sticky:true,text(c,weight:"bold",fill:if key in ("period","outcomes","bibliography") {rgb("#254061")} else {rgb("#376092")}))
    block(width:width,breakable:active,height:if active {auto} else {box-height},
      above:0pt,below:gap,stroke:.5pt,inset:(x:5pt,y:4pt),
      if active {
        if key == "bibliography" { render-bib(u) }
        else if key == "period" { u }
        else {
          set par(spacing: 8pt)
          show table.cell: set par(spacing: 4pt)
          show figure.caption: set par(spacing: 4pt)
          show footnote.entry: set par(spacing: 4pt)
          u
        }
      })
  }
  v(92.1pt)
  title([3. Project Description:],after:18.8pt)
  frame([3.1. State of the Art and Preliminary Work:],"body",gap:45.8pt)
  frame([3.2. Innovation:],"innovation")
  frame([3.3. Objectives:],"objectives",width:427.3pt,gap:14.7pt)
  frame([3.4. Proposed Research Methods:],"methods",head-gap:10.9pt)
  frame([3.5. Data Collection Methods:],"collection")
  frame([3.6. Data Analysis Methods:],"analysis")
  frame([3.7. Research Ethics (#text(weight:"regular",[if applicable])):],"ethics",gap:0pt)
  set page(paper:"a4",flipped:true,margin:(left:40pt,right:36.9pt,top:85.4pt,bottom:103pt),foreground:pdf.artifact(page-id(land:true)))
  block(width:100%,height:38.6pt,above:0pt,below:0pt,sticky:true,pad(left:45.1pt,{
    set par(leading:2.6pt,spacing:2.6pt)
    set text(fill:rgb("#254061"))
    grid(columns:(280pt,1fr),gutter:0pt,align:top+left,
      text(weight:"bold",size:13pt,[4. Plan for the Cooperative Research Project]),
      [(with clear description of research activities over the period of cooperative])
    block(width:100%,above:3pt,below:0pt,[research project, highlighting the expected milestones and the role of both research teams)#strong[:]])
  }))
  let records=meta.at("stages",default:())
  let data(i)={
    let r=records.at(i,default:(:))
    let a(k)=str(r.at(k,default:""))
    let timing=r.at("timing",default:())
    (if i < records.len() {box(height:23.65pt,align(center+horizon,[#(i+1)]))} else {str(i+1)},a("description"),a("iran"),a("china"),a("ratio"),a("months")) + range(20).map(j=>str(timing.at(j,default:"")))
  }
  let headings=(
    table.cell(rowspan:2,rotate(-90deg,reflow:true,strong[Stage/ activity No.])),
    table.cell(rowspan:2,strong[Description of Stage/ Activity]),
    table.cell(colspan:2,strong[Location]),
    table.cell(rowspan:2,rotate(-90deg,reflow:true,strong[Ratio of the Activity to the Whole Project (in percentage)])),
    table.cell(rowspan:2,strong[Duration (in months)]),
    table.cell(colspan:20,strong[Timing Schedule (in years, months, or other applicable periods)]),
    rotate(-90deg,reflow:true,strong[Iran]),rotate(-90deg,reflow:true,strong[China]),
    ..range(20).map(_=>[]),
  )
  {
    set text(size:10.5pt,top-edge:10.5pt)
    set par(leading:3pt,spacing:3pt)
    let draft-rows=range(calc.max(5,records.len()))
    table(columns:(22.4pt,224.9pt,40.4pt,40.6pt,58.4pt,70.3pt) + range(20).map(_=>15.4pt),
      rows:(151.8pt,46.7pt) + draft-rows.map(i=> if i < records.len() {auto} else {32.65pt}),
      align:center+horizon,stroke:.47pt,fill:(x,y)=>if y < 2 {rgb("#f1f1f1")} else {none},inset:(x:1.5pt,y:4.5pt),
      table.header(..headings),
      ..draft-rows.map(data).flatten())
  }
  set page(paper:"a4",flipped:false,margin:(x:85.2pt,top:72.3pt,bottom:103pt),foreground:pdf.artifact(page-id()))
  frame([5. Anticipated Period of Cooperative Research Project (#text(weight:"regular",[in months])):],"period",gap:23.5pt,box-height:28.4pt,head-gap:12.2pt)
  frame([6. Expected Outcomes (#text(weight:"regular",[papers, patents, etc.])):],"outcomes",gap:34.4pt,box-height:23.4pt,head-gap:12.1pt)
  frame([11. Bibliography (APA Style):],"bibliography",gap:0pt,box-height:46.2pt,head-gap:10.1pt)
}
