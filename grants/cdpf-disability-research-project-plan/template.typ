#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:[])
  let has(v)=v!=none and v!="" and v!=[] and v!=[ ]
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(x:90pt,y:72pt),footer-descent:16%,footer:context align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1"))))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:10.5pt,weight:"bold")
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let step=text.size+par.leading
    if it.placement==none {block(above:step,below:step,it)}
    else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let part(n,label,key,h,indent:26.8pt,refs:false)=context {
    let value=s(key)
    let bib=s("bibliography")
    let contents={
      block(above:0pt,below:5pt,sticky:has(value),pad(left:indent,text(weight:"bold",[ #n、#label ])))
      if has(value) {pad(x:5.4pt,value)}
      if refs and has(bib) {pad(x:5.4pt,render-bib(bib))}
    }
    let natural=measure(block(width:423.1pt,contents)).height
    block(width:100%,height:if natural>h {auto}else{h},breakable:natural>h,
      above:0pt,below:0pt,contents)
  }
  block(above:0pt,below:8pt,sticky:true,text(font:zh-sans,size:16pt,top-edge:16pt,[二、课题研究计划]))
  pad(left:-5.7pt,right:-3pt,{
    table(columns:(424.1pt,),rows:(31.7pt,auto),stroke:1pt,inset:0pt,
      table.cell(align:left+horizon,inset:(x:5.4pt,y:3pt),text(weight:"bold",[课题论证和研究计划（不少于800字，篇幅不够可另附页）])),
      table.cell(breakable:true,align:left+top,inset:(bottom:6pt),{
        v(16.5pt)
        part("1",[本课题研究的理论意义和实践意义],"significance",179.4pt,indent:16.3pt)
        part("2",[研究的重点和难点],"key-challenges",156pt)
        part("3",[研究方法和途径],"methods",263pt)
      }))
  })
  pagebreak(weak:true)
  pad(left:-5.7pt,right:-3pt,block(width:424.1pt,breakable:true,stroke:1pt,inset:(bottom:6pt),above:0pt,below:0pt,{
    v(40.6pt)
    part("4",[研究的主要内容],"body",413.4pt,refs:true)
    part("5",[本课题的创新],"innovation",226.9pt)
  }))
}
