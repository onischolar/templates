#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let v0(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let direction=if v0("research_direction") != "" {v0("research_direction")} else {v0("title")}
  let kai=latin-serif.slice(0,2)+zh-kai
  let fang=latin-serif.slice(0,2)+zh-fangsong
  let hei=latin-serif.slice(0,2)+zh-sans
  set document(title:direction,author:())
  set page(paper:"a4",margin:(left:68.7pt,right:58.73pt,top:72pt,bottom:72pt),
    background:context {
      place(top+left,dx:90pt,dy:56.2pt,line(length:415.25pt,stroke:.75pt))
      place(top+left,dy:782.3pt,box(width:595.28pt,align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,str(counter(page).get().first())))))
    })
  set text(font:fang,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(leading:8pt,spacing:8pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show std.heading: set text(size:12pt)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let label(t)=text(font:kai,size:14pt,weight:"bold",stroke:.12pt,top-edge:14pt,bottom-edge:0pt,t)
  let note=[#text(font:kai,weight:"bold",stroke:.12pt)[注：]#text(font:kai)[不超过 5000 字（可附页）。]]
  let hd(n,t,strong:false)=block(above:0pt,below:0pt,sticky:true,inset:(left:42pt),grid(columns:(42pt,1fr),gutter:0pt,
    text(weight:if strong {"bold"} else {"regular"},stroke:if strong {.13pt}else{none},n),
    text(weight:if strong {"bold"} else {"regular"},stroke:if strong {.13pt}else{none},t)))
  let sect(n,t,c,strong:false)=[
    #hd(n,t,strong:strong)
    #context {if measure(c,width:456.85pt).height > .1pt {v(8pt)}}#c
  ]
  let body=[
    #sect([一、],[立项依据],s("rationale"),strong:true)
    #if (slots.at("bibliography", default: none) not in (none, [], [ ])) {block(sticky:true,above:8pt,below:0pt)[主要参考文献];render-bib(s("bibliography"))}
    #v(8pt)
    #sect([二、],[研究内容、研究目标与拟解决的关键问题],s("body"),strong:true)
    #v(8pt)
    #sect([三、],[研究计划的方案与可行性],s("research-method"))
    #v(8pt)
    #sect([四、],[特色与创新之处],s("innovation"))
    #v(8pt)
    #sect([五、],[年度计划与预期成果],s("outcomes"))
  ]
  block(height:27.25pt,above:0pt,below:0pt,sticky:true,inset:(left:21.4pt,top:6.35pt),text(font:hei,size:16pt,top-edge:16pt,bottom-edge:0pt,weight:"bold")[二、拟开展的研究工作])
  table(columns:(70.95pt,396.90pt),stroke:.5pt,inset:(x:0pt,top:0pt,bottom:6pt),
    table.cell(colspan:2,align:center+horizon,block(height:31.7pt,above:0pt,below:0pt,align(center+horizon,label([研究工作基本情况])))),
    table.cell(align:center+horizon,block(width:70.95pt,height:33.5pt,above:0pt,below:0pt,inset:(left:5.5pt),align(left+horizon,move(dy:1.7pt,text(size:14pt,weight:"bold",stroke:.13pt)[研究方向])))),
    table.cell(inset:(x:5.5pt,y:5pt),align:center+horizon,direction),
    table.cell(colspan:2,block(width:467.85pt,height:40.5pt,above:0pt,below:0pt,inset:(x:5.5pt,top:2pt),[
      #align(center,label([研究计划]))
      #v(.2pt)#align(left,note)
    ]))
  )
  // Only the fixed form frame has zero external spacing; do not propagate to content blocks.
  block(width:467.85pt,stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(left:5.5pt,right:5.5pt,top:4.85pt,bottom:5.5pt),breakable:true,[
    #body
    #context {let mh=measure(body,width:456.85pt).height; if mh < 510.15pt {v(510.15pt - mh,weak:false)}}
  ])
}
