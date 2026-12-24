#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let val(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let blind=meta.at("is_blind",default:false)
  let private(k)=if blind {""} else {val(k)}
  let names=if blind {()} else {meta.at("authors",default:()).map(a=>a.name)}
  let title=val("title")
  let serif=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  set document(title:title,author:names)
  set page(paper:"a4",margin:(left:85.9pt,right:83.08pt,top:56.7pt,bottom:56.7pt))
  set text(font:serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,overhang:false)
  set par(leading:8.8pt,spacing:8.8pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(width:426.3pt,height:31.7pt,above:0pt,below:0pt,sticky:true,inset:(top:8.85pt),align(center,text(font:hei,size:15pt,top-edge:15pt,bottom-edge:0pt)[福建师范大学协和学院本科毕业论文(设计)开题报告]))
  block(width:426.3pt,above:0pt,below:0pt,sticky:true,inset:(top:18.25pt,bottom:10.1pt,left:5.45pt,right:5.45pt),grid(columns:(126.75pt,192.65pt,1fr),align:left+top,gutter:0pt,
    [系别：#private("department")],[专业：#private("major")],[年级：#private("grade") 级]))
  let field(it,span:1,w:32pt)=table.cell(colspan:span,align:center+horizon,inset:(x:2pt,top:4pt,bottom:6pt),context{
    let q=measure(it,width:w).height
    if q < 24.5pt {block(width:w,height:24.5pt,above:0pt,below:0pt,align(center+horizon,it))} else {it}
  })
  table(columns:(35.8pt,59.8pt,35.8pt,72.6pt,53.2pt,62.2pt,42.8pt,64.1pt),stroke:.5pt,inset:0pt,
    field([课题名称],span:2,w:91.6pt),field(title,span:6,w:326.7pt),
    field([姓名],w:31.8pt),field(names.join("、"),w:55.8pt),field([学号],w:31.8pt),field(private("student_id"),w:68.6pt),field([指导教师],w:49.2pt),field(private("supervisor"),w:58.2pt),field([职称],w:38.8pt),field(private("supervisor_title"),w:60.1pt))
  let section(n,t,c,h)={
    let group=[#block(above:0pt,below:0pt,sticky:true,grid(columns:(42pt,1fr),gutter:0pt,n,t))#context{if measure(c,width:415.4pt).height > .1pt {v(8.8pt)}}#c]
    block(width:426.3pt,stroke:(left:.5pt,right:.5pt,bottom:.5pt),above:0pt,below:0pt,breakable:true,inset:(x:5.45pt,top:5.15pt,bottom:5.45pt),[
      #group
      #context{let q=measure(group,width:415.4pt).height;if q < h - 10.6pt {v(h - 10.6pt - q,weak:false)}}
    ])
  }
  section([一、],[开展本课题的意义及工作内容：],s("body"),212.8pt)
  section([二、],[课题工作的总体安排及进度：],s("schedule"),135.6pt)
  section([三、],[课题预期达到的效果：],[#s("outcomes")#if (slots.at("bibliography", default: none) not in (none, [], [ ])) {block(above:8.8pt,below:0pt,sticky:true)[参考文献];render-bib(s("bibliography"))}],135.6pt)
  pagebreak(weak:true)
  block(width:426.3pt,height:178.4pt,stroke:.5pt,above:0pt,below:0pt,inset:(left:5.45pt,top:5.15pt,right:5.45pt),[
    #grid(columns:(42pt,1fr),gutter:0pt,[四、],[指导教师意见：])
    #v(105.3pt)
    #block(above:0pt,below:0pt,inset:(left:231pt))[指导教师（签名）：]
    #v(24.45pt)
    #block(above:0pt,below:0pt,inset:(left:334.85pt))[    年    月    日]
  ])
  v(24.6pt)
  text(size:9pt)[#strong[注：]本表可续页]
}
