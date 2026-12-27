#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(x:56.7pt,top:85.05pt,bottom:72pt),
    foreground:[
      #place(top+left,dy:781.3pt,block(width:210mm,context
        align(center,text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,str(counter(page).get().first())))))
    ])
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:3.6pt,spacing:3.6pt,justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:4pt,below:4pt,sticky:true)
  show figure.where(kind:image): it => context {
    let line=text.size+par.leading
    if it.placement==none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  let line(t,h)=block(width:100%,height:h,above:0pt,below:0pt,sticky:true,text(weight:"bold",t))
  let frame(cap,c)=context {
    let inset=(left:6pt,right:6pt,top:3pt,bottom:5pt)
    let compact=measure(block(width:481.4pt,inset:inset,c)).height < cap
    pad(left:.3pt,block(width:481.4pt,height:if compact {cap}else{auto},breakable:not compact,
      above:0pt,below:0pt,stroke:.5pt,inset:inset,c))
  }
  let prose(c)={
    set par(first-line-indent:(amount:18pt,all:true))
    show heading:set par(first-line-indent:0pt)
    show figure.caption:set par(first-line-indent:0pt)
    show table:set par(first-line-indent:0pt)
    c
  }
  let slot(k)=if k in slots {prose(slots.at(k))}
  block(width:100%,height:18pt,above:0pt,below:0pt,place(top+left,dy:-3.6pt,block(width:100%,align(center,text(size:18pt,top-edge:18pt,weight:"bold")[NSFC-NRF(China-Korea) Joint Research Program]))))
  v(27.45pt)
  line("1. Project Summary",12pt)
  v(175.15pt)
  line("1.1 Project Objectives",29.3pt)
  frame(88pt,slot("objectives"))
  v(15.2pt)
  line("1.2 Project Description",29.3pt)
  frame(97.6pt,{
    slot("body")
    slot("project-description")
    if "bibliography" in slots {render-bib(slots.bibliography)}
  })
  v(17.6pt)
  line("1.3 Expected Outcomes",29.3pt)
  frame(116.6pt,slot("outcomes"))
  pagebreak(weak:true)
  v(330.3pt)
  line("3. Research Capacity – PI and Institute",29.3pt)
  frame(36.5pt,slot("chinese-capacity"))
  v(21pt)
  line("4. Research Exchange Plans",19.6pt)
  line("4.1. Background and Necessity of Collaboration",29.2pt)
  frame(37.7pt,slot("collaboration"))
  v(15.2pt)
  line("4.2. Research Capacity - FPI and Institute",29.3pt)
  frame(41.8pt,slot("korean-capacity"))
  v(21pt)
  line("4.3 Workload Distribution and Implementation Plan",25.3pt)
  frame(40.8pt,slot("workload"))
}
