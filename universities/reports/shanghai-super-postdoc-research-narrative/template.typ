#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let serif=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  set document(title:meta.at("title",default:""),author:())
  set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:60.2pt,right:60.18pt),
    background:context {place(top+left,dx:225.7pt,dy:781.45pt,text(font:latin-serif,size:16pt,top-edge:16pt,bottom-edge:0pt,str(counter(page).get().first())))})
  set text(font:serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,overhang:false)
  set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show std.heading: set text(size:10.5pt)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {set block(above:gap, below:gap);it}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let header(t)=block(width:474.9pt,height:34.2pt,above:0pt,below:0pt,sticky:true,inset:(top:6.85pt),align(center,text(font:hei,size:16pt,top-edge:16pt,bottom-edge:0pt,t)))
  let part(t,c,min,leading)={
    let group=[#block(above:0pt,below:0pt,sticky:true,t)#context{if measure(c,width:463.9pt).height > .1pt {v(leading)}}#c]
    group
    context {let h0=measure(group,width:463.9pt).height;if h0 < min {v(min - h0,weak:false)}}
  }
  header([三、博士后研究项目情况])
  block(width:474.9pt,height:27pt,stroke:.75pt,above:0pt,below:0pt,sticky:true,
    align(center+horizon,text(weight:"bold")[（二）项目介绍]))
  block(width:474.9pt,stroke:(left:.75pt,right:.75pt,bottom:.75pt),inset:(left:5.5pt,right:5.5pt,top:3.1pt,bottom:5.5pt),above:0pt,below:0pt,breakable:true,[
    #block(above:0pt,below:0pt,inset:(left:5.25pt))[（限 1200 字，含标点符号）]
    #v(19.5pt)
    #part([1．研究背景、意义及价值],s("rationale"),150pt,4.5pt)
    #part([2．主要内容及创新点],s("body"),172.1pt,4.5pt)
  ])
  pagebreak(weak:true)
  header([三、博士后研究项目情况（续）])
  set par(leading:7.5pt,spacing:7.5pt,first-line-indent:0pt)
  block(width:474.9pt,stroke:.75pt,inset:(left:5.5pt,right:5.5pt,top:22.6pt,bottom:5.5pt),above:0pt,below:0pt,breakable:true,[
    #part([3．预期目标与应用前景],s("outcomes"),252pt,7.5pt)
    #part([4．研究方法及实现途径],[#s("research-method")#if (slots.at("bibliography", default: none) not in (none, [], [ ])) {block(above:7.5pt,below:0pt,sticky:true)[参考文献];render-bib(s("bibliography"))}],299pt,7.5pt)
  ])
}
