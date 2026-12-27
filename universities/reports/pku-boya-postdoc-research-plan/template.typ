#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let v0(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let title=if v0("project_title") != "" {v0("project_title")} else {v0("title")}
  set document(title:title,author:())
  set page(paper:"a4",margin:(left:81.5pt,right:60.15pt,top:130.85pt,bottom:72pt),
    background:{
      place(top+left,dx:170.85pt,dy:42.50pt,image("pku-wordmark.png",width:254.15pt,height:86.75pt,fit:"stretch"))
      place(top+left,dx:90pt,dy:130.2pt,line(length:415.25pt,stroke:.75pt))
    })
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,overhang:false)
  set par(leading:20.7pt,spacing:20.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show std.heading: set text(size:10.5pt)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let top-row=block(above:0pt,below:0pt,sticky:true,width:453.65pt,height:31.7pt,
    inset:(left:8.6pt,top:9.5pt),
    text(size:14pt,top-edge:14pt,bottom-edge:0pt,weight:"bold")[四、博士后研究计划])
  let parts(seq)=block(above:0pt,below:0pt,breakable:false,
    align(center,for (i,t) in seq.enumerate() {
      if i>0 {v(20.7pt)}
      block(above:0pt,below:0pt,t)
    }))
  let right(c,first:false)=table.cell(breakable:not first,inset:(left:5.4pt,right:5.4pt,top:11.1pt,bottom:10.1pt),align:top+left,c)
  top-row
  table(columns:(136.15pt,317.5pt),stroke:.5pt,inset:(left:1pt,right:1pt,top:11.1pt,bottom:10.1pt),align:top,
    table.cell(breakable:false,parts(([1.研究计划名称],))), right(title,first:true),
    table.cell(parts(([2.研究计划摘要],[（限300字）]))),right(s("abstract")),
    table.cell(parts(([3.研究计划],[（含研究项目与时间安],[排，总计不超过8页，含所],[有图标、引注等）]))),
    right([#s("body")#if (slots.at("bibliography", default: none) not in (none, [], [ ])) {block(above:20.7pt,below:0pt,sticky:true)[参考文献];render-bib(s("bibliography"))}]),
  )
}
